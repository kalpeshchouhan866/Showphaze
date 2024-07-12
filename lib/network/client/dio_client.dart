// Flutter imports:

import 'dart:developer';

import 'package:dio/dio.dart';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart' as Get;
import 'package:showphaze/network/client/login_interceptor.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';

import '../../routes/Routes.dart';
import '../../routes/constants_keys.dart';
import '../../storage/get_storage.dart';
import '../../widgets/custom_widgets.dart';

class DioClient {
  static BaseOptions options = BaseOptions(
    receiveTimeout: const Duration(seconds: 90),
    connectTimeout: const Duration(seconds: 90),
  );
  final Dio _dio = Dio(options);

  DioClient() {
    _dio.interceptors.add(LoggingInterceptors());
    debugPrint('DioClient initialized with connectTimeout: ${options.connectTimeout} and receiveTimeout: ${options.receiveTimeout}');
  }

  String slash = "/";

  Future<Response?> post(String apiUrl, dynamic params,
      {bool isFromRefreshToken = false}) async {
    if (!isFromRefreshToken) {
      OnboardingController userController = Get.Get.put(OnboardingController());
      await userController.checkLoginTimeStamp();
    }

    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    var headerOptions = Options(
      headers: {'Accept': "application/json", 'Authorization': token},
    );

    try {
      Response response =
          await _dio.post(apiUrl, data: params, options: headerOptions);

      return response;
    } on DioError catch (e) {
      handleError(e.response);
    } catch (error, stacktrace) {
      debugPrint("Exception occured: $error stackTrace: $stacktrace");
      CustomWidgets.errorSnackBar(content: _handleError(error));
    }
    return null;
  }

  Future<Response?> postMultipartApi(String apiUrl, dynamic params) async {

    OnboardingController userController = Get.Get.put(OnboardingController());
    await userController.checkLoginTimeStamp();

    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    var headerOptions = Options(
      headers: {
        'Accept': "application/json",
        'Authorization': token,
        'Content-Type': 'multipart/form-data'
      },
    );
    // Response response =
    //     await _dio.post(apiUrl, data: params, options: headerOptions);

    try {
      Response response =
          await _dio.post(apiUrl, data: params, options: headerOptions);

      return response;
    } on DioError catch (e) {
      handleError(e.response);
    } catch (error, stacktrace) {
      debugPrint("Exception occured: $error stackTrace: $stacktrace");
      CustomWidgets.errorSnackBar(content: _handleError(error));
    }
    return null;
  }

  Future<Response?> get(String apiUrl) async {

    OnboardingController userController = Get.Get.put(OnboardingController());
    await userController.checkLoginTimeStamp();

    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    var headerOptions = Options(
      headers: {
        'Accept': "application/json",
        'Authorization': token,
      },
    );

    try {
      Response response = await _dio.get(apiUrl, options: headerOptions);

      return response;
    } on DioException catch (e) {
      handleError(e.response);
    } catch (error, stacktrace) {
      debugPrint("Exception occured: $error stackTrace: $stacktrace");
      CustomWidgets.errorSnackBar(content: _handleError(error));
    }
    return null;
  }

  Future<Response?> put(String apiUrl, dynamic params,
      {String? loginToken}) async {

    OnboardingController userController = Get.Get.put(OnboardingController());
    await userController.checkLoginTimeStamp();

    String token = loginToken ??
        (Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "");

    var headerOptions = Options(
      headers: {'Accept': "application/json", 'Authorization': token},
    );

    try {
      Response response =
          await _dio.put(apiUrl, data: params, options: headerOptions);

      return response;
    } on DioException catch (e) {
      handleError(e.response);
    } catch (error, stacktrace) {
      debugPrint("Exception occured: $error stackTrace: $stacktrace");
      CustomWidgets.errorSnackBar(content: _handleError(error));
    }
    return null;
  }

  Future<Response?> patch(String apiUrl, dynamic params,
      {String? loginToken}) async {

    OnboardingController userController = Get.Get.put(OnboardingController());
    await userController.checkLoginTimeStamp();

    String token = loginToken ??
        (Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "");

    var headerOptions = Options(
      headers: {'Accept': "application/json", 'Authorization': token},
    );

    try {
      Response response =
          await _dio.patch(apiUrl, data: params, options: headerOptions);

      return response;
    } on DioException catch (e) {
      handleError(e.response);
    } catch (error, stacktrace) {
      debugPrint("Exception occured: $error stackTrace: $stacktrace");
      CustomWidgets.errorSnackBar(content: _handleError(error));
    }
    return null;
  }

  Future<Response?> patchMultipartApi(String apiUrl, dynamic params) async {

    OnboardingController userController = Get.Get.put(OnboardingController());
    await userController.checkLoginTimeStamp();

    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    var headerOptions = Options(
      headers: {
        'Accept': "application/json",
        'Authorization': token,
        'Content-Type': 'multipart/form-data'
      },
    );
    // Response response =
    //     await _dio.post(apiUrl, data: params, options: headerOptions);

    try {
      Response response =
      await _dio.patch(apiUrl, data: params, options: headerOptions);

      return response;
    } on DioException catch (e) {
      handleError(e.response);
    } catch (error, stacktrace) {
      debugPrint("Exception occured: $error stackTrace: $stacktrace");
      CustomWidgets.errorSnackBar(content: _handleError(error));
    }
    return null;
  }

  Future<Response?> putMultipart(String apiUrl, dynamic params) async {
    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    var headerOptions = Options(
      headers: {
        'Accept': "application/json",
        'Content-Type': 'multipart/form-data',
        'Authorization': token
      },
    );

    try {
      Response response =
          await _dio.put(apiUrl, data: params, options: headerOptions);

      return response;
    } on DioException catch (e) {
      handleError(e.response);
    } catch (error, stacktrace) {
      debugPrint("Exception occured: $error stackTrace: $stacktrace");
      CustomWidgets.errorSnackBar(content: _handleError(error));
    }
    return null;
  }

  Future<Response?> putMultipartJson(String apiUrl, dynamic params) async {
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
      Response response =
          await _dio.put(apiUrl, data: params, options: headerOptions);

      return response;
    } on DioError catch (e) {
      handleError(e.response);
    } catch (error, stacktrace) {
      debugPrint("Exception occured: $error stackTrace: $stacktrace");
      CustomWidgets.errorSnackBar(content: _handleError(error));
    }
    return null;
  }

  Future<Response?> delete(String apiUrl) async {
    String token =
        Get.Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    var headerOptions = Options(
      headers: {'Accept': "application/json", 'Authorization': token},
    );

    try {
      Response response = await _dio.delete(apiUrl, options: headerOptions);

      return response;
    } on DioError catch (e) {
      handleError(e.response);
    } catch (error, stacktrace) {
      debugPrint("Exception occured: $error stackTrace: $stacktrace");
      CustomWidgets.errorSnackBar(content: _handleError(error));
    }
    return null;
  }

  dynamic handleError(Response? response) {
    print(response?.statusCode ?? "");

    switch (response?.statusCode ?? 409) {
      case 400:
        log(response!.data.toString());
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          String message =
              response.data['message'] ?? response.data['error'] ?? "";
          CustomWidgets.errorSnackBar(content: message);
        });

        return null;

      case 401:
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          String message =
              response?.data['message'] ?? response?.data['error'] ?? "";

          if (message == "jwt expired") {
          } else {
            CustomWidgets.errorSnackBar(content: message);
          }
        });

        return null;
      case 403:
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          String message =
              response?.data['message'] ?? response?.data['error'] ?? "";
          CustomWidgets.errorSnackBar(content: message);
        });

        return null;

      case 404:
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          String message =
              response?.data['message'] ?? response?.data['error'] ?? "";
          CustomWidgets.errorSnackBar(content: message);
        });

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
                  'Error occured while Communication with Server with StatusCode: ${response!.statusCode}');
        });
    }
  }

  String _handleError(error) {
    String errorDescription = "";
    if (error is DioError) {
      DioError dioError = error;
      switch (dioError.type) {
        case DioErrorType.cancel:
          errorDescription = "Request to API server was cancelled";
          break;
        case DioErrorType.connectionTimeout:
          errorDescription = "Connection timeout with API server";
          break;
        case DioErrorType.connectionError:
          errorDescription = "No internet";
          break;
        case DioErrorType.receiveTimeout:
          errorDescription = "Receive timeout in connection with API server";
          break;
        case DioErrorType.badResponse:
          errorDescription =
              "Received invalid status code: ${dioError.response?.statusCode}";
          break;
        case DioErrorType.sendTimeout:
          errorDescription = "Send timeout in connection with API server";
          break;
        case DioExceptionType.badCertificate:
          errorDescription = "Bad Network";
          break;
        case DioExceptionType.unknown:
          errorDescription = "Invalid response from server";
          break;
      }
    } else {
      errorDescription = "Invalid response from server";
    }
    return errorDescription;
  }
}
