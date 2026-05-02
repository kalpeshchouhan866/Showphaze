import 'dart:developer';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_native_timezone/flutter_native_timezone.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/utils/timezone_constants.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class ApiService {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 60),
      headers: {
        'Content-Type': 'application/json',
      },
      responseType: ResponseType.bytes, // Important: expect blob response
    ),
  );

  static Future<void> printFreelanceEcPo({
    required String eventId,
    required String freelanceEcId,
    required String fileName,
  }) async {
    const String endpoint =
        'https://dev-document.showphaze.com/api/freelancepo';
    final baseUrl = ApiUrls.socketUrl;
    final String timeZone = TimezoneConstants.getCurrentTimezone();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      CustomWidgets.showLoader();
    });

    final Map<String, dynamic> payload = {
      "eventId": eventId,
      "freelanceEcId": freelanceEcId,
      "time": null,
      "TimeZone": timeZone,
      "baseURL": baseUrl,
    };

    try {
      log('📤 Sending PDF request to: $endpoint');
      log('📦 Payload: $payload');

      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        CustomWidgets.hideLoader();
      });

      if (response.statusCode == 200) {
        log('✅ PDF Blob received');
        await savePDFToDevice(
          pdfBytes: response.data,
          fileName: fileName,
        );
      } else {
        log('❌ Failed with code: ${response.statusCode}');
        throw Exception('Failed to download PDF');
      }
    } on DioException catch (e, stack) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        CustomWidgets.hideLoader();
      });
      log('⚠️ Dio Error: ${e.message}');
      if (e.response != null) {
        log('📥 Response Code: ${e.response?.statusCode}');
        log('📥 Response Data: ${e.response?.data}');
      }
      log('🧩 Stacktrace: $stack');
      rethrow;
    } catch (e, stack) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        CustomWidgets.hideLoader();
      });
      log('⚠️ Unknown Error: $e');
      log('🧩 Stacktrace: $stack');
      rethrow;
    }
  }

  static Future<List<int>?> getContractPDF({
    required String pdfType,
    required String contractorId,
  }) async {
    const String endpoint = 'https://dev-document.showphaze.com/api/contract';
    final baseUrl = ApiUrls.socketUrl;
    final String timeZone = TimezoneConstants.getCurrentTimezone();

    final Map<String, dynamic> payload = {
      "pdfType": pdfType,
      "contractorId": contractorId,
      "TimeZone": timeZone,
      "baseURL": baseUrl,
    };

    try {
      log('📤 Fetching contract PDF from: $endpoint');
      log('📦 Payload: $payload');

      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      if (response.statusCode == 200) {
        log('✅ PDF Blob received');
        return response.data as List<int>;
      } else {
        log('❌ Failed with code: ${response.statusCode}');
        throw Exception('Failed to fetch contract PDF');
      }
    } on DioException catch (e, stack) {
      log('⚠️ Dio Error: ${e.message}');
      if (e.response != null) {
        log('📥 Response Code: ${e.response?.statusCode}');
        log('📥 Response Data: ${e.response?.data}');
      }
      log('🧩 Stacktrace: $stack');
      rethrow;
    } catch (e, stack) {
      log('⚠️ Unknown Error: $e');
      log('🧩 Stacktrace: $stack');
      rethrow;
    }
  }

  static Future<void> downloadEstimatePDF({
    String? estimateId,
    String? configurationId,
    required String eventId,
    required String fileName,
  }) async {
    const String endpoint =
        'https://dev-document.showphaze.com/api/v2/estimate';
    final baseUrl = ApiUrls.socketUrl;
    //  String timezone = await FlutterNativeTimezone.getLocalTimezone();
    // String timeZoneName = DateTime.now().timeZoneName;

    final String timeZone = TimezoneConstants.getCurrentTimezone();

    // print('Timezone: ${location.name}');

    final Map<String, dynamic> payload = {
      if (estimateId != null) "estimateId": estimateId,
      if (configurationId != null) "configurationId": configurationId,
      "eventId": eventId,
      "TimeZone": timeZone,
      "baseURL": baseUrl,
    };

    try {
      log('📤 Sending PDF request to: $endpoint');
      log('📦 Payload: $payload');

      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      if (response.statusCode == 200) {
        log('✅ PDF Blob received');
        await savePDFToDevice(
          pdfBytes: response.data,
          fileName: fileName,
        );
      } else {
        log('❌ Failed with code: ${response.statusCode}');
        throw Exception('Failed to download PDF');
      }
    } on DioException catch (e, stack) {
      log('⚠️ Dio Error: ${e.message}');
      if (e.response != null) {
        log('📥 Response Code: ${e.response?.statusCode}');
        log('📥 Response Data: ${e.response?.data}');
      }
      log('🧩 Stacktrace: $stack');
      rethrow;
    } catch (e, stack) {
      log('⚠️ Unknown Error: $e');
      log('🧩 Stacktrace: $stack');
      rethrow;
    }
  }

  static Future<void> downloadPoPDF({
    String? contractorId,
    String? token,
    required String eventId,
    required String fileName,
  }) async {
    const String endpoint = 'https://dev-document.showphaze.com/api/po';
    final baseUrl = ApiUrls.socketUrl;
    //  String timezone = await FlutterNativeTimezone.getLocalTimezone();
    final String timeZone = TimezoneConstants.getCurrentTimezone();

    // print('Timezone: ${location.name}');

    final Map<String, dynamic> payload = {
      "contractorId": contractorId,
      "token": token,
      "eventId": eventId,
      "TimeZone": timeZone,
      "baseURL": baseUrl,
    };

    try {
      log('📤 Sending PDF request to: $endpoint');
      log('📦 Payload: $payload');

      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      if (response.statusCode == 200) {
        log('✅ PDF Blob received');
        await savePDFToDevice(
          pdfBytes: response.data,
          fileName: fileName,
        );
      } else {
        log('❌ Failed with code: ${response.statusCode}');
        throw Exception('Failed to download PDF');
      }
    } on DioException catch (e, stack) {
      log('⚠️ Dio Error: ${e.message}');
      if (e.response != null) {
        log('📥 Response Code: ${e.response?.statusCode}');
        log('📥 Response Data: ${e.response?.data}');
      }
      log('🧩 Stacktrace: $stack');
      rethrow;
    } catch (e, stack) {
      log('⚠️ Unknown Error: $e');
      log('🧩 Stacktrace: $stack');
      rethrow;
    }
  }

  static Future<void> downloadSavedPoPDF({
    required String savedPoId,
    required String time,
    String? token,
    required String fileName,
  }) async {
    const String endpoint = 'https://dev-document.showphaze.com/api/po';
    final baseUrl = ApiUrls.socketUrl;
    final String timeZone = TimezoneConstants.getCurrentTimezone();

    final Map<String, dynamic> payload = {
      "savedPoId": savedPoId,
      "time": time,
      "token": token,
      "TimeZone": timeZone,
      "baseURL": baseUrl,
    };

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      CustomWidgets.showLoader();
    });

    try {
      log('📤 Sending PDF request to: $endpoint');
      log('📦 Payload: $payload');

      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        CustomWidgets.hideLoader();
      });

      if (response.statusCode == 200) {
        log('✅ PDF Blob received');
        await savePDFToDevice(
          pdfBytes: response.data,
          fileName: fileName,
        );
      } else {
        log('❌ Failed with code: ${response.statusCode}');
        throw Exception('Failed to download PDF');
      }
    } on DioException catch (e, stack) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        CustomWidgets.hideLoader();
      });
      log('⚠️ Dio Error: ${e.message}');
      if (e.response != null) {
        log('📥 Response Code: ${e.response?.statusCode}');
        log('📥 Response Data: ${e.response?.data}');
      }
      log('🧩 Stacktrace: $stack');
      rethrow;
    } catch (e, stack) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        CustomWidgets.hideLoader();
      });
      log('⚠️ Unknown Error: $e');
      log('🧩 Stacktrace: $stack');
      rethrow;
    }
  }

  static Future<void> downloadSowPDF({
    required String contractorId,
    required String token,
    required String eventId,
    required String fileName,
    required bool isAdmin,
  }) async {
    const String endpoint = 'https://dev-document.showphaze.com/api/sow';
    final baseUrl = ApiUrls.socketUrl;
    //  String timezone = await FlutterNativeTimezone.getLocalTimezone();
    final String timeZone = TimezoneConstants.getCurrentTimezone();
    // print('Timezone: ${location.name}');

    final Map<String, dynamic> payload = {
      "contractorId": contractorId,
      "isAdmin": isAdmin,
      "token": token,
      "eventId": eventId,
      "TimeZone": timeZone,
      "baseURL": baseUrl,
    };

    try {
      log('📤 Sending PDF request to: $endpoint');
      log('📦 Payload: $payload');

      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      if (response.statusCode == 200) {
        log('✅ PDF Blob received');
        await savePDFToDevice(
          pdfBytes: response.data,
          fileName: fileName,
        );
      } else {
        log('❌ Failed with code: ${response.statusCode}');
        throw Exception('Failed to download PDF');
      }
    } on DioException catch (e, stack) {
      log('⚠️ Dio Error: ${e.message}');
      if (e.response != null) {
        log('📥 Response Code: ${e.response?.statusCode}');
        log('📥 Response Data: ${e.response?.data}');
      }
      log('🧩 Stacktrace: $stack');
      rethrow;
    } catch (e, stack) {
      log('⚠️ Unknown Error: $e');
      log('🧩 Stacktrace: $stack');
      rethrow;
    }
  }

  static Future<void> downloadDepositPDF({
    String? estimateId,
    int? depositPercent,
    String? depositInvoiceId,
    required String eventId,
    required String fileName,
  }) async {
    const String endpoint =
        'https://dev-document.showphaze.com/api/v2/depositInvoice';
    final baseUrl = ApiUrls.socketUrl;
    //  String timezone = await FlutterNativeTimezone.getLocalTimezone();
    final String timeZone = TimezoneConstants.getCurrentTimezone();

    // print('Timezone: ${location.name}');

    final Map<String, dynamic> payload = {
      if (estimateId != null) "estimateId": estimateId,
      if (depositPercent != null) "depositPercent": depositPercent,
      if (depositInvoiceId != null) "depositInvoiceId": depositInvoiceId,
      "eventId": eventId,
      "TimeZone": timeZone,
      "baseURL": baseUrl,
    };

    try {
      log('📤 Sending PDF request to: $endpoint');
      log('📦 Payload: $payload');

      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      if (response.statusCode == 200) {
        log('✅ PDF Blob received');
        await savePDFToDevice(
          pdfBytes: response.data,
          fileName: fileName,
        );
      } else {
        log('❌ Failed with code: ${response.statusCode}');
        throw Exception('Failed to download PDF');
      }
    } on DioException catch (e, stack) {
      log('⚠️ Dio Error: ${e.message}');
      if (e.response != null) {
        log('📥 Response Code: ${e.response?.statusCode}');
        log('📥 Response Data: ${e.response?.data}');
      }
      log('🧩 Stacktrace: $stack');
      rethrow;
    } catch (e, stack) {
      log('⚠️ Unknown Error: $e');
      log('🧩 Stacktrace: $stack');
      rethrow;
    }
  }

  static Future<void> downloadInvoicePDF({
    String? inVoiceId,
    required String eventId,
    required String fileName,
  }) async {
    const String endpoint = 'https://dev-document.showphaze.com/api/v2/invoice';
    final baseUrl = ApiUrls.socketUrl;
    //  String timezone = await FlutterNativeTimezone.getLocalTimezone();
    final String timeZone = TimezoneConstants.getCurrentTimezone();
    // print('Timezone: ${location.name}');

    final Map<String, dynamic> payload = {
      if (inVoiceId != null) "invoiceId": inVoiceId,
      "eventId": eventId,
      "TimeZone": timeZone,
      "baseURL": baseUrl,
    };

    try {
      log('📤 Sending PDF request to: $endpoint');
      log('📦 Payload: $payload');

      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      if (response.statusCode == 200) {
        log('✅ PDF Blob received');
        await savePDFToDevice(
          pdfBytes: response.data,
          fileName: fileName,
        );
      } else {
        log('❌ Failed with code: ${response.statusCode}');
        throw Exception('Failed to download PDF');
      }
    } on DioException catch (e, stack) {
      log('⚠️ Dio Error: ${e.message}');
      if (e.response != null) {
        log('📥 Response Code: ${e.response?.statusCode}');
        log('📥 Response Data: ${e.response?.data}');
      }
      log('🧩 Stacktrace: $stack');
      rethrow;
    } catch (e, stack) {
      log('⚠️ Unknown Error: $e');
      log('🧩 Stacktrace: $stack');
      rethrow;
    }
  }

  static Future<bool> _checkAndRequestStoragePermission() async {
    if (!Platform.isAndroid) {
      return true; // iOS doesn't need storage permission for app documents directory
    }

    try {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = androidInfo.version.sdkInt;

      // For Android 13+ (API 33+), we don't need WRITE_EXTERNAL_STORAGE
      // For Android 10-12 (API 29-32), request WRITE_EXTERNAL_STORAGE
      // For Android 9 and below, request WRITE_EXTERNAL_STORAGE
      Permission permission;

      if (sdkInt >= 33) {
        // Android 13+ doesn't require storage permission for Downloads folder via MediaStore
        // But we're using direct file access, so we need to handle this differently
        // For now, we'll use app-specific directory which doesn't need permission
        return true;
      } else if (sdkInt >= 30) {
        // Android 11-12: Try MANAGE_EXTERNAL_STORAGE first, fallback to app directory
        permission = Permission.manageExternalStorage;
      } else {
        // Android 10 and below
        permission = Permission.storage;
      }

      final status = await permission.request();

      if (status.isGranted) {
        return true;
      }

      if (status.isPermanentlyDenied) {
        CustomWidgets.errorSnackBar(
          content: 'Storage permission denied. Please enable it in settings.',
        );
        await openAppSettings();
        return false;
      } else {
        CustomWidgets.errorSnackBar(
          content: 'Storage permission is required to save the PDF.',
        );
        return false;
      }
    } catch (e) {
      log('⚠️ Permission error: $e');
      // If permission check fails, try to proceed anyway
      return true;
    }
  }

  static Future<void> downloadRateListPDF({
    required String fileName,
    required Map<String, dynamic> additionalData,
  }) async {
    const String endpoint = 'https://dev-document.showphaze.com/api/event-rate';
    final baseUrl = ApiUrls.socketUrl;
    final String timeZone = TimezoneConstants.getCurrentTimezone();

    final Map<String, dynamic> payload = {
      "TimeZone": timeZone,
      "baseURL": baseUrl,
    };
    payload.addAll(additionalData);
    CustomWidgets.showLoader();
    try {
      log('📤 Sending PDF request to: $endpoint');
      log('📦 Payload: $payload');

      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      if (response.statusCode == 200) {
        log('✅ PDF Blob received');

        // Check and request permissions before saving
        final hasPermission = await _checkAndRequestStoragePermission();

        Directory dir;
        if (Platform.isAndroid) {
          if (hasPermission) {
            // Try to use Downloads directory
            dir = Directory('/storage/emulated/0/Download');

            // Verify the directory exists and is accessible
            if (!await dir.exists()) {
              log('⚠️ Downloads directory not accessible, using app directory');
              dir = await getExternalStorageDirectory() ??
                  await getApplicationDocumentsDirectory();
            }
          } else {
            // Use app-specific directory (doesn't require permission)
            dir = await getExternalStorageDirectory() ??
                await getApplicationDocumentsDirectory();
          }
        } else {
          dir = await getApplicationDocumentsDirectory();
        }

        String newPath = "${dir.path}/ShowPhaze";
        final myDir = Directory(newPath);
        if (!await myDir.exists()) {
          await myDir.create(recursive: true);
        }

        final String path = '$newPath/$fileName.pdf';
        final File file = File(path);
        await file.writeAsBytes(response.data);
        log('PDF saved to $path');

        CustomWidgets.hideLoader();

        if (await file.exists()) {
          log('File exists: $path');

          // Open PDF for preview
          await OpenFilex.open(path);

          // CustomWidgets.successSnackBar(
          //   content:
          //       'PDF opened successfully. File saved to Downloads/ShowPhaze',
          // );
        } else {
          log('File not found: $path');
          CustomWidgets.errorSnackBar(content: 'Failed to save PDF');
        }
      } else {
        log('❌ Failed with code: ${response.statusCode}');
        throw Exception('Failed to download PDF');
      }
    } on DioException catch (e, stack) {
      log('⚠️ Dio Error: ${e.message}');
      if (e.response != null) {
        log('📥 Response Code: ${e.response?.statusCode}');
        log('📥 Response Data: ${e.response?.data}');
      }
      log('🧩 Stacktrace: $stack');
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(
          content: 'Error downloading PDF: ${e.message}');
      rethrow;
    } catch (e, stack) {
      log('⚠️ Unknown Error: $e');
      log('🧩 Stacktrace: $stack');
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: 'Error: ${e.toString()}');
      rethrow;
    }
  }

  static Future<List<int>?> fetchRateListPDF({
    required Map<String, dynamic> additionalData,
  }) async {
    const String endpoint = 'https://dev-document.showphaze.com/api/event-rate';
    final baseUrl = ApiUrls.socketUrl;
    final String timeZone = TimezoneConstants.getCurrentTimezone();

    final Map<String, dynamic> payload = {
      "TimeZone": timeZone,
      "baseURL": baseUrl,
    };
    payload.addAll(additionalData);

    try {
      log('📤 Fetching PDF from: $endpoint');
      log('📦 Payload: $payload');

      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      if (response.statusCode == 200) {
        log('✅ PDF Blob received');
        return response.data as List<int>;
      } else {
        log('❌ Failed with code: ${response.statusCode}');
        throw Exception('Failed to fetch PDF');
      }
    } on DioException catch (e, stack) {
      log('⚠️ Dio Error: ${e.message}');
      if (e.response != null) {
        log('📥 Response Code: ${e.response?.statusCode}');
        log('📥 Response Data: ${e.response?.data}');
      }
      log('🧩 Stacktrace: $stack');
      CustomWidgets.errorSnackBar(content: 'Error fetching PDF: ${e.message}');
      rethrow;
    } catch (e, stack) {
      log('⚠️ Unknown Error: $e');
      log('🧩 Stacktrace: $stack');
      CustomWidgets.errorSnackBar(content: 'Error: ${e.toString()}');
      rethrow;
    }
  }

  static Future<void> savePDFToDevice({
    required List<int> pdfBytes,
    required String fileName,
  }) async {
    CustomWidgets.showLoader();
    try {
      // Check and request permissions before saving
      final hasPermission = await _checkAndRequestStoragePermission();

      Directory dir;
      if (Platform.isAndroid) {
        if (hasPermission) {
          // Try to use Downloads directory
          dir = Directory('/storage/emulated/0/Download');

          // Verify the directory exists and is accessible
          if (!await dir.exists()) {
            log('⚠️ Downloads directory not accessible, using app directory');
            dir = await getExternalStorageDirectory() ??
                await getApplicationDocumentsDirectory();
          }
        } else {
          // Use app-specific directory (doesn't require permission)
          dir = await getExternalStorageDirectory() ??
              await getApplicationDocumentsDirectory();
        }
      } else {
        dir = await getApplicationDocumentsDirectory();
      }

      String newPath = "${dir.path}/ShowPhaze";
      final myDir = Directory(newPath);
      if (!await myDir.exists()) {
        await myDir.create(recursive: true);
      }

      String path = '$newPath/$fileName.pdf';
      File file = File(path);

      int counter = 1;
      while (await file.exists()) {
        path = '$newPath/$fileName ($counter).pdf';
        file = File(path);
        counter++;
      }

      await file.writeAsBytes(pdfBytes);
      log('PDF saved to $path');

      CustomWidgets.hideLoader();

      if (await file.exists()) {
        log('File exists: $path');
        CustomWidgets.successSnackBar(
          content: 'PDF saved successfully to Downloads/ShowPhaze',
        );
      } else {
        log('File not found: $path');
        CustomWidgets.errorSnackBar(content: 'Failed to save PDF');
      }
    } catch (e, stack) {
      log('⚠️ Error saving PDF: $e');
      log('🧩 Stacktrace: $stack');
      CustomWidgets.hideLoader();
      CustomWidgets.errorSnackBar(content: 'Error saving PDF: ${e.toString()}');
      rethrow;
    }
  }

  static Future<void> downloadPositionListPDF({
    String? configurationId,
    required String eventId,
    required String fileName,
  }) async {
    const String endpoint =
        'https://dev-document.showphaze.com/api/position-list';
    final baseUrl = ApiUrls.socketUrl;
    final String timeZone = TimezoneConstants.getCurrentTimezone();

    final Map<String, dynamic> payload = {
      if (configurationId != null) "configurationId": configurationId,
      "eventId": eventId,
      "TimeZone": timeZone,
      "baseURL": baseUrl,
    };

    try {
      log('📤 Sending PDF request to: $endpoint');
      log('📦 Payload: $payload');

      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      if (response.statusCode == 200) {
        log('✅ PDF Blob received');
        await savePDFToDevice(
          pdfBytes: response.data,
          fileName: fileName,
        );
      } else {
        log('❌ Failed with code: ${response.statusCode}');
        throw Exception('Failed to download PDF');
      }
    } on DioException catch (e, stack) {
      log('⚠️ Dio Error: ${e.message}');
      if (e.response != null) {
        log('📥 Response Code: ${e.response?.statusCode}');
        log('📥 Response Data: ${e.response?.data}');
      }
      log('🧩 Stacktrace: $stack');
      rethrow;
    } catch (e, stack) {
      log('⚠️ Unknown Error: $e');
      log('🧩 Stacktrace: $stack');
      rethrow;
    }
  }

  static Future<void> downloadSignInSheetPDF({
    required String eventId,
    required String fileName,
  }) async {
    CustomWidgets.showLoader();
    try {
      const String endpoint =
          'https://dev-document.showphaze.com/api/sign-in-sheet';
      final baseUrl = ApiUrls.socketUrl;
      final String timeZone = TimezoneConstants.getCurrentTimezone();

      final Map<String, dynamic> payload = {
        "eventId": eventId,
        "TimeZone": timeZone,
        "baseURL": baseUrl,
      };

      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      if (response.statusCode == 200) {
        log('✅ PDF Blob received');
        await savePDFToDevice(
          pdfBytes: response.data,
          fileName: fileName,
        );
      } else {
        log('❌ Failed with code: ${response.statusCode}');
        throw Exception('Failed to download PDF');
      }
    } on DioException catch (e, stack) {
      log('⚠️ Dio Error: ${e.message}');
      if (e.response != null) {
        log('📥 Response Code: ${e.response?.statusCode}');
        log('📥 Response Data: ${e.response?.data}');
      }
      log('🧩 Stacktrace: $stack');
      rethrow;
    } catch (e, stack) {
      log('⚠️ Unknown Error: $e');
      log('🧩 Stacktrace: $stack');
      rethrow;
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  static Future<void> downloadContractorListPdf(
      String eventId, bool isDateWise, List<String>? sessionIds) async {
    CustomWidgets.showLoader();
    try {
      const String endpoint =
          'https://dev-document.showphaze.com/api/contractor-list';
      final baseUrl = ApiUrls.socketUrl;
      final String timeZone = TimezoneConstants.getCurrentTimezone();

      final Map<String, dynamic> payload = {
        "eventId": eventId,
        "TimeZone": timeZone,
        "baseURL": baseUrl,
        "dateWise": isDateWise,
        "sessionIds": sessionIds
      };

      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      if (response.statusCode == 200) {
        log('✅ PDF Blob received');
        await savePDFToDevice(
          pdfBytes: response.data,
          fileName:
              'contractor-list-${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}',
        );
      } else {
        log('❌ Failed with code: ${response.statusCode}');
        throw Exception('Failed to download PDF');
      }
    } on DioException catch (e, stack) {
      log('⚠️ Dio Error: ${e.message}');
      if (e.response != null) {
        log('📥 Response Code: ${e.response?.statusCode}');
        log('📥 Response Data: ${e.response?.data}');
      }
      log('🧩 Stacktrace: $stack');
      rethrow;
    } catch (e, stack) {
      log('⚠️ Unknown Error: $e');
      log('🧩 Stacktrace: $stack');
      rethrow;
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  static Future<void> downloadContractorListClientPdf(String eventId) async {
    CustomWidgets.showLoader();
    try {
      const String endpoint =
          'https://dev-document.showphaze.com/api/contractor-list-client';
      final baseUrl = ApiUrls.socketUrl;
      final String timeZone = TimezoneConstants.getCurrentTimezone();

      final Map<String, dynamic> payload = {
        "eventId": eventId,
        "TimeZone": timeZone,
        "baseURL": baseUrl,
      };

      final response = await _dio.post(
        endpoint,
        data: payload,
      );

      if (response.statusCode == 200) {
        log('✅ PDF Blob received');
        await savePDFToDevice(
          pdfBytes: response.data,
          fileName:
              'contractor-list-client-${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}',
        );
      } else {
        log('❌ Failed with code: ${response.statusCode}');
        throw Exception('Failed to download PDF');
      }
    } on DioException catch (e, stack) {
      log('⚠️ Dio Error: ${e.message}');
      if (e.response != null) {
        log('📥 Response Code: ${e.response?.statusCode}');
        log('📥 Response Data: ${e.response?.data}');
      }
      log('🧩 Stacktrace: $stack');
      rethrow;
    } catch (e, stack) {
      log('⚠️ Unknown Error: $e');
      log('🧩 Stacktrace: $stack');
      rethrow;
    } finally {
      CustomWidgets.hideLoader();
    }
  }
}
