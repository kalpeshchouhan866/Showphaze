// Flutter imports:

import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart' as Get;
import 'package:showphaze/network/client/login_interceptor.dart';
import 'package:showphaze/network/client/posthog_dio_interceptor.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/services/new_relic_service.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:showphaze/utils/crashlytics_utils.dart';

import '../../routes/constants_keys.dart';
import '../../storage/get_storage.dart';
import '../../widgets/custom_widgets.dart';
import 'api_url.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  factory DioClient() => _instance;

  static BaseOptions options = BaseOptions(
    receiveTimeout: const Duration(seconds: 90),
    connectTimeout: const Duration(seconds: 90),
  );

  final Dio _dio = Dio(options);
  CancelToken _cancelToken = CancelToken(); // Non-final to allow reset

  DioClient._internal() {
    _dio.interceptors.add(LoggingInterceptors());
    _dio.interceptors.add(PostHogDioInterceptor());

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          // Start network request tracking with New Relic
          final startTime = DateTime.now().millisecondsSinceEpoch;
          options.extra['startTime'] = startTime;
          NewRelicService.instance
              .startNetworkRequest(options.path, options.method);
          return handler.next(options);
        },
        onResponse: (Response response, ResponseInterceptorHandler handler) {
          // Track successful request with New Relic
          final startTime =
              response.requestOptions.extra['startTime'] as int? ?? 0;
          final endTime = DateTime.now().millisecondsSinceEpoch;

          NewRelicService.instance.endNetworkRequest(
            response.requestOptions.path,
            response.requestOptions.method,
            response.statusCode ?? 0,
            response.requestOptions.data?.toString().length ?? 0,
            response.data?.toString().length ?? 0,
            startTime,
            endTime,
          );

          return handler.next(response);
        },
        onError: (DioException e, ErrorInterceptorHandler handler) {
          CustomWidgets.hideLoader();

          final isNetworkError = e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout ||
              e.type == DioExceptionType.sendTimeout ||
              e.error is SocketException ||
              e.error is HttpException ||
              e.type == DioExceptionType.unknown &&
                  (e.error?.toString().contains('SocketException') == true ||
                      e.error?.toString().contains('HttpException') == true ||
                      e.toString().contains('SocketException') ||
                      e.toString().contains('HttpException'));

          if (e.type == DioExceptionType.cancel) {
            return handler.next(e);
          }

          if (!isNetworkError) {
            // Track network error with New Relic
            NewRelicService.instance.recordNetworkError(
              e.requestOptions.path,
              e.requestOptions.method,
              e.type.toString(),
              e.response?.statusCode ?? 0,
            );

            // Log network errors to Crashlytics
            _logErrorToCrashlytics(e);
          } else {
            CrashlyticsUtils.log('Network connectivity dropped: ${e.message}');
          }

          return handler.next(e);
        },
      ),
    );

    log('DioClient initialized with connectTimeout: ${options.connectTimeout} and receiveTimeout: ${options.receiveTimeout}');
  }

  // List of APIs that don't require authentication
  static final List<String> _publicApis = [
    // Ensure these are only paths, not full URLs
    Uri.parse(ApiUrls.login).path,
    Uri.parse(ApiUrls.biometricLogin).path,
    Uri.parse(ApiUrls.getUsersList).path,
    Uri.parse(ApiUrls.getUserProfile).path,
    Uri.parse(ApiUrls.getUserProfileFreelanceEc).path,
    Uri.parse(ApiUrls.logout).path,
    Uri.parse(ApiUrls.signInContractor).path,
    Uri.parse(ApiUrls.signInFreelanceEC).path,
    Uri.parse(ApiUrls.otpVerificationFreelanceEcForgotPassword).path,
    Uri.parse(ApiUrls.editPersonalInfo).path,
    Uri.parse(ApiUrls.generateOTPForgotPasswordV2).path,
    Uri.parse(ApiUrls.generateOTPForgotPasswordV1).path,
    Uri.parse(ApiUrls.resendOtp).path,
    Uri.parse(ApiUrls.otpVerification).path,
    Uri.parse(ApiUrls.verifyOtp).path,
    Uri.parse(ApiUrls.resetPassword).path,
    Uri.parse(ApiUrls.resetPasswordClient).path,
    Uri.parse(ApiUrls.addRoleInformation).path,
    Uri.parse(ApiUrls.addCareerGoals).path,
    Uri.parse(ApiUrls.addContactInformation).path,
    Uri.parse(ApiUrls.addEvent).path,
    Uri.parse(ApiUrls.updateEvent).path,
    Uri.parse(ApiUrls.personalInfoV6).path,
    Uri.parse(ApiUrls.addSession).path,
    Uri.parse(ApiUrls.addSkippedSession).path,
    Uri.parse(ApiUrls.addSessionIdToEvent).path,
    Uri.parse(ApiUrls.deleteSession).path,
    Uri.parse(ApiUrls.updateMultiplePositions).path,
    // Uri.parse(ApiUrls.deletePosition).path,
    Uri.parse(ApiUrls.updateSessionData).path,
    Uri.parse(ApiUrls.cloneSession).path,
    Uri.parse(ApiUrls.addMultiplePositions).path,
    Uri.parse(ApiUrls.submitEventV3).path,
    Uri.parse(ApiUrls.deleteMultiplePositions).path,
    Uri.parse(ApiUrls.addLog).path,
    Uri.parse(ApiUrls.getAirportsBySearch)
        .path, // <-- This should be just the path
    Uri.parse(ApiUrls.fetchPositions).path,
    Uri.parse(ApiUrls.getSessionsOfSpecificEvent).path,
    Uri.parse(ApiUrls.refreshTokenContractor).path,
    Uri.parse(ApiUrls.addClientV4).path,
    // Add other public endpoints if needed (e.g., ApiUrls.register)
  ];

  bool isPublicApi(String url) {
    Uri incoming = Uri.parse(url);
    String normalizedIncomingPath = _normalizePath(incoming.path);

    return _publicApis.any((storedPath) {
      String normalizedStoredPath = _normalizePath(storedPath);
      // Allow match if incoming path starts with stored path
      return normalizedIncomingPath == normalizedStoredPath ||
          normalizedIncomingPath.startsWith(normalizedStoredPath + '/');
    });
  }

  /// Normalize path by trimming last segment if it's a dynamic ID
  String _normalizePath(String path) {
    List<String> segments = Uri.parse(path).pathSegments;

    // Remove last segment if it's a dynamic ID
    if (segments.isNotEmpty && _isDynamicSegment(segments.last)) {
      segments = segments.sublist(0, segments.length - 1);
    }

    // Always return without trailing slash for consistency
    return '/' + segments.join('/');
  }

  /// Detects if a segment is a dynamic value (ID, UUID, token, etc.)
  bool _isDynamicSegment(String segment) {
    return RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(segment) || // MongoDB ObjectID
        RegExp(r'^\d+$').hasMatch(segment) || // Numeric ID
        RegExp(r'^[0-9a-fA-F\-]{36}$').hasMatch(segment) || // UUID
        (segment.length > 16 &&
            RegExp(r'^[a-zA-Z0-9]+$').hasMatch(segment)); // Token
  }

  // Helper method to log network errors to Crashlytics
  void _logErrorToCrashlytics(DioException e) {
    if (e.type == DioExceptionType.cancel) return;

    // Don't log 401s, 404s and other expected errors
    if (e.response?.statusCode != null) {
      if (e.response!.statusCode! < 500) {
        // Just log common client errors as non-fatal messages
        CrashlyticsUtils.log(
            'HTTP ${e.response!.statusCode}: ${e.requestOptions.path}');
        return;
      }
    }

    // Log the error with additional request information
    Map<String, dynamic> errorDetails = {
      'url': e.requestOptions.path,
      'method': e.requestOptions.method,
      'responseCode': e.response?.statusCode,
      'errorType': e.type.toString(),
    };

    // Add error details as custom keys to Crashlytics
    errorDetails.forEach((key, value) {
      CrashlyticsUtils.setCustomKey(key, value?.toString() ?? '');
    });

    CrashlyticsUtils.recordError(
      e,
      e.stackTrace,
      reason: 'Network request failed: ${e.type}',
    );

    // Add custom keys for better filtering in the Crashlytics console
    CrashlyticsUtils.setCustomKey(
        'last_network_error', e.message ?? 'Unknown error');
    CrashlyticsUtils.setCustomKey('last_network_url', e.requestOptions.path);
  }

  String slash = "/";
// Method to cancel all pending requests
  void cancelAllRequests() {
    _cancelToken.cancel("Cancelled due to logout");
    _cancelToken = CancelToken(); // Create a new token for future use
  }

  Future<Response?> post(String apiUrl, dynamic params,
      {bool isFromRefreshToken = false, ResponseType? option}) async {
    bool isLoggedOut =
        Get.Get.find<Storage>().getValue(ConstantKeys.userLogOut) ?? false;

    if (!isPublicApi(apiUrl) && !isFromRefreshToken) {
      // Private API — block if logged out
      if (isLoggedOut) {
        return null;
      }
      // Only check login timestamp for private APIs
      OnboardingController userController = Get.Get.put(OnboardingController());
      await userController.checkLoginTimeStamp();
    }

    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    var headerOptions = Options(
      responseType: option,
      headers: {
        'Accept': "application/json",
        if (!isFromRefreshToken) 'Authorization': token
      },
    );

    try {
      Response response = await _dio.post(apiUrl,
          data: params, options: headerOptions, cancelToken: _cancelToken);

      return response;
    } on DioException catch (e) {
      handleError(e.response);
      return e.response;
    } catch (error, stacktrace) {
      log("Exception occured: $error stackTrace: $stacktrace");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.errorSnackBar(content: _handleError(error));
      });
    }
    return null;
  }

  Future<Response?> postMultipartApi(String apiUrl, dynamic params) async {
    bool isLoggedOut =
        Get.Get.find<Storage>().getValue(ConstantKeys.userLogOut) ?? false;

    if (!isPublicApi(apiUrl)) {
      // Private API — block if logged out
      if (isLoggedOut) {
        return null;
      }
      // Only check login timestamp for private APIs
      OnboardingController userController = Get.Get.put(OnboardingController());
      await userController.checkLoginTimeStamp();
    }

    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    var headerOptions = Options(
      headers: {
        'Accept': "application/json",
        'Authorization': token,
        'Content-Type': 'multipart/form-data'
      },
    );

    try {
      Response response = await _dio.post(apiUrl,
          data: params, options: headerOptions, cancelToken: _cancelToken);

      return response;
    } on DioException catch (e) {
      handleError(e.response);
    } catch (error, stacktrace) {
      log("Exception occured: $error stackTrace: $stacktrace");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.errorSnackBar(content: _handleError(error));
      });
    }
    return null;
  }

  Future<Response?> get(String apiUrl,
      {Map<String, dynamic>? queryParameters}) async {
    bool isLoggedOut =
        Get.Get.find<Storage>().getValue(ConstantKeys.userLogOut) ?? false;

    if (!isPublicApi(apiUrl)) {
      // Private API — block if logged out
      if (isLoggedOut) {
        return null;
      }
      // Only check login timestamp for private APIs
      OnboardingController userController = Get.Get.put(OnboardingController());
      await userController.checkLoginTimeStamp();
    }

    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    var headerOptions = Options(
      headers: {
        'Accept': "application/json",
        'Authorization': token,
      },
    );

    try {
      Response response = await _dio.get(apiUrl,
          options: headerOptions,
          queryParameters: queryParameters,
          cancelToken: _cancelToken);

      return response;
    } on DioException catch (e) {
      handleError(e.response);
      return e.response;
    } catch (error, stacktrace) {
      log("Exception occured: $error stackTrace: $stacktrace");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.errorSnackBar(content: _handleError(error));
      });
    }
    return null;
  }

  Future<Response?> put(String apiUrl, dynamic params,
      {String? loginToken, bool skipError = false}) async {
    bool isLoggedOut =
        Get.Get.find<Storage>().getValue(ConstantKeys.userLogOut) ?? false;

    if (!isPublicApi(apiUrl)) {
      // Private API — block if logged out
      if (isLoggedOut) {
        return null;
      }
      // Only check login timestamp for private APIs
      OnboardingController userController = Get.Get.put(OnboardingController());
      await userController.checkLoginTimeStamp();
    }

    String token = loginToken ??
        (Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "");

    var headerOptions = Options(
      headers: {'Accept': "application/json", 'Authorization': token},
    );

    try {
      Response response = await _dio.put(apiUrl,
          data: params, options: headerOptions, cancelToken: _cancelToken);

      return response;
    } on DioException catch (e) {
      if (!skipError) {
        handleError(e.response);
      }
      return e.response;
    } catch (error, stacktrace) {
      log("Exception occured: $error stackTrace: $stacktrace");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.errorSnackBar(content: _handleError(error));
      });
    }
    return null;
  }

  Future<Response?> patch(String apiUrl, dynamic params,
      {String? loginToken}) async {
    bool isLoggedOut =
        Get.Get.find<Storage>().getValue(ConstantKeys.userLogOut) ?? false;

    if (!isPublicApi(apiUrl)) {
      // Private API — block if logged out
      if (isLoggedOut) {
        return null;
      }
      // Only check login timestamp for private APIs
      OnboardingController userController = Get.Get.put(OnboardingController());
      await userController.checkLoginTimeStamp();
    }

    String token = loginToken ??
        (Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "");

    var headerOptions = Options(
      headers: {'Accept': "application/json", 'Authorization': token},
    );

    try {
      Response response = await _dio.patch(apiUrl,
          data: params, options: headerOptions, cancelToken: _cancelToken);

      return response;
    } on DioException catch (e) {
      handleError(e.response);
      return e.response;
    } catch (error, stacktrace) {
      log("Exception occured: $error stackTrace: $stacktrace");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.errorSnackBar(content: _handleError(error));
      });
    }
    return null;
  }

  Future<Response?> patchMultipartApi(String apiUrl, dynamic params) async {
    bool isLoggedOut =
        Get.Get.find<Storage>().getValue(ConstantKeys.userLogOut) ?? false;

    if (!isPublicApi(apiUrl)) {
      // Private API — block if logged out
      if (isLoggedOut) {
        return null;
      }
      // Only check login timestamp for private APIs
      OnboardingController userController = Get.Get.put(OnboardingController());
      await userController.checkLoginTimeStamp();
    }

    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    var headerOptions = Options(
      headers: {
        'Accept': "application/json",
        'Authorization': token,
        'Content-Type': 'multipart/form-data'
      },
    );

    try {
      Response response = await _dio.patch(apiUrl,
          data: params, options: headerOptions, cancelToken: _cancelToken);

      return response;
    } on DioException catch (e) {
      handleError(e.response);
    } catch (error, stacktrace) {
      log("Exception occured: $error stackTrace: $stacktrace");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.errorSnackBar(content: _handleError(error));
      });
    }
    return null;
  }

  Future<Response?> putMultipart(String apiUrl, dynamic params,
      {String? userToken}) async {
    bool isLoggedOut =
        Get.Get.find<Storage>().getValue(ConstantKeys.userLogOut) ?? false;

    if (!isPublicApi(apiUrl)) {
      // Private API — block if logged out
      if (isLoggedOut) {
        return null;
      }
      // Only check login timestamp for private APIs
      OnboardingController userController = Get.Get.put(OnboardingController());
      await userController.checkLoginTimeStamp();
    }

    String token = userToken ??
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ??
        "";

    var headerOptions = Options(
      headers: {
        'Accept': "application/json",
        'Content-Type': 'multipart/form-data',
        'Authorization': token
      },
    );

    try {
      Response response = await _dio.put(apiUrl,
          data: params, options: headerOptions, cancelToken: _cancelToken);

      return response;
    } on DioException catch (e) {
      handleError(e.response);
    } catch (error, stacktrace) {
      log("Exception occured: $error stackTrace: $stacktrace");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.errorSnackBar(content: _handleError(error));
      });
    }
    return null;
  }

  Future<Response?> putMultipartJson(String apiUrl, dynamic params) async {
    bool isLoggedOut =
        Get.Get.find<Storage>().getValue(ConstantKeys.userLogOut) ?? false;

    if (!isPublicApi(apiUrl)) {
      // Private API — block if logged out
      if (isLoggedOut) {
        return null;
      }
      // Only check login timestamp for private APIs
      OnboardingController userController = Get.Get.put(OnboardingController());
      await userController.checkLoginTimeStamp();
    }

    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    var headerOptions = Options(
      headers: {
        'Accept': "application/json",
        'Content-Type': 'application/json',
        'Authorization': token
      },
    );

    try {
      Response response = await _dio.put(apiUrl,
          data: params, options: headerOptions, cancelToken: _cancelToken);

      return response;
    } on DioException catch (e) {
      handleError(e.response);
    } catch (error, stacktrace) {
      log("Exception occured: $error stackTrace: $stacktrace");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.errorSnackBar(content: _handleError(error));
      });
    }
    return null;
  }

  Future<Response?> delete(String apiUrl) async {
    bool isLoggedOut =
        Get.Get.find<Storage>().getValue(ConstantKeys.userLogOut) ?? false;

    if (!isPublicApi(apiUrl)) {
      // Private API — block if logged out
      if (isLoggedOut) {
        return null;
      }
      // Only check login timestamp for private APIs
      OnboardingController userController = Get.Get.put(OnboardingController());
      await userController.checkLoginTimeStamp();
    }

    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    var headerOptions = Options(
      headers: {'Accept': "application/json", 'Authorization': token},
    );

    try {
      Response response = await _dio.delete(apiUrl,
          options: headerOptions, cancelToken: _cancelToken);

      return response;
    } on DioException catch (e) {
      handleError(e.response);
    } catch (error, stacktrace) {
      log("Exception occured: $error stackTrace: $stacktrace");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomWidgets.errorSnackBar(content: _handleError(error));
      });
    }
    return null;
  }

  OnboardingController onboardingController =
      Get.Get.put(OnboardingController());

  dynamic handleError(Response? response) {
    // If there's no response, it might be a cancellation or network error
    if (response == null) return null;

    switch (response.statusCode ?? 409) {
      case 400:
        log(response.data.toString());
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          String message =
              response.data['message'] ?? response.data['error'] ?? "";
          CustomWidgets.errorSnackBar(content: message);
        });

        return response;

      case 401:
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          String message =
              response.data['message'] ?? response.data['error'] ?? "";
          final useLogout =
              Get.Get.find<Storage>().getValue(ConstantKeys.userLogOut);

          if (message == "jwt expired") {
            // JWT expiration is now handled by the token refresh interceptor
            // which automatically refreshes the token and retries the request
          } else if (message == "Token is missing") {
            onboardingController.logOutApi();
            // Get.Get.offAllNamed(Routes.loginOptionScreen);
          } else if (message == "Invalid Token") {
            onboardingController.logOutApi();
            // Get.Get.offAllNamed(Routes.loginOptionScreen);
          } else if (!(useLogout ?? false)) {
            CustomWidgets.errorSnackBar(content: message);
          }
        });

        return null;
      case 403:
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          String message =
              response.data['message'] ?? response.data['error'] ?? "";
          CustomWidgets.errorSnackBar(content: message);
        });

        return null;

      case 404:
        // WidgetsBinding.instance.addPostFrameCallback((_) async {
        //   String message =
        //       response?.data['message'] ?? response?.data['error'] ?? "";
        //   if (message != "No raffle data found" && message != "No data found") {
        //     CustomWidgets.errorSnackBar(content: message);
        //   }
        // });

        return null;

      case 409:
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          CustomWidgets.errorSnackBar(content: "No Internet");
        });
        return null;

      case 408:
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          CustomWidgets.errorSnackBar(content: "Timeout.");
        });
        return null;

      case 500:
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          CustomWidgets.errorSnackBar(content: "Server Error");
          // Log server errors to Crashlytics
          CrashlyticsUtils.recordError(
            "Server Error 500",
            null,
            reason: 'Server returned 500 error',
          );
        });
        return null;
      case 501:
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          String message =
              response.data['message'] ?? response.data['error'] ?? "";
          // if (message == "Refresh token has expired") {
          Get.Get.find<Storage>().storeValue(ConstantKeys.userLogOut, true);
          onboardingController.logOutApi();
          // Get.Get.offAllNamed(Routes.loginOptionScreen);
          // } else {
          //   CustomWidgets.errorSnackBar(content: message);
          // }
        });
        return null;

      case 503:
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          CustomWidgets.errorSnackBar(content: "Server Error");
        });
        return null;
      default:
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          CustomWidgets.errorSnackBar(
              content:
                  'Error occured while Communication with Server with StatusCode: ${response.statusCode}');
        });
    }
  }

  String _handleError(error) {
    String errorDescription = "";
    if (error is DioException) {
      DioException dioError = error;
      switch (dioError.type) {
        case DioExceptionType.cancel:
          errorDescription = ""; // Suppress message for cancelled requests
          break;
        case DioExceptionType.connectionTimeout:
          errorDescription = "Connection timeout with API server";
          break;
        case DioExceptionType.connectionError:
          errorDescription = "No internet";
          break;
        case DioExceptionType.receiveTimeout:
          errorDescription = "Receive timeout in connection with API server";
          break;
        case DioExceptionType.badResponse:
          errorDescription =
              "Received invalid status code: ${dioError.response?.statusCode}";
          break;
        case DioExceptionType.sendTimeout:
          errorDescription = "Send timeout in connection with API server";
          break;
        case DioExceptionType.badCertificate:
          errorDescription = "Bad certificate received from server";
          break;
        default:
          errorDescription = "Unexpected error occurred";
          break;
      }
    }
    return errorDescription;
  }
}
