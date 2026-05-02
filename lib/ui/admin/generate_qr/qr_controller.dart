import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as Dio;
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:showphaze/app_flavor.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/event_info_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class QRCodeController extends GetxController {
  final RxList<EventInfoModel> events = <EventInfoModel>[].obs;
  final RxList<SessionInfoModel> sessions = <SessionInfoModel>[].obs;
  final RxList<SessionInfoModel> sessionDates = <SessionInfoModel>[].obs;
  final Rxn<String> selectedEventId = Rxn<String>();
  final Rxn<String> selectedEventName = Rxn<String>();
  final Rxn<String> selectedEventTimeZone = Rxn<String>();
  final Rxn<String> selectedSessionId = Rxn<String>();
  final Rxn<String> selectedSessionName = Rxn<String>();
  final Rxn<String> base64value = Rxn<String>();
  final Rxn<DateTime> selectedDate = Rxn<DateTime>();
  final Rxn<Uint8List> qrCodeImage = Rxn<Uint8List>();
  final Rxn<Uint8List> appQrCodeImage = Rxn<Uint8List>();
  final TextEditingController dateController = TextEditingController();

  Future<void> fetchEvents({String? eventName = ''}) async {
    try {
      CustomWidgets.showLoader();
      final response = await DioClient()
          .get("${ApiUrls.getAllEventForQRCode}?search=$eventName");
      clearSelection();
      Get.back();

      if (response != null) {
        final parsedResponse = ListResponse<EventInfoModel>.fromJson(
          response.data,
          (json) => EventInfoModel.fromJson(json),
        );

        if (parsedResponse.success ?? false) {
          events.assignAll(parsedResponse.data ?? []);
          events.refresh(); // Force update observers
        } else {
          // CustomWidgets.errorSnackBar(
          //     content: parsedResponse.message ?? "Failed to load events");
        }
      }
    } catch (e) {
      Get.back();
      CustomWidgets.errorSnackBar(content: "Error fetching events: $e");
    }
  }

  Future<void> fetchSessions(String eventId) async {
    try {
      CustomWidgets.showLoader();
      final response = await DioClient()
          .get("${ApiUrls.getAllSessionsOfEventForQRCode}?eventId=$eventId");
      Get.back();

      if (response != null) {
        final parsedResponse = ListResponse<SessionInfoModel>.fromJson(
          response.data,
          (json) => SessionInfoModel.fromJson(json),
        );

        if (parsedResponse.success ?? false) {
          sessions.value = parsedResponse.data ?? [];
          sessions.refresh(); // Force update observers
          selectedSessionId.value = null;
          sessionDates.value = [];
          selectedDate.value = null;
        } else {
          CustomWidgets.errorSnackBar(
              content: parsedResponse.message ?? "Failed to load sessions");
        }
      }
    } catch (e) {
      Get.back();
      CustomWidgets.errorSnackBar(content: "Error fetching sessions: $e");
    }
  }

  Future<void> fetchSessionDates(String sessionId) async {
    CustomWidgets.showLoader();
    await DioClient()
        .get("${ApiUrls.getAllSessionDates}?sessionId=$sessionId")
        .then((value) async {
      Get.back();
      var response = ListResponse<SessionInfoModel>.fromJson(
        value?.data,
        (json) => SessionInfoModel.fromJson(json),
      );
      if (response.success ?? false) {
        sessionDates.value = response.data ?? [];
        sessionDates.refresh();
        selectedDate.value = null;
      } else {
        CustomWidgets.errorSnackBar(
            content: response.message ?? "Failed to load dates");
      }
    });
  }

  Future<void> generateQRCode() async {
    if (selectedEventId.value == null) {
      CustomWidgets.errorSnackBar(content: "Please select event");
      return;
    }
    if (selectedSessionId.value == null) {
      CustomWidgets.errorSnackBar(content: "Please select session");
      return;
    }
    // 1. Create your JSON data structure
    final jsonData = {
      "eventData": {
        "_id": selectedEventId.value,
        "eventName": selectedEventName.value,
        "eventTimezone": selectedEventTimeZone.value,
        "name": selectedEventName.value
      },
      "sessionData": {
        "_id": selectedSessionId.value,
        "sessionName": selectedSessionName.value,
        "name": selectedSessionName.value
      },
      if (selectedDate.value != null)
        "selectedDate": {
          "_id": DateFormat('yyyy-MM-dd').format(selectedDate.value!),
          "name": DateFormat('E MM/dd/yyyy').format(selectedDate.value!),
        }
    };

    // 2. Convert to JSON string
    final jsonString = jsonEncode(jsonData);

    // 3. Encode to Base64
    final base64String = base64Encode(utf8.encode(jsonString));
    String? url = AppFlavor.appFlavor == Flavor.prod
        ? "https://app.showphaze.com"
        : "https://dev-app.showphaze.com";

    base64value(
        "$url/qr/?email=true&redirect=%27/qr-data%27&data=$base64String");
    final qrHashUrl =
        "$url/qr/?email=true&redirect=%27/qr-data%27&data=$base64String";

    // 5. Create painter to render QR
    //solved
    final painter = QrPainter(
      data: qrHashUrl,
      version: QrVersions.auto,
      gapless: true,
      errorCorrectionLevel: QrErrorCorrectLevel.M,
      color: Colors.black,
      emptyColor: Colors.white,
    );

    // 6. Convert to image
    final imageData = await painter.toImageData(400.0);

    // 7. Use the image data (save to file, display in UI, etc.)
    if (imageData != null) {
      qrCodeImage.value = imageData.buffer.asUint8List();
      // Use these bytes for your QR code image
      // log('QR Code generated successfully!');
      // log('Base64 payload: $qrHashUrl');
    } else {
      throw Exception('Failed to generate QR code');
    }
  }

  Future<void> generateAppQRCode() async {
    final painter = QrPainter(
      data: ApiUrls.smartRedirect,
      version: QrVersions.auto,
      gapless: true,
      errorCorrectionLevel: QrErrorCorrectLevel.M,
      color: Colors.black,
      emptyColor: Colors.white,
    );

    // 6. Convert to image
    final imageData = await painter.toImageData(400.0);

    // 7. Use the image data (save to file, display in UI, etc.)
    if (imageData != null) {
      appQrCodeImage.value = imageData.buffer.asUint8List();
    } else {
      throw Exception('Failed to generate QR code');
    }
  }

  Future<void> shareQRCode(List<String> emails) async {
    if (qrCodeImage.value == null) return;

    CustomWidgets.showLoader();
    final formData = Dio.FormData.fromMap({
      'files': Dio.MultipartFile.fromBytes(
        qrCodeImage.value!,
        filename: 'qrcode.jpg',
        contentType: Dio.DioMediaType('image/jpeg', 'image/jpg'),
      ),
      'emailData': json.encode(emails
          .map((email) => {'email': CustomWidgets.sanitizeEmail(email)})
          .toList()),
    });
    // log(formData.files.single.value.filename);
    // log(formData.fields);

    await DioClient()
        .post(
      "${ApiUrls.shareQRCodeFile}?eventId=${selectedEventId.value}&sessionId=${selectedSessionId.value}",
      formData,
    )
        .then((response) async {
      Get.back();
      if (response?.data['success'] ?? false) {
        CustomWidgets.successSnackBar(
            content: response?.data['message'] ??
                "QR code has been successfully shared via email!");
        await Future.delayed(const Duration(milliseconds: 500));
        clearSelection();
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data['message'] ?? "Failed to share QR code");
      }
    });
  }

  Future<void> shareAppQRCode(List<String> emails) async {
    if (appQrCodeImage.value == null) return;

    CustomWidgets.showLoader();
    final formData = Dio.FormData.fromMap({
      'files': Dio.MultipartFile.fromBytes(
        appQrCodeImage.value!,
        filename: 'app-qrcode.jpg',
        contentType: Dio.DioMediaType('image/jpeg', 'image/jpg'),
      ),
      'emailData': json.encode(emails
          .map((email) => {'email': CustomWidgets.sanitizeEmail(email)})
          .toList()),
      "appLink": ApiUrls.smartRedirect
    });
    // log(formData.files.single.value.filename);
    // log(formData.fields);

    await DioClient()
        .post(
      ApiUrls.shareAppQRCode,
      formData,
    )
        .then((response) async {
      Get.back();
      if (response?.data['success'] ?? false) {
        CustomWidgets.successSnackBar(
            content: response?.data['message'] ??
                "App QR code has been successfully shared via email!");
        await Future.delayed(const Duration(milliseconds: 500));
        clearSelection();
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data['message'] ?? "Failed to share QR code");
      }
    });
  }

  @override
  void onInit() {
    super.onInit();
    // Initialize other controller variables here
    events.refresh();
    sessions.refresh();
    sessionDates.refresh();
  }

  @override
  void onReady() {
    super.onReady();
    fetchEvents().then((value) {
      selectedEventId.value = null;
      events.refresh();
    });
  }

  void clearSelection() {
    // selectedEventId.value = null;
    selectedSessionId.value = null;
    selectedSessionName.value = null;
    selectedDate.value = null;
    base64value.value = null;
    // sessions.value = [];
    // sessionDates.value = [];
    dateController.clear();
    qrCodeImage.value = null;
  }
}
