import 'dart:io';
import 'dart:typed_data';
import 'dart:developer';

import 'package:csv/csv.dart';
import 'package:dio/dio.dart';
import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/short_event_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/network/model/venue_state_model.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class AdminReportsController extends GetxController {
  var get1099ContractorList = <Contractor>[].obs;
  var getW2ContractorList = <Contractor>[].obs;
  var get1099ContractorVenueStateList = <VenueStateModel>[].obs;
  var get1099ContractorEventDetailList = <ShortEventModel>[].obs;
  var w2ContractorVenueStateList = <VenueStateModel>[].obs;
  var w2ContractorEventDetailList = <ShortEventModel>[].obs;

  var assignedUserList = <UserModel>[].obs;

  var selected1099ContractorId = <String>[];
  var selected1099eventId = <String>[];
  var selected1099StateList = <String>[];
  var selectedW2ContractorId = <String>[];
  var selectedW2StateList = <String>[];
  var selectedW2eventId = <String>[];

  var selected1099Contractor = "Search Contractor".obs;
  var selected1099State = "Select State".obs;
  var selected1099Event = "Select Event".obs;
  var selectedW2Contractor = "Search Contractor".obs;
  var selectedW2State = "Select State".obs;
  var selectedW2Event = "Select Event".obs;

  // New fields for Payroll Report
  var payrollContractorType = <String>[].obs;
  var payrollPaymentStatus = "Exclude Paid".obs;
  var payrollDateType = "Scheduled Payment".obs;

  Future<void> hitGet1099ContractorApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().get(ApiUrls.get1099Contractors).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<Contractor>.fromJson(
          value.data,
          (json) => Contractor.fromJson(json),
        );
        if (response.success ?? false) {
          get1099ContractorList.value = response.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> hitGetW2ContractorApi() async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().get(ApiUrls.getW2Contractors).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<Contractor>.fromJson(
          value.data,
          (json) => Contractor.fromJson(json),
        );
        if (response.success ?? false) {
          getW2ContractorList.value = response.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> hitGetAllStateApi(List<String> id, bool isW2Contractor) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient()
        .post(ApiUrls.getAllStates, {"contractorIds": id}).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<VenueStateModel>.fromJson(
          value.data,
          (json) => VenueStateModel.fromJson(json),
        );
        if (response.success ?? false) {
          if (isW2Contractor) {
            w2ContractorVenueStateList.clear();
            w2ContractorVenueStateList.value = response.data ?? [];
          } else {
            get1099ContractorVenueStateList.clear();
            get1099ContractorVenueStateList.value = response.data ?? [];
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> hitGetEventsForReportsApi(
      List<String> id, List<String> states, bool isW2Contractor) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().post(ApiUrls.getEventsForReports,
        {"contractorIds": id, "states": states}).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<ShortEventModel>.fromJson(
          value.data,
          (json) => ShortEventModel.fromJson(json),
        );
        if (response.success ?? false) {
          if (isW2Contractor) {
            w2ContractorEventDetailList.clear();
            w2ContractorEventDetailList.value = response.data ?? [];
          } else {
            get1099ContractorEventDetailList.clear();
            get1099ContractorEventDetailList.value = response.data ?? [];
          }
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  // Get states with assignedBy filter for reports
  Future<void> hitGetAllStateApiWithAssignedBy(List<String> assignedBy) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient()
        .post(ApiUrls.getAllStates, {"assignedBy": assignedBy}).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<VenueStateModel>.fromJson(
          value.data,
          (json) => VenueStateModel.fromJson(json),
        );
        if (response.success ?? false) {
          w2ContractorVenueStateList.clear();
          w2ContractorVenueStateList.value = response.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  // Get events with assignedBy filter for reports
  Future<void> hitGetEventsForReportsApiWithAssignedBy(
      List<String> assignedBy, List<String> states) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().post(ApiUrls.getEventsForReports,
        {"assignedBy": assignedBy, "states": states}).then((value) {
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<ShortEventModel>.fromJson(
          value.data,
          (json) => ShortEventModel.fromJson(json),
        );
        if (response.success ?? false) {
          w2ContractorEventDetailList.clear();
          w2ContractorEventDetailList.value = response.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  Future<void> hitExportExcelSheetReportsApi({
    required List<String> contractorIds,
    required List<String> eventIds,
    required String contractorType,
    required String startDate,
    required String endDate,
    required bool isW2Contractor,
  }) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    try {
      final response = await DioClient().post(
        ApiUrls.exportExcelSheetWorkingHours,
        {
          "eventIds": eventIds,
          "contractorIds": contractorIds,
          "startDate": startDate,
          "endDate": endDate,
          "contractorType": contractorType,
        },
        option: ResponseType.bytes,
      );

      Get.back();

      if (response?.statusCode == 200) {
        Directory? dir;
        if (Platform.isAndroid) {
          dir = Directory('/storage/emulated/0/Download');
        } else if (Platform.isIOS) {
          dir = await getApplicationDocumentsDirectory();
        }

        if (dir != null) {
          String newPath = "${dir.path}/ShowPhaze";
          final myDir = Directory(newPath);
          if (!await myDir.exists()) {
            await myDir.create(
                recursive: true); // Create folder if it doesn't exist
          }

          // Determine base file name
          String baseFileName = isW2Contractor
              ? 'W2_Contractors_Report'
              : '1099_Contractors_Report';
          String extension = '.xlsx';
          String filePath = '${myDir.path}/$baseFileName$extension';

          int fileIndex = 1;
          while (File(filePath).existsSync()) {
            filePath = '${myDir.path}/$baseFileName($fileIndex)$extension';
            fileIndex++;
          }

          final file = File(filePath);

          await file.writeAsBytes(response?.data as Uint8List);
          CustomWidgets.successSnackBar(
              content: "File downloaded successfully");
        } else {
          CustomWidgets.errorSnackBar(content: "Error downloading file");
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Error downloading file");
      }
    } catch (e) {
      Get.back();
      CustomWidgets.errorSnackBar(content: "An error occurred: $e");
    }
  }

  Future<List<UserModel>> hitGetAssignedUserApi({
    int limit = 30,
    int page = 1,
    String userRoles = 'admin,superadmin,coordinator,FreelanceEC',
    String? search,
    bool showLoader = true,
  }) async {
    // WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
    // if (showLoader) {
    //   CustomWidgets.showLoader();
    // }
    // });

    // Build query parameters
    Map<String, dynamic> queryParams = {
      'limit': limit,
      'page': page,
      'userRoles': userRoles,
    };

    // Only add search parameter if value is provided
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }

    // Build query string
    String queryString = queryParams.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value.toString())}')
        .join('&');

    String url = '${ApiUrls.getAllUsersByFilter}?$queryString';

    try {
      final value = await DioClient().get(url);
      // if (showLoader) {
      //   CustomWidgets.hideLoader();
      // }
      if (value != null) {
        var response = ListResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );
        if (response.success ?? false) {
          assignedUserList.value = response.data ?? [];
          return response.data ?? [];
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
          return [];
        }
      }
      return [];
    } catch (e) {
      // if (showLoader) {
      //   CustomWidgets.hideLoader();
      // }
      return [];
    }
  }

  Future<void> hitExportAssignedByUsersReportApi({
    required String assignedBy,
    required String state,
    required String eventId,
    required dynamic gustoApproved,
    required bool totalShiftsOnly,
    required String startDate,
    required String endDate,
  }) async {
    // WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
    CustomWidgets.showLoader();
    // });

    try {
      // Build query parameters
      Map<String, dynamic> queryParams = {
        'gustoApproved': gustoApproved,
        'totalShiftsOnly': totalShiftsOnly.toString(),
      };

      // Add optional parameters only if not "All"
      if (assignedBy != "All") {
        queryParams['assignedBy'] = assignedBy;
      }
      if (state != "All") {
        queryParams['state'] = state;
      }
      if (eventId != "All") {
        queryParams['eventIds'] = eventId;
      }
      if (startDate.isNotEmpty) {
        queryParams['startDate'] = startDate;
      }
      if (endDate.isNotEmpty) {
        queryParams['endDate'] = endDate;
      }

      // Build query string
      String queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value.toString())}')
          .join('&');

      String url = '${ApiUrls.exportAssignedByUsersReport}?$queryString';
      // String url =
      //     'https://devapi-app.showphaze.com/api/v5/reports/assignedBy?$queryString';

      final response = await DioClient().get(url);

      if (response?.statusCode == 200) {
        // Parse CSV data - handle both JSON and direct CSV responses
        String csvData = "";

        // Check if response is JSON or direct CSV
        var responseData = response?.data;
        log("Response type: ${responseData.runtimeType}");

        if (responseData is Map) {
          // If it's a JSON response, extract CSV data
          csvData = responseData['data']?.toString() ?? responseData.toString();
        } else {
          // Direct CSV string
          csvData = responseData.toString();
        }

        // Log the raw CSV data for debugging
        log("Raw CSV Data length: ${csvData.length}");
        log("First 500 chars: ${csvData.length > 500 ? csvData.substring(0, 500) : csvData}");

        // Parse CSV with proper configuration
        List<List<dynamic>> rows = const CsvToListConverter(
          fieldDelimiter: ',',
          textDelimiter: '"',
          eol: '\n',
        ).convert(csvData);

        log("Parsed rows count: ${rows.length}");
        if (rows.isNotEmpty) {
          log("First row length: ${rows[0].length}");
          log("First row: ${rows[0]}");
        }

        if (rows.isEmpty) {
          CustomWidgets.errorSnackBar(content: "No report data available");
          return;
        }

        // Create Excel file
        var excel = Excel.createExcel();
        Sheet sheetObject = excel['Assigned By Users Report'];

        // Remove default sheet if it exists
        if (excel.sheets.containsKey('Sheet1')) {
          excel.delete('Sheet1');
        }

        // Add rows to Excel
        for (var row in rows) {
          sheetObject
              .appendRow(row.map((e) => TextCellValue(e.toString())).toList());
        }

        // Auto-fit column widths
        if (sheetObject.rows.isNotEmpty) {
          Map<int, int> columnWidths = {};

          for (var row in sheetObject.rows) {
            for (int colIndex = 0; colIndex < row.length; colIndex++) {
              var cell = row[colIndex];
              if (cell != null && cell.value != null) {
                String cellText = cell.value.toString();
                int contentLength = cellText.length;

                if (!columnWidths.containsKey(colIndex) ||
                    columnWidths[colIndex]! < contentLength) {
                  columnWidths[colIndex] = contentLength;
                }
              }
            }
          }

          // Set column widths with padding
          columnWidths.forEach((colIndex, maxLength) {
            int width = (maxLength + 2).clamp(10, 35);
            sheetObject.setColumnWidth(colIndex, width.toDouble());
          });

          // Style header row
          if (sheetObject.rows.isNotEmpty) {
            var headerRow = sheetObject.rows[0];
            for (int colIndex = 0; colIndex < headerRow.length; colIndex++) {
              var cell = headerRow[colIndex];
              if (cell != null) {
                cell.cellStyle = CellStyle(
                  bold: true,
                  horizontalAlign: HorizontalAlign.Center,
                );
              }
            }
          }
        }

        // Save file
        Directory? dir;
        if (Platform.isAndroid) {
          dir = Directory('/storage/emulated/0/Download');
        } else if (Platform.isIOS) {
          dir = await getApplicationDocumentsDirectory();
        }

        if (dir != null) {
          String newPath = "${dir.path}/ShowPhaze";
          final myDir = Directory(newPath);
          if (!await myDir.exists()) {
            await myDir.create(recursive: true);
          }

          String fileName =
              "assigned-by-report-consolidated-${DateTime.now().year}-${DateTime.now().month}-${DateTime.now().day}.xlsx";
          String filePath = '${myDir.path}/$fileName';

          // Check for duplicate filenames
          int fileIndex = 1;
          String baseName = fileName.split('.').first;
          String extension = fileName.split('.').last;

          while (File(filePath).existsSync()) {
            filePath = '${myDir.path}/$baseName($fileIndex).$extension';
            fileIndex++;
          }

          final file = File(filePath);
          await file.writeAsBytes(excel.encode()!);

          CustomWidgets.successSnackBar(
              content: "Report downloaded successfully");
          _shareFile(filePath);
        } else {
          CustomWidgets.errorSnackBar(content: "Error downloading file");
        }
      } else {
        CustomWidgets.errorSnackBar(
            content: response?.data["message"] ?? "Error downloading report");
      }
    } catch (e) {
      // Get.back();
      log("Error exporting report: $e");
      CustomWidgets.errorSnackBar(content: "An error occurred: $e");
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  Future<void> hitExportConsolidatedPayrollReportApi({
    required String startDate,
    required String endDate,
    required List<String> contractorTypes,
    required String paymentStatus,
    required String dateType,
  }) async {
    CustomWidgets.showLoader();

    try {
      // Map UI values to API values for contractorType
      List<String> contractorTypeValues = [];

      // Check if "All Type" is selected or no types are selected
      if (contractorTypes.isEmpty || contractorTypes.contains("All Type")) {
        // If "All Type" is selected, include all contractor types
        contractorTypeValues = [
          "w2",
          "1099",
          "V.C.",
          "outsourced",
          "third_party"
        ];
      } else {
        // Map each selected type to API value (keeping original casing)
        for (String type in contractorTypes) {
          if (type == "1099") {
            contractorTypeValues.add("1099");
          } else if (type == "W2") {
            contractorTypeValues.add("w2");
          } else if (type == "V.C") {
            contractorTypeValues.add("V.C.");
          } else if (type == "Outsourced") {
            contractorTypeValues.add("outsourced");
          } else if (type == "Third Party") {
            contractorTypeValues.add("third_party");
          }
        }
      }

      // Map payment status to API value
      String paymentStatusValue = "";
      if (paymentStatus == "Exclude Paid") {
        paymentStatusValue = "exclude_paid";
      } else if (paymentStatus == "Include Paid") {
        paymentStatusValue = "include_paid";
      } else {
        paymentStatusValue = "all";
      }

      // Map date type to API value
      String dateTypeValue = "";
      if (dateType == "Scheduled Payment") {
        dateTypeValue = "scheduled_payment";
      } else if (dateType == "PO Accepted Date") {
        dateTypeValue = "po_accepted_date";
      } else {
        dateTypeValue = "work_date";
      }

      // Build payload exactly as user specified
      Map<String, dynamic> payload = {
        "startDate": startDate,
        "endDate": endDate,
        "contractorType": contractorTypeValues,
        "paymentStatus": paymentStatusValue,
        "dateType": dateTypeValue
      };

      log("Payroll Report Payload: $payload");

      final response = await DioClient().post(
        ApiUrls.exportMultiEventPayroll,
        payload,
        option: ResponseType.bytes,
      );

      if (response?.statusCode == 200) {
        // Convert byte array to CSV string
        String csvData = String.fromCharCodes(response?.data as List<int>);
        log("CSV Data: ${csvData.substring(0, csvData.length > 200 ? 200 : csvData.length)}");

        // Parse CSV data
        List<List<dynamic>> rows = const CsvToListConverter(
          fieldDelimiter: ',',
          textDelimiter: '"',
          eol: '\n',
        ).convert(csvData);

        log("Parsed rows count: ${rows.length}");

        if (rows.isEmpty) {
          CustomWidgets.errorSnackBar(content: "No report data available");
          return;
        }

        // Create Excel file
        var excel = Excel.createExcel();
        Sheet sheetObject = excel['Payroll Report'];

        // Remove default sheet if it exists
        if (excel.sheets.containsKey('Sheet1')) {
          excel.delete('Sheet1');
        }

        // Add rows to Excel
        for (var row in rows) {
          sheetObject
              .appendRow(row.map((e) => TextCellValue(e.toString())).toList());
        }

        // Auto-fit column widths
        if (sheetObject.rows.isNotEmpty) {
          Map<int, int> columnWidths = {};

          for (var row in sheetObject.rows) {
            for (int colIndex = 0; colIndex < row.length; colIndex++) {
              var cell = row[colIndex];
              if (cell != null && cell.value != null) {
                String cellText = cell.value.toString();
                int contentLength = cellText.length;

                if (!columnWidths.containsKey(colIndex) ||
                    columnWidths[colIndex]! < contentLength) {
                  columnWidths[colIndex] = contentLength;
                }
              }
            }
          }

          // Set column widths with padding
          columnWidths.forEach((colIndex, maxLength) {
            int width = (maxLength + 2).clamp(10, 35);
            sheetObject.setColumnWidth(colIndex, width.toDouble());
          });

          // Style header row
          if (sheetObject.rows.isNotEmpty) {
            var headerRow = sheetObject.rows[0];
            for (int colIndex = 0; colIndex < headerRow.length; colIndex++) {
              var cell = headerRow[colIndex];
              if (cell != null) {
                cell.cellStyle = CellStyle(
                  bold: true,
                  horizontalAlign: HorizontalAlign.Center,
                );
              }
            }
          }
        }

        // Save file
        Directory? dir;
        if (Platform.isAndroid) {
          dir = Directory('/storage/emulated/0/Download');
        } else if (Platform.isIOS) {
          dir = await getApplicationDocumentsDirectory();
        }

        if (dir != null) {
          String newPath = "${dir.path}/ShowPhaze";
          final myDir = Directory(newPath);
          if (!await myDir.exists()) {
            await myDir.create(recursive: true);
          }

          String fileName =
              "Payroll_Report_${DateTime.now().millisecondsSinceEpoch}.xlsx";
          String filePath = '${myDir.path}/$fileName';

          final file = File(filePath);
          await file.writeAsBytes(excel.encode()!);

          CustomWidgets.successSnackBar(
              content: "Report downloaded successfully");
          _shareFile(filePath);
        } else {
          CustomWidgets.errorSnackBar(content: "Error downloading file");
        }
      } else {
        CustomWidgets.errorSnackBar(content: "Error downloading report");
      }
    } catch (e) {
      log("Error exporting payroll report: $e");
      CustomWidgets.errorSnackBar(content: "An error occurred: $e");
    } finally {
      CustomWidgets.hideLoader();
    }
  }

  void _shareFile(String filePath) {
    Share.shareXFiles([XFile(filePath)],
        text: "Here is the Assigned By Users Report.");
  }
}
