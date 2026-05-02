import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:excel/excel.dart' hide Border;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/services/api_service.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_download_sheet_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class DownloadContractorListDialog extends StatefulWidget {
  Client client;
  List<SessionData> sessionData;
  EventData eventData;
  AdminApprovedEventAndPositionsController approvedEventAndPositionsController;
  DownloadContractorListDialog(
      {super.key,
      required this.client,
      required this.sessionData,
      required this.approvedEventAndPositionsController,
      required this.eventData});
  @override
  _DownloadContractorListDialogState createState() =>
      _DownloadContractorListDialogState();
}

class _DownloadContractorListDialogState
    extends State<DownloadContractorListDialog> {
  bool isAllSessionsSelected = true; // Default: All Sessions Selected
  String sortingOrder = "Date"; // Default Sorting Order
  SessionData selectedSession = SessionData(); // Selected individual session
  final List<String> sessionList = ["session@2", "Ev coo"]; // Session data
  Set<SessionData> selectedSessions = {};
  bool isClientRateSelected = false;

  void toggleAllSessions(bool value) {
    setState(() {
      isAllSessionsSelected = value;
      selectedSessions.clear();
      isClientRateSelected = false;
    });
  }

  void selectSession(SessionData session) {
    setState(() {
      selectedSession = session;
    });
  }

  Future<void> downloadAndSaveExcel(
    String url,
    String fileName,
    Function(double) onProgress,
    Map<String, dynamic> data,
  ) async {
    try {
      // Get the external storage directory
      var dir = await getApplicationDocumentsDirectory();

      // Create the "ShowPhaze" folder if it doesn't exist
      String newPath = "${dir.path}/ShowPhaze";
      final myDir = Directory(newPath);
      if (!await myDir.exists()) {
        await myDir.create(recursive: true);
      }

      // Ensure the file has a .bin extension while saving
      String binFilePath = '$newPath/$fileName.bin';

      // Send POST request and download data as binary
      final response =
          await DioClient().post(url, data, option: ResponseType.stream);

      // Open file for writing binary data
      File file = File(binFilePath);
      var raf = file.openSync(mode: FileMode.write);

      try {
        num received = 0;
        List<int> chunkSizes = [];

        // Listen to stream and write binary data to file
        await for (var chunk in response?.data!.stream) {
          raf.writeFromSync(chunk);
          received += chunk.length;
          chunkSizes.add(chunk.length);

          // Estimate progress based on received data
          int chunkCount = chunkSizes.length;
          double progress =
              chunkCount / 100; // Adjust this for smoother progress
          onProgress(progress.clamp(0.0, 1.0) * 100);
        }
      } finally {
        raf.closeSync();
      }

      // Convert binary file to Excel
      convertBinaryToExcel(binFilePath);
    } catch (e) {
      log('Error downloading or saving file: $e');
    }
  }

  void convertBinaryToExcel(String binFilePath) {
    try {
      // Read binary file content
      List<int> bytes = File(binFilePath).readAsBytesSync();

      // Load the Excel file from bytes
      var excel = Excel.decodeBytes(bytes);

      // Auto-fit column widths for all sheets
      for (var table in excel.tables.keys) {
        var sheet = excel.tables[table];
        if (sheet != null) {
          // Calculate max width for each column
          Map<int, int> columnWidths = {};

          for (var row in sheet.rows) {
            for (int colIndex = 0; colIndex < row.length; colIndex++) {
              var cell = row[colIndex];
              if (cell != null && cell.value != null) {
                // Get cell content length
                String cellText = cell.value.toString();
                int contentLength = cellText.length;

                // Update max width for this column
                if (!columnWidths.containsKey(colIndex) ||
                    columnWidths[colIndex]! < contentLength) {
                  columnWidths[colIndex] = contentLength;
                }
              }
            }
          }

          // Set column widths (add some padding for better readability)
          columnWidths.forEach((colIndex, maxLength) {
            // Set width with a minimum of 8 and maximum of 30 for better mobile display
            // Add minimal padding (1 char) to avoid excessive width
            int width = (maxLength + 1).clamp(8, 30);
            sheet.setColumnWidth(colIndex, width.toDouble());
          });

          // Center align the event name row (row 2, index 1)
          if (sheet.rows.length > 1) {
            var row2 = sheet.rows[1];
            for (int colIndex = 0; colIndex < row2.length; colIndex++) {
              var cell = row2[colIndex];
              if (cell != null) {
                cell.cellStyle = CellStyle(
                  horizontalAlign: HorizontalAlign.Center,
                );
              }
            }
          }
        }
      }

      // Define new Excel file path
      String excelFilePath = binFilePath.replaceFirst('.bin', '.xlsx');

      // Save the Excel file with optimized column widths
      File(excelFilePath).writeAsBytesSync(excel.encode()!);

      // Open the file
      OpenFilex.open(excelFilePath);
      log('Excel file saved at: $excelFilePath');
    } catch (e) {
      log('Error converting to Excel: $e');
    }
  }

  void convertBinaryToPdf(String binFilePath) {
    try {
      // Read binary file content
      List<int> bytes = File(binFilePath).readAsBytesSync();

      // Define new PDF file path
      String pdfFilePath = binFilePath.replaceFirst('.bin', '.pdf');

      // Save the PDF file directly (binary data is already in PDF format)
      File(pdfFilePath).writeAsBytesSync(bytes);

      // Open the file
      OpenFilex.open(pdfFilePath);
      log('PDF file saved at: $pdfFilePath');
    } catch (e) {
      log('Error converting to PDF: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      backgroundColor: blackColor,
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          border: Border.all(color: pinkColor, width: 1.5),
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              const Text(
                "Download Contractor List",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              const SizedBox(height: 12),

              // All Sessions Option
              Container(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(
                    color: pinkColor.withOpacity(0.27),
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(width: 1, color: pinkColor)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomRadioButton(
                      value: true,
                      groupValue: isAllSessionsSelected,
                      title: "${widget.eventData.eventName} (All sessions)",
                      activeColor: pinkColor,
                      inactiveColor: pinkColor,
                      onTap: () {
                        toggleAllSessions(true);
                      },
                    ),

                    // Sorting Order (Visible only when "All Sessions" is selected)
                    if (isAllSessionsSelected)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CustomText(
                            text: "Sorting Order",
                            textSize: 12,
                            textColor: whiteColor,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              buildSortingOption("Date"),
                              buildSortingOption("Session"),
                            ],
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              Divider(
                color: pinkColor,
                height: 1.h,
              ),
              const SizedBox(height: 12),

              // Session's List (Always visible)
              buildSessionList(),

              Divider(
                color: pinkColor,
                height: 1.5.h,
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    isClientRateSelected = !isClientRateSelected;
                    selectedSessions.clear();

                    isAllSessionsSelected = false;
                  });
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(8.0),
                      border: Border.all(color: pinkColor, width: 1)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Session Title
                      Text(
                        "Download Contractor List For Client",
                        style:
                            const TextStyle(color: Colors.white, fontSize: 14),
                      ),

                      // Custom Checkbox Styled as Radio
                      Icon(
                        isClientRateSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: pinkColor,
                        // color: selectedSessions.contains(session)
                        //     ? Colors.pinkAccent
                        //     : Colors.white54,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // buildButton("Close", blackColor.withOpacity(0.4), () {
                  //   Navigator.pop(context);
                  // }),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          title: "Close")),
                  SizedBox(
                    width: 2.w,
                  ),
                  buildButton("Download", pinkColor, () {
                    Get.back();
                    if (isClientRateSelected) {
                      ApiService.downloadContractorListClientPdf(
                          widget.eventData.sId ?? "");
                      return;
                    }
                    ApiService.downloadContractorListPdf(
                        widget.eventData.sId ?? "",
                        sortingOrder == "Date" ? true : false,
                        !isAllSessionsSelected
                            ? selectedSessions.map((v) {
                                return v.sId!;
                              }).toList()
                            : null);
                    // CustomWidgets.showLoader();
                    // // log({
                    // //   "clientName":
                    // //       "${widget.client.firstName} ${widget.client.lastName}"
                    // // });
                    // String url =
                    //     "${ApiUrls.getEventContractorsExcelSheet}?eventId=${widget.eventData.sId ?? ""}&dateWise=${sortingOrder == "Date" ? true : false}";

                    // downloadAndSaveExcel(url, "ContractorsList", (progress) {
                    //   if (progress * 100 == 100) {
                    //     Get.back();
                    //     CustomWidgets.successSnackBar(content: "File download");
                    //   }
                    // }, {
                    //   "clientName":
                    //       "${widget.client.firstName}${widget.client.lastName}",
                    //   "eventName": widget.eventData.eventName,
                    //   if (!isAllSessionsSelected)
                    //     "sessionIds": selectedSessions.map((v) {
                    //       return v.sId;
                    //     }).toList()
                    // });
                    // log("All Sessions: $isAllSessionsSelected");
                    // log("Sorting Order: $sortingOrder");
                    // log("Selected Session: ${(selectedSessions.map((value) {
                    //   return {
                    //     "sessionId": value.sId,
                    //     "sessionName": value.sessionName
                    //   };
                    // }))}");
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Sorting Option Buttons
  // Sorting Option Radio Buttons
  Widget buildSortingOption(String title) {
    return GestureDetector(
      onTap: () {
        setState(() {
          sortingOrder = title;
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
        decoration: BoxDecoration(
          color: pinkColor.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // Title Text
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 10), // Add spacing

            // Custom Radio Button Icon
            Icon(
              sortingOrder == title
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: pinkColor,
            ),
          ],
        ),
      ),
    );
  }

  // State to hold multiple selected sessions

// Custom Session List with Checkboxes Styled Like Radio Buttons
  Widget buildSessionList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Session's List",
          style: TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 8),
        ...widget.sessionData.map(
          (session) => GestureDetector(
            onTap: () {
              setState(() {
                if (selectedSessions.contains(session)) {
                  selectedSessions
                      .remove(session); // Unselect if already selected
                  isClientRateSelected = false;
                } else {
                  selectedSessions.add(session); // Add to selected set
                  isAllSessionsSelected =
                      false; // "All Sessions" gets unchecked
                  isClientRateSelected = false;
                }
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              margin: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: pinkColor, width: 1)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Session Title
                  Expanded(
                    child: Text(
                      session.sessionName ?? "",
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),

                  // Custom Checkbox Styled as Radio
                  Icon(
                    selectedSessions.contains(session)
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: pinkColor,
                    // color: selectedSessions.contains(session)
                    //     ? Colors.pinkAccent
                    //     : Colors.white54,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Buttons (Close and Download)
  Widget buildButton(String text, Color color, VoidCallback onPressed) {
    return Expanded(
        child: CustomButton(onTap: onPressed, color: color, title: text));
  }
}

// Custom Radio Button Widget
class CustomRadioButton extends StatelessWidget {
  final bool value;
  final bool groupValue;
  final String title;
  final VoidCallback onTap;
  final Color activeColor;
  final Color inactiveColor;

  const CustomRadioButton({
    super.key,
    required this.value,
    required this.groupValue,
    required this.title,
    required this.onTap,
    this.activeColor = pinkColor,
    this.inactiveColor = pinkColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            // Custom Text Widget
            Expanded(
              child: CustomText(
                text: title,
                textSize: 12,
                textColor: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            // Radio Button Icon
            Icon(
              value == groupValue
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: value == groupValue ? activeColor : inactiveColor,
            ),
          ],
        ),
      ),
    );
  }
}
