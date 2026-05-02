import 'dart:io';

import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart';

customMenuThreeOptionsDialog(
    {required Offset offset,
    required BuildContext context,
    required List<PopupMenuEntry> menuItems}) {
  if (menuItems.isEmpty) {
    // Handle the case where there are no menu items
    CustomWidgets.errorSnackBar(
        content: "Menu items are empty. Cannot show menu");

    return;
  }

  showMenu(
    color: Colors.transparent,
    context: context,
    position: RelativeRect.fromLTRB(
      offset.dx,
      offset.dy * 1.2,
      offset.dx,
      offset.dy,
    ),
    items: menuItems,
  );
}

Future<void> generateExcelWithDropdown(List<String> positions) async {
  // FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  //     FlutterLocalNotificationsPlugin();
  // Create a new Excel Workbook
  final Workbook workbook = Workbook();

  // Access the active sheet
  final Worksheet sheet = workbook.worksheets[0];

  // Add Headers to the main sheet
  sheet.getRangeByName('A1').setText("Name*");
  sheet.getRangeByName('B1').setText("Phone Number");
  sheet.getRangeByName('C1').setText("Email*");
  sheet.getRangeByName('D1').setText("Mailing Address");
  sheet.getRangeByName('E1').setText("City");
  sheet.getRangeByName('F1').setText("State");
  sheet.getRangeByName('G1').setText("Zip Code");
  sheet.getRangeByName('H1').setText("Company Name");
  sheet.getRangeByName('I1').setText("Contractor Type*");
  sheet.getRangeByName('J1').setText("HR Approved*");
  sheet.getRangeByName('K1').setText("Status*");
  sheet.getRangeByName('L1').setText("Position Name");
  sheet.getRangeByName('M1').setText("Experience");

  // Add sample data to the main sheet
  sheet.getRangeByName('A2').setText("Sample Name");
  sheet.getRangeByName('B2').setText("+1 123-123-1234");
  sheet.getRangeByName('C2').setText("sample@example.com");
  sheet.getRangeByName('D2').setText("123 Street");
  sheet.getRangeByName('E2').setText("City Name");
  sheet.getRangeByName('F2').setText("State Name");
  sheet.getRangeByName('G2').setText("12345");
  sheet.getRangeByName('H2').setText("Sample Company");
  sheet.getRangeByName('I2').setText("w2");
  sheet.getRangeByName('J2').setText("TRUE");
  sheet.getRangeByName('K2').setText("TRUE");
  sheet
      .getRangeByName('L2')
      .setText(positions.isNotEmpty ? positions[0] : "N/A");
  sheet.getRangeByName('M2').setText("1");

  // Add data validation for the dropdown in the Position column
  final DataValidation dataValidation =
      sheet.getRangeByName('L2').dataValidation;
  dataValidation.listOfValues = positions;
  dataValidation.showErrorBox = true;

  Directory? dir;

  // Request storage permission before attempting to write to file
  // await requestStoragePermission();

  // Check platform and get the appropriate directory
  if (Platform.isAndroid) {
    dir = await getExternalStorageDirectory();
  } else if (Platform.isIOS) {
    dir = await getApplicationDocumentsDirectory();
  }

  if (dir != null) {
    // Create a folder inside the directory
    String newPath = "${dir.path}/ShowPhaze";
    final myDir = Directory(newPath);
    if (!await myDir.exists()) {
      await myDir.create(recursive: true); // Create folder if it doesn't exist
    }

    // Save the Excel file
    // final Directory directory = await getApplicationDocumentsDirectory();
    final String filePath = '$newPath/sample.xlsx';
    final List<int> bytes = workbook.saveAsStream();
    final File file = File(filePath);
    await file.writeAsBytes(bytes, flush: true);
    CustomWidgets.successSnackBar(content: "File download");

    // Show Notification
    // const AndroidNotificationDetails androidDetails =
    //     AndroidNotificationDetails('download_channel', 'Downloads',
    //         channelDescription: 'File download notifications',
    //         importance: Importance.high,
    //         priority: Priority.high);
    // const NotificationDetails notificationDetails =
    //     NotificationDetails(android: androidDetails);

    // Pass file path as payload
    // await flutterLocalNotificationsPlugin.show(
    //   0,
    //   'Download Complete',
    //   'The file is ready to open: sample.xlsx',
    //   notificationDetails,
    //   payload: filePath,
    // );

    // Open the file

    OpenFilex.open(filePath);
    // Share.shareXFiles([XFile(filePath)]);
  }
}
