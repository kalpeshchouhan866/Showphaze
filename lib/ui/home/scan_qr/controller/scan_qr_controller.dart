import 'dart:convert';
import 'dart:developer';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/qr_event_data_model.dart';
import 'package:showphaze/ui/home/scan_qr/scan_qr_detail_dialog.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class ScanQrController extends GetxController {
  RxString eventId = "".obs;
  RxString sessionId = "".obs;
  RxString givenDate = "".obs;
  RxBool isLoading = false.obs;

  var eventData = QrEventDataModel().obs;

  RxString lastQRGenerateTime = "".obs;

  void decodeQrData(String input) {
    log('🔍 Decoding QR data...');
    try {
      String? base64Data;

      if (input.startsWith("http://") || input.startsWith("https://")) {
        Uri uri = Uri.parse(input);
        base64Data = uri.queryParameters['data'];
      } else {
        base64Data = input;
      }

      if (base64Data == null || base64Data.isEmpty) {
        throw Exception("Missing or invalid 'data' parameter in QR code.");
      }

      String decodedString = utf8.decode(base64.decode(base64Data));
      Map<String, dynamic> jsonData = json.decode(decodedString);

      eventId.value = jsonData["eventData"]["_id"] ?? "";
      sessionId.value = jsonData["sessionData"]["_id"] ?? "";

      if (jsonData["selectedDate"] != null) {
        givenDate.value = jsonData["selectedDate"]["date"] ?? "";
      }

      log('✅ QR decoded - EventId: ${eventId.value}, SessionId: ${sessionId.value}');

      eventData.value = QrEventDataModel();

      if (eventId.value.isNotEmpty && sessionId.value.isNotEmpty) {
        fetchSessionDates();
      } else {
        log('❌ Invalid event or session ID');
        CustomWidgets.errorSnackBar(content: "Invalid QR code data");
        // ✅ DON'T call Get.back() here
      }
    } catch (e) {
      log('❌ Error decoding QR data: $e');
      CustomWidgets.errorSnackBar(
          content: "Invalid QR code. Please scan a valid QR code.");
      // ✅ DON'T call Get.back() here
    }
  }

  Future<void> fetchSessionDates() async {
    isLoading.value = true;
    await DioClient()
        .get(
            "${ApiUrls.fetchAssignedContractorPositions}?eventId=${eventId.value}&sessionId=${sessionId.value}")
        .then((value) async {
      // CustomWidgets.hideLoader();
      // Get.back();
      if (value != null) {
        var response = SingleResponse<QrEventDataModel>.fromJson(
          value.data,
          (json) => QrEventDataModel.fromJson(json),
        );
        eventData.value = response.data ?? QrEventDataModel();
      } else {
        CustomWidgets.errorSnackBar(
            content: value?.data['message'] ?? "Failed to load");
      }
      isLoading.value = false;
    });
  }

  Future<void> retrieveQRGenerateTimeLogs(String positionId) async {
    CustomWidgets.showLoader();
    await DioClient()
        .get("${ApiUrls.retrieveQRGenerateTimeLogs}?positionId=$positionId")
        .then((response) async {
      CustomWidgets.hideLoader();
      // Get.back();
      lastQRGenerateTime.value = '';
      if (response?.data['success'] ?? false) {
        lastQRGenerateTime.value =
            response?.data["data"]["latestLog"]["QRGenerateTime"];
      } else {
        // CustomWidgets.errorSnackBar(
        //     content: response?.data['message'] ?? "Failed to load");
      }
    });
  }

  Future<void> refetchSessionDates() async {
    // Silently refetch data without showing loader
    await DioClient()
        .get(
            "${ApiUrls.fetchAssignedContractorPositions}?eventId=${eventId.value}&sessionId=${sessionId.value}")
        .then((value) async {
      if (value != null) {
        var response = SingleResponse<QrEventDataModel>.fromJson(
          value.data,
          (json) => QrEventDataModel.fromJson(json),
        );
        eventData.value = response.data ?? QrEventDataModel();
        log('✅ Session data refetched successfully');
      }
    });
  }

  Future<void> hitUpdateCheckInCheckOut(
    Map<String, dynamic> payload,
    String qrCodeGenerateTime, {
    Function? onSuccess, // ✅ Add optional success callback
  }) async {
    CustomWidgets.showLoader();
    try {
      await DioClient()
          .put("${ApiUrls.updateCheckInCheckOut}?eventId=$eventId", payload)
          .then((response) async {
        // ✅ Hide loader first

        if (response?.statusCode == 200) {
          try {
            await DioClient()
                .put("${ApiUrls.addQRGenerateTimeLog}?eventId=$eventId", {
              "positionId": payload['positions'][0]["id"],
              "QRGenerateTime": qrCodeGenerateTime
            });
          } catch (e) {
            log('⚠️ Failed to add QR generate time log: $e');
          }

          // Show success message
          CustomWidgets.successSnackBar(content: response?.data["message"]);

          // ✅ Refetch the latest data before calling success callback
          await refetchSessionDates();

          // ✅ Call success callback if provided
          if (onSuccess != null) {
            await onSuccess();
          }
        } else {
          CustomWidgets.errorSnackBar(
              content: response?.data['message'] ?? "Failed to load");
        }
      });
    } catch (e) {
      CustomWidgets.hideLoader(); // ✅ Make sure to hide loader on error
      log('❌ Error in hitUpdateCheckInCheckOut: $e');
      CustomWidgets.errorSnackBar(
          content: "An error occurred while submitting");
    } finally {
      CustomWidgets.hideLoader();
    }
  }
}
