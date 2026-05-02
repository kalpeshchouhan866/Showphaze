import 'dart:io';
import 'dart:math';

import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class EventDownloadUploadController extends GetxController {
  var getAllCoordinatorsList = <UserData>[].obs;
  var getAllClientList = <UserData>[].obs;
  var getAllContractorsList = <Contractor>[].obs;
  var getAllPositionsList = <Positions>[].obs;

  void hitSubmitEventBySheetApi() async {
    CustomWidgets.showLoader();
    try {
      // Step 1: Pick Excel File
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
      );

      if (result == null) {
        CustomWidgets.errorSnackBar(content: 'File not selected');
        return;
      }

      File file = File(result.files.single.path!);
      List<int> bytes = await file.readAsBytes();
      Excel excel = Excel.decodeBytes(bytes);

      List<Map<String, dynamic>> eventDataList = [];

      // Helper functions to safely get cell values
      String getCellValue(List<Data?> row, int index) {
        return index < row.length ? row[index]?.value?.toString() ?? '' : '';
      }

      double getDoubleValue(List<Data?> row, int index) {
        return index < row.length
            ? double.tryParse(row[index]?.value?.toString() ?? '0') ?? 0
            : 0;
      }

      int getIntValue(List<Data?> row, int index, [int defaultValue = 1]) {
        return index < row.length
            ? int.tryParse(row[index]?.value?.toString() ?? '$defaultValue') ??
                defaultValue
            : defaultValue;
      }

      bool getBoolValue(List<Data?> row, int index) {
        return index < row.length
            ? (row[index]?.value?.toString().toLowerCase() == 'true')
            : false;
      }

      // Step 2: Construct address from the first row's column J for API calls
      String fullAddress = "San Francisco, California"; // Default fallback
      if (excel.tables.isNotEmpty &&
          excel.tables.values.first.rows.length > 1) {
        var firstRow = excel.tables.values.first.rows[1]; // First data row
        String address = getCellValue(firstRow, 9); // Column J
        if (address.isNotEmpty) {
          fullAddress = address;
        }
      }

      // Step 3: Fetch Timezone and Address from APIs (once)
      final eventAddressResponse = await DioClient()
          .post(ApiUrls.getAddressForEvent, {"address": fullAddress});
      final eventTimeZoneResponse = await DioClient()
          .post(ApiUrls.getEventTimezone, {"address": fullAddress});

      // Extract Timezone
      String eventTimeZone = 'America/New_York'; // Default
      if (eventTimeZoneResponse?.data['success'] == true) {
        eventTimeZone = eventTimeZoneResponse?.data['data']['eventTimeZone'] ??
            eventTimeZone;
      }

      // Extract Address Components
      Map<String, dynamic> addressData = {
        'addressLine1': '',
        'city': '',
        'state': '',
        'zipCode': '',
        'latitude': 0.0,
        'longitude': 0.0,
      };

      if (eventAddressResponse?.data['success'] == true &&
          eventAddressResponse?.data['data'].isNotEmpty) {
        var address =
            eventAddressResponse?.data['data'][0]; // Take the first address
        addressData['addressLine1'] =
            "${address['address_components'][0]['long_name']} ${address['address_components'][1]['long_name']}";
        addressData['city'] = address['address_components'].firstWhere(
            (comp) => comp['types'].contains('locality'),
            orElse: () => {'long_name': ''})['long_name'];
        addressData['state'] = address['address_components'].firstWhere(
            (comp) => comp['types'].contains('administrative_area_level_1'),
            orElse: () => {'long_name': ''})['long_name'];
        addressData['zipCode'] = address['address_components'].firstWhere(
            (comp) => comp['types'].contains('postal_code'),
            orElse: () => {'long_name': ''})['long_name'];
        addressData['latitude'] = address['geometry']['location']['lat'];
        addressData['longitude'] = address['geometry']['location']['lng'];
      }

      for (var table in excel.tables.keys) {
        var sheet = excel.tables[table]!;

        for (int i = 1; i < sheet.rows.length; i++) {
          var row = sheet.rows[i];

          // Optional: Log if row is incomplete
          // if (row.length < 36) {
          //   log("⚠️ Skipping Row ${i + 1}: only ${row.length} columns found");
          // }

          // Use Excel address from column J, split into components if needed
          String excelAddress = getCellValue(row, 9); // Column J
          String addressLine1 = '';
          String city = '';
          String state = '';
          String zipCode = '';

          if (excelAddress.isNotEmpty) {
            // Split address to extract components
            // Expected format: "55, Music Concourse Drive, Golden Gate Park, , San Francisco, California, 94118"
            List<String> addressParts =
                excelAddress.split(',').map((part) => part.trim()).toList();
            if (addressParts.length >= 6) {
              addressLine1 =
                  "${addressParts[0]} ${addressParts[1]}"; // e.g., "55 Music Concourse Drive"
              city = addressParts[4]; // e.g., "San Francisco"
              state = addressParts[5]; // e.g., "California"
              zipCode = addressParts[6]; // e.g., "94118"
            }
          }

          final eventMap = {
            "eventName": getCellValue(row, 0),
            "eventStart": getCellValue(row, 1),
            "eventEnd": getCellValue(row, 2),
            "eventVenue": getCellValue(row, 3),
            "eventVenueAddressLine1": addressLine1.isEmpty
                ? addressData['addressLine1']
                : addressLine1,
            "eventVenueAddressLine2": getCellValue(row, 5),
            "eventVenueCity": city.isEmpty ? addressData['city'] : city,
            "eventVenueState": state.isEmpty ? addressData['state'] : state,
            "eventVenueZipCode":
                zipCode.isEmpty ? addressData['zipCode'] : zipCode,
            "eventTimezone": getCellValue(row, 9).isEmpty
                ? eventTimeZone
                : eventTimeZone, // Use API timezone as column J is address
            "eventLocation": {
              "latitude": getDoubleValue(row, 10) == 0
                  ? addressData['latitude']
                  : getDoubleValue(row, 10),
              "longitude": getDoubleValue(row, 11) == 0
                  ? addressData['longitude']
                  : getDoubleValue(row, 11),
            },
            "userId": getCellValue(row, 12),
            "clientName": getCellValue(row, 13),
            "sessions": [
              {
                "sessionName": getCellValue(row, 14),
                "sessionStart": getCellValue(row, 15),
                "sessionEnd": getCellValue(row, 16),
                "sessionContactPoint": getCellValue(row, 17),
                "mobile": getCellValue(row, 18).replaceAll("-", "").trim(),
                "sessionVenue": getCellValue(row, 19),
                "sessionVenueAddressLine1": getCellValue(row, 20),
                "sessionVenueAddressLine2": getCellValue(row, 21),
                "sessionVenueCity": getCellValue(row, 22),
                "sessionVenueState": getCellValue(row, 23),
                "sessionVenueZipCode": getCellValue(row, 24),
                "meetingLocation": {
                  "latitude": getDoubleValue(row, 25),
                  "longitude": getDoubleValue(row, 26),
                },
                "sessionTimezone": getCellValue(row, 27).isEmpty
                    ? eventTimeZone
                    : getCellValue(row, 27),
                "positions": [
                  {
                    "quantity": getIntValue(row, 28),
                    "overNightShift": getBoolValue(row, 29),
                    "rowNo": i + 1,
                    "startDate": getCellValue(row, 30),
                    "positionName": getCellValue(row, 31),
                    "timeIn": getCellValue(row, 32),
                    "timeOut": getCellValue(row, 33),
                    "attire": getCellValue(row, 34),
                    "timezone": getCellValue(row, 35).isEmpty
                        ? eventTimeZone
                        : getCellValue(row, 35),
                    "numberOfHours": null,
                    "actualStart": null,
                    "firstBreak": null,
                    "afterFirstBreakIn": null,
                    "secondBreak": null,
                    "afterSecondBreakIn": null,
                    "actualEnd": null,
                  }
                ]
              }
            ]
          };

          eventDataList.add(eventMap);
        }
      }

      //4: API Upload
      try {
        final response = await DioClient().post(
          ApiUrls.submitEventBySheet,
          {"EventData": eventDataList},
        );
        CustomWidgets.successSnackBar(content: "Uploaded Successfully!");
      } catch (e) {
        // CustomWidgets.errorSnackBar(content: "Upload failed: ${e.toString()}");
      } finally {
        Get.back(); // Hide loader
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(content: "Error: ${e.toString()}");
      Get.back();
    }
  }

  hitGetAllCoordinatorsApi({String? search}) async {
    CustomWidgets.showLoader();

    try {
      final coordinators = await DioClient().get(ApiUrls.getAllCoordinators);
      final clients = await DioClient().get(ApiUrls.getAllClients);
      final contractors = await DioClient().get(ApiUrls.getAllContractors);
      final fetchPositions = await DioClient().get(ApiUrls.fetchPositionsV3);
      if (coordinators != null) {
        var response = ListResponse<UserData>.fromJson(
          coordinators.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          getAllCoordinatorsList.value = response.data ?? [];
        }
      }
      if (clients != null) {
        var response = ListResponse<UserData>.fromJson(
          clients.data,
          (json) => UserData.fromJson(json),
        );
        if (response.success ?? false) {
          getAllClientList.value = response.data ?? [];
        }
      }
      if (contractors != null) {
        var response = ListResponse<Contractor>.fromJson(
          contractors.data,
          (json) => Contractor.fromJson(json),
        );
        if (response.success ?? false) {
          getAllContractorsList.value = response.data ?? [];
        }
      }
      if (fetchPositions != null) {
        var response = ListResponse<Positions>.fromJson(
          fetchPositions.data,
          (json) => Positions.fromJson(json),
        );
        if (response.success ?? false) {
          getAllPositionsList.value = response.data ?? [];
        }
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(content: e.toString());
    }
  }

  Future<void> generateExcelFile() async {
    try {
      // Wait for all data to be loaded
      await hitGetAllCoordinatorsApi();

      // Create an Excel workbook
      final excel = Excel.createExcel();
      final sheet = excel['Sheet1'];

      // Set column widths
      sheet.setColumnWidth(0, 15); // Date
      sheet.setColumnWidth(1, 15); // Position
      sheet.setColumnWidth(2, 20); // Name
      sheet.setColumnWidth(3, 15); // Phone
      sheet.setColumnWidth(4, 25); // Email
      sheet.setColumnWidth(5, 10); // SOW
      sheet.setColumnWidth(6, 20); // Notes
      sheet.setColumnWidth(7, 10); // CC
      sheet.setColumnWidth(8, 10); // Client Rate
      sheet.setColumnWidth(9, 10); // Rate
      sheet.setColumnWidth(10, 10); // Call Start
      sheet.setColumnWidth(11, 10); // Call End
      sheet.setColumnWidth(12, 15); // Notes
      sheet.setColumnWidth(13, 12); // Actual Start
      sheet.setColumnWidth(14, 10); // 1st Break
      sheet.setColumnWidth(15, 8); // In
      sheet.setColumnWidth(16, 10); // 2nd Break
      sheet.setColumnWidth(17, 8); // In
      sheet.setColumnWidth(18, 12); // Actual End
      sheet.setColumnWidth(19, 8); // OT
      sheet.setColumnWidth(20, 8); // DT
      sheet.setColumnWidth(21, 12); // Meal Penalty
      sheet.setColumnWidth(22, 15); // Notes

      // Header section
      sheet.merge(CellIndex.indexByString("A1"), CellIndex.indexByString("B1"));
      sheet.cell(CellIndex.indexByString("A1")).value = "Show*:" as CellValue?;
      sheet.cell(CellIndex.indexByString("C1")).value =
          "Test Event 132" as CellValue?;

      sheet.merge(CellIndex.indexByString("D1"), CellIndex.indexByString("E1"));
      sheet.cell(CellIndex.indexByString("D1")).value = "Venue*:" as CellValue?;
      sheet.cell(CellIndex.indexByString("F1")).value = "test" as CellValue?;

      sheet.merge(CellIndex.indexByString("G1"), CellIndex.indexByString("H1"));
      sheet.cell(CellIndex.indexByString("G1")).value =
          "Address*:" as CellValue?;
      sheet.merge(CellIndex.indexByString("I1"), CellIndex.indexByString("V1"));
      sheet.cell(CellIndex.indexByString("I1")).value =
          "55, Music Concourse Drive, Golden Gate Park, , San Francisco, California, 94118"
              as CellValue?;

      // Second row
      sheet.merge(CellIndex.indexByString("A2"), CellIndex.indexByString("B2"));
      sheet.cell(CellIndex.indexByString("A2")).value = "Client:" as CellValue?;
      sheet.cell(CellIndex.indexByString("C2")).value =
          "Test LastName (680b7db0cdc793dd7ba1298c)" as CellValue?;

      sheet.merge(CellIndex.indexByString("D2"), CellIndex.indexByString("E2"));
      sheet.cell(CellIndex.indexByString("D2")).value =
          "Checkin:" as CellValue?;
      sheet.cell(CellIndex.indexByString("F2")).value = "test" as CellValue?;

      sheet.merge(CellIndex.indexByString("G2"), CellIndex.indexByString("H2"));
      sheet.cell(CellIndex.indexByString("G2")).value =
          "Crew Coordinator:" as CellValue?;

      // Third row
      sheet.merge(CellIndex.indexByString("A3"), CellIndex.indexByString("B3"));
      sheet.cell(CellIndex.indexByString("A3")).value =
          "Job Number:" as CellValue?;

      sheet.merge(CellIndex.indexByString("D3"), CellIndex.indexByString("E3"));
      sheet.cell(CellIndex.indexByString("D3")).value =
          "Onsite Contact*:" as CellValue?;
      sheet.cell(CellIndex.indexByString("F3")).value =
          "Test LastName" as CellValue?;

      sheet.merge(CellIndex.indexByString("G3"), CellIndex.indexByString("H3"));
      sheet.cell(CellIndex.indexByString("G3")).value = "Attire:" as CellValue?;

      // Fourth row
      sheet.merge(CellIndex.indexByString("A4"), CellIndex.indexByString("B4"));
      sheet.cell(CellIndex.indexByString("A4")).value =
          "Estimate:" as CellValue?;

      sheet.merge(CellIndex.indexByString("C4"), CellIndex.indexByString("D4"));
      sheet.cell(CellIndex.indexByString("C4")).value =
          "Invoice:" as CellValue?;

      // Empty row

      // Column headers
      final headers = [
        "Date*",
        "Position*",
        "Name",
        "Phone",
        "Email",
        "SOW",
        "Notes",
        "CC",
        "Client Rate",
        "Rate",
        "Call Start*",
        "Call End*",
        "Notes",
        "Actual Start",
        "1st Break",
        "In",
        "2nd Break",
        "In",
        "Actual End",
        "OT",
        "DT",
        "Meal Penalty",
        "Notes"
      ];

      for (int i = 0; i < headers.length; i++) {
        sheet
            .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 6))
            .value = headers[i] as CellValue?;
      }

      // Sample data rows (you would replace this with your actual data)
      final sampleData = [
        [
          "04/25/2025",
          "Dentist",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "8:00 AM",
          "4:00 PM",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          ""
        ],
        [
          "04/25/2025",
          "Dentist",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "8:00 AM",
          "4:00 PM",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          ""
        ],
        [
          "04/25/2025",
          "dh light",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "8:00 AM",
          "4:00 PM",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          ""
        ],
        [
          "04/25/2025",
          "dh light",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "8:00 AM",
          "4:00 PM",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          ""
        ],
        [
          "04/26/2025",
          "Dentist",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "8:00 AM",
          "4:00 PM",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          ""
        ],
        [
          "04/26/2025",
          "Dentist",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "8:00 AM",
          "4:00 PM",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          ""
        ],
        [
          "04/26/2025",
          "dh light",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "8:00 AM",
          "4:00 PM",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          ""
        ],
        [
          "04/26/2025",
          "dh light",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "8:00 AM",
          "4:00 PM",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          "",
          ""
        ],
      ];

      for (int i = 0; i < sampleData.length; i++) {
        for (int j = 0; j < sampleData[i].length; j++) {
          sheet
              .cell(CellIndex.indexByColumnRow(columnIndex: j, rowIndex: 7 + i))
              .value = sampleData[i][j] as CellValue?;
        }
      }

      // Save the file
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/event_schedule.xlsx';
      final file = File(filePath);
      await file.writeAsBytes(excel.encode()!);

      CustomWidgets.successSnackBar(
          content: "Excel file generated at $filePath");
    } catch (e) {
      CustomWidgets.errorSnackBar(
          content: "Error generating Excel file: ${e.toString()}");
    }
  }
}
