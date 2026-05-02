import 'dart:developer';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class TravelDayController extends GetxController {
  var isLoading = false.obs;
  RxBool isDataModified = false.obs;

  String convertTravelDayTypeFromApi(String apiValue) {
    switch (apiValue) {
      case 'proceedingPosition':
        return 'Proceeding Position';
      case 'followingPosition':
        return 'Following Position';
      case 'both':
        return 'Both';
      default:
        return 'Both';
    }
  }

  String convertTravelDayTypeToApi(String displayValue) {
  switch (displayValue) {
    case 'Proceeding Position':
      return 'proceedingPosition';
    case 'Following Position':
      return 'followingPosition';
    case 'Both':
      return 'both';
    default:
      return 'proceedingPosition';
  }
}

  String convertRateFromApi(String apiValue) {
    switch (apiValue) {
      case 'fullDay':
        return 'Full Day';
      case 'halfDay':
        return 'Half Day';
      case 'custom':
        return 'Custom Amount';
      default:
        return 'Full Day';
    }
  }

  String convertChargesFromApi(String apiValue) {
    switch (apiValue) {
      case 'contractor':
        return 'Contractor Only';
      case 'customer':
        return 'Customer Only';
      case 'both':
        return 'Both';
      default:
        return 'Contractor Only';
    }
  }

  String convertCustomRateTypeFromApi(String apiValue) {
    switch (apiValue) {
      case 'perDay':
        return 'Per Day';
      case 'lumpSum':
        return 'Lump Sum';
      default:
        return 'Per Day';
    }
  }

  // Convert display values to API values
  String _convertTravelDayType(String type) {
    switch (type) {
      case 'Proceeding Position':
        return 'proceedingPosition';
      case 'Following Position':
        return 'followingPosition';
      case 'Both':
        return 'both';
      default:
        return 'proceedingPosition';
    }
  }

  String _convertRate(String rate) {
    switch (rate) {
      case 'Full Day':
        return 'fullDay';
      case 'Half Day':
        return 'halfDay';
      case 'Custom Amount':
        return 'custom';
      default:
        return 'fullDay';
    }
  }

  String _convertChargesAppliedTo(String charges) {
    switch (charges) {
      case 'Contractor Only':
        return 'contractor';
      case 'Customer Only':
        return 'customer';
      case 'Both':
        return 'both';
      default:
        return 'contractor';
    }
  }

  String _convertCustomRateType(String type) {
    switch (type) {
      case 'Per Day':
        return 'perDay';
      case 'Lump Sum':
        return 'lumpSum';
      default:
        return 'perDay';
    }
  }

  String _formatDateForApi(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Add travel days - called when Per Diem is OFF (Proceeding/Following/Both without table)
  Future<void> addTravelDay({
    required String eventId,
    required String positionId,
    required String travelDayType,
    required int numberOfDays,
    required String rate,
    required String chargesAppliedTo,
    required String note,
    double? customRateValue,
    String customRateType = 'Per Day',
    required DateTime positionStartDate,
    bool isEditMode = false,
  }) async {
    try {
      CustomWidgets.showLoader();

      // Generate travel details based on travel day type
      List<Map<String, dynamic>> travelDetails = [];
      String apiTravelDayType = _convertTravelDayType(travelDayType);

      if (travelDayType == 'Proceeding Position') {
        // Generate dates before position start date
        for (int i = numberOfDays; i >= 1; i--) {
          DateTime date = positionStartDate.subtract(Duration(days: i));
          travelDetails.add({
            'date': _formatDateForApi(date),
            'rate': _convertRate(rate),
            'customRateValue':
                rate == 'Custom Amount' ? (customRateValue ?? 0) : 0,
            'chargesAppliesTo': _convertChargesAppliedTo(chargesAppliedTo),
            'customRateType': _convertCustomRateType(customRateType),
          });
        }
      } else if (travelDayType == 'Following Position') {
        // Generate dates after position start date
        for (int i = 1; i <= numberOfDays; i++) {
          DateTime date = positionStartDate.add(Duration(days: i));
          travelDetails.add({
            'date': _formatDateForApi(date),
            'rate': _convertRate(rate),
            'customRateValue':
                rate == 'Custom Amount' ? (customRateValue ?? 0) : 0,
            'chargesAppliesTo': _convertChargesAppliedTo(chargesAppliedTo),
            'customRateType': _convertCustomRateType(customRateType),
          });
        }
      } else if (travelDayType == 'Both') {
        // Generate dates before position start date
        for (int i = numberOfDays; i >= 1; i--) {
          DateTime date = positionStartDate.subtract(Duration(days: i));
          travelDetails.add({
            'date': _formatDateForApi(date),
            'rate': _convertRate(rate),
            'customRateValue':
                rate == 'Custom Amount' ? (customRateValue ?? 0) : 0,
            'chargesAppliesTo': _convertChargesAppliedTo(chargesAppliedTo),
            'customRateType': _convertCustomRateType(customRateType),
          });
        }
        // Generate dates after position start date
        for (int i = 1; i <= numberOfDays; i++) {
          DateTime date = positionStartDate.add(Duration(days: i));
          travelDetails.add({
            'date': _formatDateForApi(date),
            'rate': _convertRate(rate),
            'customRateValue':
                rate == 'Custom Amount' ? (customRateValue ?? 0) : 0,
            'chargesAppliesTo': _convertChargesAppliedTo(chargesAppliedTo),
            'customRateType': _convertCustomRateType(customRateType),
          });
        }
      }

      Map<String, dynamic> payload = {
        'positionIds': [
          {
            'id': positionId,
            'travelDay': {
              'travelDayType': apiTravelDayType,
              'numberOfDays': numberOfDays,
              'note': note,
              'travelDetails': travelDetails,
            }
          }
        ]
      };

      log('Travel Day Payload: $payload');

      final response = await DioClient().put(
        "${ApiUrls.addTravelDays}?eventId=$eventId",
        payload,
      );

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true) {
          Get.back();
          if (isEditMode) {
            isDataModified.value = true;
          }
          await CustomWidgets.successSnackBar(
            content: data['message'] ??
                (isEditMode
                    ? 'Travel day updated successfully'
                    : 'Travel day added successfully'),
          );

          // return true;
        } else {
          await CustomWidgets.errorSnackBar(
            content: data['message'] ?? 'Failed to add travel day',
          );
          // return false;
        }
      } else {
        await CustomWidgets.errorSnackBar(
          content: 'Failed to add travel day',
        );
        // return false;
      }
    } catch (e, stackTrace) {
      CustomWidgets.hideLoader();
      log('Error adding travel day: $e\n$stackTrace');
      CustomWidgets.errorSnackBar(
        content: "Error: ${e.toString()}",
      );
      // return false;
    }
  }

  /// Add travel days with Per Diem table data
  Future<void> addTravelDayPerDiem({
    required String eventId,
    required String positionId,
    required String travelDayType,
    required int numberOfDays,
    required String note,
    required List<Map<String, dynamic>> perDiemRows,
    bool isEditMode = false,
  }) async {
    try {
      CustomWidgets.showLoader();

      // Convert perDiemRows to travelDetails format
      List<Map<String, dynamic>> travelDetails = [];

      for (var row in perDiemRows) {
        DateTime date = row['date'] as DateTime;
        String rate = row['rate'] as String;
        String chargesAppliedTo = row['chargesAppliedTo'] as String;
        String customAmount = row['customAmount'] as String? ?? '';
        String customAmountType =
            row['customAmountType'] as String? ?? 'Per Day';

        travelDetails.add({
          'date': _formatDateForApi(date),
          'rate': _convertRate(rate),
          'customRateValue': rate == 'Custom Amount'
              ? (double.tryParse(customAmount) ?? 0)
              : 0,
          'chargesAppliesTo': _convertChargesAppliedTo(chargesAppliedTo),
          'customRateType': _convertCustomRateType(customAmountType),
        });
      }

      Map<String, dynamic> payload = {
        'positionIds': [
          {
            'id': positionId,
            'travelDay': {
              'travelDayType': _convertTravelDayType(travelDayType),
              'numberOfDays': numberOfDays.toString(),
              'note': note,
              'travelDetails': travelDetails,
            }
          }
        ]
      };

      log('Travel Day Per Diem Payload: $payload');

      final response = await DioClient().put(
        "${ApiUrls.addTravelDays}?eventId=$eventId",
        payload,
      );

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true) {
          Get.back();
          if (isEditMode) {
            isDataModified.value = true;
          }
          await CustomWidgets.successSnackBar(
            content: data['message'] ??
                (isEditMode
                    ? 'Travel day updated successfully'
                    : 'Travel day added successfully'),
          );

          // return false;
        } else {
          await CustomWidgets.errorSnackBar(
            content: data['message'] ?? 'Failed to add travel day',
          );
          // return false;
        }
      } else {
        await CustomWidgets.errorSnackBar(
          content: 'Failed to add travel day',
        );
        // return false;
      }
    } catch (e, stackTrace) {
      CustomWidgets.hideLoader();
      log('Error adding travel day: $e\n$stackTrace');
      CustomWidgets.errorSnackBar(
        content: "Error: ${e.toString()}",
      );
      // return false;
    }
  }

  Future<void> addTravelDayPerDiemMultiplePositions({
    required String eventId,
    required String travelDayType,
    required int numberOfDays,
    required List<Map<String, dynamic>> perDiemRows,
    required List<dynamic> positionIdList,
    Map<String, int> originalNumberOfDays = const {}, // Add this parameter
    bool isEditMode = false,
  }) async {
    try {
      CustomWidgets.showLoader();

      // Create a map of positionId -> existing note
      Map<String, String> existingNotes = {};
      for (var position in positionIdList) {
        if (position.sId != null && position.traveldayDetails?.note != null) {
          existingNotes[position.sId] = position.traveldayDetails.note ?? '';
        }
      }

      // Group perDiemRows by positionId
      Map<String, List<Map<String, dynamic>>> groupedByPosition = {};

      for (var row in perDiemRows) {
        String posId = row['positionId'] ?? '';
        if (posId.isEmpty) continue;

        if (!groupedByPosition.containsKey(posId)) {
          groupedByPosition[posId] = [];
        }
        groupedByPosition[posId]!.add(row);
      }

      // Build position payloads
      List<Map<String, dynamic>> positionPayloads = [];

      for (var entry in groupedByPosition.entries) {
        String positionId = entry.key;
        List<Map<String, dynamic>> rows = entry.value;

        List<Map<String, dynamic>> travelDetails = [];

        for (var row in rows) {
          DateTime date = row['date'] as DateTime;
          String rate = row['rate'] as String;
          String chargesAppliedTo = row['chargesAppliedTo'] as String;
          String customAmount = row['customAmount'] as String? ?? '';
          String customAmountType =
              row['customAmountType'] as String? ?? 'Per Day';

          travelDetails.add({
            'date': _formatDateForApi(date),
            'rate': _convertRate(rate),
            'customRateValue': rate == 'Custom Amount'
                ? (double.tryParse(customAmount) ?? 0)
                : 0,
            'chargesAppliesTo': _convertChargesAppliedTo(chargesAppliedTo),
            'customRateType': _convertCustomRateType(customAmountType),
          });
        }

        // Use original numberOfDays if available, otherwise use the provided value
        int positionNumberOfDays =
            originalNumberOfDays[positionId] ?? numberOfDays;

        positionPayloads.add({
          'id': positionId,
          'travelDay': {
            'travelDayType': _convertTravelDayType(travelDayType),
            'numberOfDays': positionNumberOfDays, // Use position-specific value
            'note': existingNotes[positionId] ?? '',
            'travelDetails': travelDetails,
          }
        });
      }

      Map<String, dynamic> payload = {
        'positionIds': positionPayloads,
      };

      log('Travel Day Per Diem Multiple Positions Payload: $payload');

      final response = await DioClient().put(
        "${ApiUrls.addTravelDays}?eventId=$eventId",
        payload,
      );

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true) {
          Get.back();
          if (isEditMode) {
            isDataModified.value = true;
          }
          await CustomWidgets.successSnackBar(
            content: data['message'] ??
                (isEditMode
                    ? 'Travel days updated successfully'
                    : 'Travel days added successfully'),
          );
        } else {
          await CustomWidgets.errorSnackBar(
            content: data['message'] ?? 'Failed to add travel days',
          );
        }
      } else {
        await CustomWidgets.errorSnackBar(
          content: 'Failed to add travel days',
        );
      }
    } catch (e, stackTrace) {
      CustomWidgets.hideLoader();
      log('Error adding travel days for multiple positions: $e\n$stackTrace');
      CustomWidgets.errorSnackBar(
        content: "Error: ${e.toString()}",
      );
    }
  }

  Future<void> addTravelDayForMultiplePositions({
    required String eventId,
    required List<String> positionIds,
    required String travelDayType,
    required int numberOfDays,
    String? rate,
    String? chargesAppliedTo,
    double? customRateValue,
    String customRateType = 'Per Day',
    DateTime? positionStartDate,
    required List<dynamic> positionIdList,
    Map<String, int> originalNumberOfDays = const {}, // Add this parameter
    bool isEditMode = false,
  }) async {
    try {
      CustomWidgets.showLoader();

      // Create maps for existing data
      Map<String, String> existingNotes = {};
      Map<String, DateTime> positionStartDates = {};

      for (var position in positionIdList) {
        if (position.sId != null) {
          existingNotes[position.sId] = position.traveldayDetails?.note ?? '';
          if (position.startDate != null) {
            positionStartDates[position.sId] =
                DateTime.tryParse(position.startDate) ?? positionStartDate!;
          }
        }
      }

      List<Map<String, dynamic>> positionPayloads = [];

      for (String positionId in positionIds) {
        List<Map<String, dynamic>> travelDetails = [];

        // Use position-specific start date if available
        DateTime startDate =
            positionStartDates[positionId] ?? positionStartDate!;

        // Use original numberOfDays if available, otherwise use the provided value
        int positionNumberOfDays =
            originalNumberOfDays[positionId] ?? numberOfDays;

        if (rate != null && chargesAppliedTo != null) {
          if (travelDayType == 'Proceeding Position' ||
              travelDayType == 'Both') {
            for (int i = positionNumberOfDays; i >= 1; i--) {
              DateTime date = startDate.subtract(Duration(days: i));
              travelDetails.add({
                'date': _formatDateForApi(date),
                'rate': _convertRate(rate),
                'customRateValue':
                    rate == 'Custom Amount' ? (customRateValue ?? 0) : 0,
                'chargesAppliesTo': _convertChargesAppliedTo(chargesAppliedTo),
                'customRateType': _convertCustomRateType(customRateType),
              });
            }
          }

          if (travelDayType == 'Following Position' ||
              travelDayType == 'Both') {
            for (int i = 1; i <= positionNumberOfDays; i++) {
              DateTime date = startDate.add(Duration(days: i));
              travelDetails.add({
                'date': _formatDateForApi(date),
                'rate': _convertRate(rate),
                'customRateValue':
                    rate == 'Custom Amount' ? (customRateValue ?? 0) : 0,
                'chargesAppliesTo': _convertChargesAppliedTo(chargesAppliedTo),
                'customRateType': _convertCustomRateType(customRateType),
              });
            }
          }
        }

        positionPayloads.add({
          'id': positionId,
          'travelDay': {
            'travelDayType': _convertTravelDayType(travelDayType),
            'numberOfDays': positionNumberOfDays, // Use position-specific value
            'note': existingNotes[positionId] ?? '',
            'travelDetails': travelDetails,
          }
        });
      }

      Map<String, dynamic> payload = {
        'positionIds': positionPayloads,
      };

      log('Travel Day Multiple Positions Payload: $payload');

      final response = await DioClient().put(
        "${ApiUrls.addTravelDays}?eventId=$eventId",
        payload,
      );

      CustomWidgets.hideLoader();

      if (response != null && response.statusCode == 200) {
        final data = response.data;

        if (data['success'] == true) {
          Get.back();
          if (isEditMode) {
            isDataModified.value = true;
          }
          await CustomWidgets.successSnackBar(
            content: data['message'] ??
                'Travel days added to ${positionIds.length} positions successfully',
          );
        } else {
          await CustomWidgets.errorSnackBar(
            content: data['message'] ?? 'Failed to add travel days',
          );
        }
      } else {
        await CustomWidgets.errorSnackBar(
          content: 'Failed to add travel days',
        );
      }
    } catch (e, stackTrace) {
      CustomWidgets.hideLoader();
      log('Error adding travel days for multiple positions: $e\n$stackTrace');
      CustomWidgets.errorSnackBar(
        content: "Error: ${e.toString()}",
      );
    }
  }
}
