import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/model/event_info_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/ui/admin/generate_qr/qr_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:share_plus/share_plus.dart';

class GenerateQRCodeScreen extends StatefulWidget {
  const GenerateQRCodeScreen({super.key});

  @override
  State<GenerateQRCodeScreen> createState() => _GenerateQRCodeScreenState();
}

class _GenerateQRCodeScreenState extends State<GenerateQRCodeScreen> {
  final QRCodeController qrController =
      Get.put(QRCodeController(), permanent: false);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true, // Allows popping the screen
      onPopInvoked: (didPop) {
        if (didPop) {
          Get.delete<QRCodeController>(); // Ensures the controller is removed
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: CustomWidgets.noAppBar(),
        body: CustomBackgroundContainer(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CommonToolBar(onBackClick: () {
                      Get.back();
                    }),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    const Center(
                      child: CustomText(
                        text: "Generate QR Code",
                        textColor: whiteColor,
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),

                    // Event Dropdown
                    _buildEventDropdown(),
                    const SizedBox(height: 16),

                    // Session Dropdown
                    _buildSessionDropdown(),
                    const SizedBox(height: 16),

                    // Date Picker
                    Obx(() => _buildDatePicker(context)),
                    SizedBox(
                        height: MediaQuery.of(context).size.height * 0.042),

                    // Generate Button
                    _buildButton(),
                    SizedBox(height: 2.h),
                    CustomButton(
                        onTap: () {
                          qrController.generateAppQRCode().then((value) {
                            showDialog(
                                context: context,
                                builder: (context) {
                                  return Dialog(
                                    backgroundColor: appColor,
                                    insetPadding: EdgeInsets.zero,
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(color: pinkColor),
                                          color: darkBlueColor),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const CustomText(
                                            text: "Share the mobile app ",
                                            textColor: whiteColor,
                                            textSize: 14,
                                          ),
                                          SizedBox(height: 2.h),
                                          QrImageView(
                                            backgroundColor: whiteColor,
                                            foregroundColor: blackColor,
                                            data: ApiUrls.smartRedirect,
                                            version: QrVersions.auto,
                                            gapless: true,
                                            errorCorrectionLevel:
                                                QrErrorCorrectLevel.M,
                                            size: 250,
                                          ),
                                          const SizedBox(height: 16),
                                          CustomButton(
                                            onTap: () => _showEmailDialog(
                                                isAppShare: true),
                                            color: pinkColor,
                                            title: "Send via Email",
                                          ),
                                          SizedBox(
                                            height: 1.5.h,
                                          ),
                                          CustomButton(
                                            onTap: () async {
                                              try {
                                                final bytes = qrController
                                                    .appQrCodeImage.value;
                                                if (bytes == null) {
                                                  CustomWidgets.errorSnackBar(
                                                      content:
                                                          'QR code image not available');

                                                  return;
                                                }

                                                // Save to temporary file
                                                final tempDir =
                                                    await getTemporaryDirectory();
                                                final file = await File(
                                                        '${tempDir.path}/qr_code.png')
                                                    .create();
                                                await file.writeAsBytes(bytes);

                                                // Share the image
                                                await Share.shareXFiles(
                                                  [XFile(file.path)],
                                                  text:
                                                      'Scan this QR to install the app:\n${ApiUrls.smartRedirect}',
                                                  subject:
                                                      'Install the ShowPhaze App',
                                                );
                                              } catch (e) {}
                                            },
                                            color: pinkColor,
                                            title: "Share",
                                          ),
                                          SizedBox(
                                            height: 1.5.h,
                                          ),
                                          CustomStrokeBtn(
                                            onTap: Get.back,
                                            title: "Cancel",
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                });
                          });
                        },
                        color: pinkColor,
                        title: "Share Mobile App"),

                    SizedBox(
                        height: MediaQuery.of(context).size.height * 0.022),

                    // QR Code Display Section
                    Obx(() => _buildQRCodeSection()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton() {
    return CustomButton(
        onTap: () async => await qrController.generateQRCode(),
        color: pinkColor,
        title: "Generate");
  }

  Widget _buildEventDropdown() {
    return Obx(() => CustomDropdownButtonFormField<EventInfoModel>(
          isSearchable: true,
          items: qrController.events,
          itemValue: (event) => event.sId.toString(),
          itemText: (event) => event.eventName ?? 'Unnamed Event',
          value: qrController.selectedEventId.value,
          onChanged: (String? newValue) async {
            if (newValue != null) {
              // Find and store both ID and name
              final selectedEvent = qrController.events.firstWhere(
                (e) => e.sId == newValue,
                orElse: () => EventInfoModel(),
              );

              qrController.selectedEventId.value = newValue;
              qrController.selectedEventName.value =
                  selectedEvent.eventName ?? '';
              qrController.selectedEventTimeZone.value =
                  selectedEvent.eventTimezone ?? '';

              await qrController.fetchSessions(newValue);
              setState(() {
                qrController.clearSelection();
              });
            }
          },
          heading: 'Select Event',
          suggestion: 'Select Event',
          hasBorder: true,
          borderColor: pinkColor,
          dropdownBgColor: Colors.transparent,
          showIcon: true,
          setCenter: false,
        ));
  }

  Widget _buildSessionDropdown() {
    return Obx(() => CustomDropdownButtonFormField<SessionInfoModel>(
          isSearchable: true,
          searchHint: "Search Session",
          items: qrController.sessions,
          itemValue: (session) => session.sId.toString(),
          itemText: (session) => session.sessionName ?? 'Unnamed Session',
          value: qrController.selectedSessionId.value,
          onChanged: (String? newValue) async {
            if (newValue != null) {
              // Find and store both ID and name
              final selectedSession = qrController.sessions.firstWhere(
                (s) => s.sId == newValue,
                orElse: () => SessionInfoModel(),
              );

              qrController.selectedSessionId.value = newValue;
              qrController.selectedSessionName.value =
                  selectedSession.sessionName ?? '';

              await qrController.fetchSessionDates(newValue);
            }
          },
          heading: 'Select Session',
          suggestion: 'Select Session',
          hasBorder: true,
          borderColor: pinkColor,
          dropdownBgColor: Colors.transparent,
          showIcon: true,
          setCenter: false,
        ));
  }

  Widget _buildDatePicker(BuildContext context) {
    return InkWell(
      onTap: qrController.selectedSessionId.value == null
          ? null
          : () => _selectDate(context),
      child: CustomTextField(
        contentPadding: const EdgeInsets.all(15),
        borderColor: pinkColor,
        heading: "Select Date",
        showOptional: true,
        controller: qrController.dateController,
        hintText: "Type here...",
        suffixIcon: 'assets/images/ic_calender.png',
        textInputType: TextInputType.text,
        textInputAction: TextInputAction.next,
        enabled: false,
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime now = DateTime.now();

    // Try parsing session start and end dates
    DateTime? sessionStart =
        DateTime.tryParse(qrController.sessionDates.single.sessionStart ?? "");
    DateTime? sessionEnd =
        DateTime.tryParse(qrController.sessionDates.single.sessionEnd ?? "");

    // If both sessionStart and sessionEnd are null or empty, allow unrestricted date selection
    bool isSessionDatesAvailable = sessionStart != null && sessionEnd != null;

    DateTime initialDate = now; // Default to today
    DateTime firstDate = isSessionDatesAvailable ? sessionStart : now;
    DateTime lastDate = isSessionDatesAvailable
        ? sessionEnd
        : DateTime.now(); // No restriction if no session dates

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isSessionDatesAvailable ? null : initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null && picked != qrController.selectedDate.value) {
      qrController.selectedDate.value = picked;
      qrController.dateController.text = CustomWidgets.formattedStringDateYy(
        qrController.selectedDate.value?.toIso8601String(),
      );
    }
  }

  Widget _buildQRCodeSection() {
    if (qrController.qrCodeImage.value == null) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        QrImageView(
          backgroundColor: whiteColor,
          foregroundColor: blackColor,
          data: qrController.base64value.value!,
          version: QrVersions.auto,
          gapless: true,
          errorCorrectionLevel: QrErrorCorrectLevel.M,
          size: 350,
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: CustomButton(
                onTap: _saveQRCodeToDevice,
                color: pinkColor,
                title: "Save to Device",
              ),
            ),
            SizedBox(
              width: 2.w,
            ),
            Expanded(
              child: CustomButton(
                onTap: _logQRCode,
                color: pinkColor,
                title: "log",
              ),
            ),
            SizedBox(
              width: 2.w,
            ),
            Expanded(
              child: CustomButton(
                onTap: _showEmailDialog,
                color: pinkColor,
                title: "Send via Email",
              ),
            ),
          ],
        ),
        // _showEmailDialog(),
      ],
    );
  }

  void _saveQRCodeToDevice() async {
    // Check for null QR code
    final qrBytes = qrController.qrCodeImage.value;
    if (qrBytes == null) {
      CustomWidgets.errorSnackBar(content: 'No QR code to save');
      return;
    }

    try {
      // Get directory with fallback
      Directory? dir;

      // Check platform and get the appropriate directory
      if (Platform.isAndroid) {
        dir = Directory(
            '/storage/emulated/0/Download'); // Use common Downloads directory
      } else if (Platform.isIOS) {
        dir =
            await getApplicationDocumentsDirectory(); // Documents directory for iOS
      }

      if (dir != null) {
        // Create a folder inside the directory
        String newPath = "${dir.path}/ShowPhaze";
        final myDir = Directory(newPath);
        if (!await myDir.exists()) {
          await myDir.create(
              recursive: true); // Create folder if it doesn't exist
        }

        // Save file
        final filePath =
            '${dir.path}/qrcode_${DateTime.now().millisecondsSinceEpoch}.jpg';
        await File(filePath).writeAsBytes(qrBytes);

        // Success
        CustomWidgets.successSnackBar(
          content: 'QR code saved ',
        );
        OpenFilex.open(filePath);
      }
    } catch (e) {
      CustomWidgets.errorSnackBar(
          content: 'Error saving QR code: ${e.toString()}');
    }
  }

/*
  Future<bool> _checkAndRequestStoragePermission() async {
    if (!Platform.isAndroid) {
      return true; // iOS doesn't need storage permission
    }

    try {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt =
          androidInfo.version.sdkInt ?? 29; // Default to API 29 if null

      final permission =
          sdkInt >= 30 ? Permission.manageExternalStorage : Permission.storage;

      final status = await permission.request();

      if (status.isGranted) return true;

      if (status.isPermanentlyDenied) {
        CustomWidgets.errorSnackBar(
          content: 'Permission permanently denied. Enable in settings.',
        );
        openAppSettings();
      } else {
        CustomWidgets.errorSnackBar(content: 'Storage permission denied');
      }
      return false;
    } catch (e) {
      CustomWidgets.errorSnackBar(content: 'Permission error: ${e.toString()}');
      return false;
    }
  }
*/
  void _logQRCode() async {
    if (qrController.qrCodeImage.value == null) {
      CustomWidgets.errorSnackBar(content: 'No QR code to log');
      return;
    }

    try {
      // Create a PDF document and add the QR code image.
      final pdf = pw.Document();
      final image = pw.MemoryImage(qrController.qrCodeImage.value!);
      pdf.addPage(pw.Page(
        build: (pw.Context context) => pw.Center(child: pw.Image(image)),
      ));

      // Save the PDF to a temporary directory.
      final tempDir = await getTemporaryDirectory();
      final pdfPath =
          '${tempDir.path}/qrcode_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File(pdfPath);
      await file.writeAsBytes(await pdf.save());

      // Open the PDF file using the device's default PDF viewer.
      await OpenFilex.open(pdfPath);
      CustomWidgets.successSnackBar(
          content: 'QR code PDF generated. Use your device loging option.');
    } catch (e) {
      CustomWidgets.errorSnackBar(content: 'Error loging QR code: $e');
    }
  }

  void _showEmailDialog({bool? isAppShare = false}) {
    final emailController = TextEditingController();
    final RxList<String> emailList = <String>[].obs;
    final FocusNode emailFocusNode = FocusNode();
    final RxBool isValid = true.obs;
    final LayerLink layerLink = LayerLink();

    bool validateEmail(String email) {
      return RegExp(
              r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
          .hasMatch(email);
    }

    // Modified _addEmail function
    void addEmail(String value) {
      final emails = value
          .split(RegExp(r'[;, ]')) // split on ; , or space
          .map((e) => CustomWidgets.sanitizeEmail(e))
          .where((e) => e.isNotEmpty);
      for (final email in emails) {
        if (validateEmail(email)) {
          if (!emailList.contains(email)) {
            emailList.add(email);
          }
        } else {
          isValid.value = false;
        }
      }
      emailController.clear();
      emailFocusNode.requestFocus();
    }

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: appColor,
          shape: BeveledRectangleBorder(
            side: const BorderSide(color: pinkColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: CompositedTransformTarget(
            link: layerLink,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.7,
                maxWidth: double.infinity,
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Send QR Code via Email',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(color: whiteColor),
                  ),
                  const SizedBox(height: 16),

                  // Email Input Section
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: whiteColor),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Obx(() => Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      ...emailList.map((email) => Chip(
                                            label: CustomText(
                                              text: email,
                                              textSize: 10,
                                              textColor: whiteColor,
                                            ),
                                            backgroundColor: pinkColor,
                                            deleteIcon: const Icon(Icons.close,
                                                size: 18, color: Colors.white),
                                            onDeleted: () =>
                                                emailList.remove(email),
                                          )),
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(
                                            minWidth: 150, maxWidth: 500),
                                        child: TextField(
                                          controller: emailController,
                                          focusNode: emailFocusNode,
                                          style: TextStyle(
                                              fontSize: 10.sp,
                                              color: Colors.white),
                                          decoration: const InputDecoration(
                                            hintText: 'Type emails here...',
                                            hintStyle:
                                                TextStyle(color: Colors.grey),
                                            border: InputBorder.none,
                                            isDense: true,
                                          ),
                                          onChanged: (value) {
                                            if (value.endsWith(';') ||
                                                value.endsWith(',') ||
                                                value.endsWith(' ')) {
                                              addEmail(value);
                                            }
                                          },
                                          onSubmitted: addEmail,
                                        ),
                                      ),
                                    ],
                                  )),
                            ),
                            IconButton(
                              icon:
                                  const Icon(Icons.close, color: Colors.white),
                              onPressed: () => emailList.clear(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Obx(() => isValid.value
                      ? const SizedBox.shrink()
                      : const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                            'Invalid Email',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        )),

                  const SizedBox(height: 16),

                  // Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: CustomStrokeBtn(
                          onTap: Get.back,
                          title: 'Cancel',
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: CustomButton(
                          onTap: () {
                            if (emailController.text.trim().isNotEmpty) {
                              addEmail(CustomWidgets.sanitizeEmail(
                                  emailController.text));
                            }
                            if (emailList.isEmpty) {
                              CustomWidgets.errorSnackBar(
                                  content: 'Please enter at least one email');
                              return;
                            }
                            if (emailList.every((e) => validateEmail(e))) {
                              if (isAppShare == true) {
                                qrController.shareAppQRCode(emailList.toList());
                              } else {
                                qrController.shareQRCode(emailList.toList());
                              }
                              // qrController.shareQRCode(emailList.toList());
                              Get.back();
                            } else {
                              isValid.value = false;
                            }
                          },
                          color: pinkColor,
                          title: "Send",
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
