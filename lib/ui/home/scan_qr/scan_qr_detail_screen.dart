import 'dart:developer';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:interval_time_picker/interval_time_picker.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/qr_event_data_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/routes/constants_keys.dart';
import 'package:showphaze/services/deep_link_service.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/home/controller/opportunity_controller.dart';
import 'package:showphaze/ui/home/scan_qr/controller/scan_qr_controller.dart';
// import 'package:showphaze/ui/home/scan/controller/scan_qr_controller.dart';
import 'package:showphaze/utils/timezone_constants.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../network/client/api_url.dart';
import '../../../network/client/dio_client.dart';
import '../../../network/model/common_models/single_model.dart';
import '../../../network/model/user_model.dart';
import '../../onboarding_contractor/controller/onboarding_controller.dart';
import '../../../widgets/upload_media_dialog.dart';
import '../schedule/controller/schedule_controller.dart';

class ScanQrDetailScreen extends StatefulWidget {
  final dynamic arguments;
  const ScanQrDetailScreen({super.key, this.arguments});

  @override
  State<ScanQrDetailScreen> createState() => _ScanQrDetailScreenState();
}

class _ScanQrDetailScreenState extends State<ScanQrDetailScreen> {
  String? selectedDate;
  final TextEditingController checkInController = TextEditingController();
  final TextEditingController checkOutController = TextEditingController();
  final TextEditingController mealBreakInController = TextEditingController();
  final TextEditingController mealBreakOutController = TextEditingController();
  final TextEditingController secondBreakInController = TextEditingController();
  final TextEditingController secondBreakOutController =
      TextEditingController();
  String? qrData;
  Set<String> filledFields = {};
  String? firstBreakDuration;
  String? secondBreakDuration;
  OnboardingController onboardingController = Get.put(OnboardingController());

  @override
  void initState() {
    if (widget.arguments != null && widget.arguments["qrData"] != null) {
      qrData = widget.arguments["qrData"];
      Future.microtask(() {
        scanQrController.decodeQrData(qrData ?? "");
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // First, fetch the local profile if needed
      await updateUserProfile();

      // Then check for profile updates and handle contractor type changes via onboardingController
      await onboardingController.updateUserProfile();
      await _checkAndHandleContractorTypeChange();
    });

    super.initState();
  }

  Future<void> _checkAndHandleContractorTypeChange() async {
    // Fetch fresh profile from server

    // If the server says agreements are not yet accepted, show the agreement screen
    final userData = Get.find<Storage>().restoreUserData();
    final bool? isAgreementAccepted = userData.isAgreementAccepted;
    final String? contractorType = userData.contractorType;
    final bool? isApproved = userData.isApproved;

    if (contractorType != null &&
        contractorType.isNotEmpty &&
        contractorType != "NA" &&
        contractorType != "TBD") {
      if (isAgreementAccepted == false && isApproved == true) {
        Get.toNamed(Routes.documentAndContractsScreen);
      }
    }
  }

  final ScanQrController scanQrController = Get.put(ScanQrController());
  final ScheduleController scheduleController = Get.put(ScheduleController());

  String? selectedField;
  String? selectedPosition;
  String? lastPrepopulatedPosition;
  String qrCodeScanTime = DateFormat('hh:mm a').format(DateTime.now());
  bool showSecondBreak = false;

  Set<String> disabledFields = {};

  Future<bool> _handleBackNavigation() async {
    log('⬅️ Back button pressed from ScanQrDetailScreen');

    // Check if user is logged in
    final token = Get.find<Storage>().getValue(ConstantKeys.userToken) ?? "";

    if (token.isEmpty) {
      // Not logged in - go to login screen
      log('🔐 User not logged in, going to login screen');
      Get.offAllNamed(Routes.loginOptionScreen);
      return false; // Prevent default back
    } else {
      // Logged in - check if coming from deep link
      if (DeepLinkService().isFromDeepLink) {
        log('🔗 Coming from deep link, resetting flag and going to home');
        DeepLinkService().getPendingQRData();
        // Reset flag FIRST
        DeepLinkService().resetDeepLinkFlag();

        // Navigate to home screen
        Get.offAllNamed(Routes.homeScreen);

        // Refresh data AFTER navigation
        Future.delayed(const Duration(milliseconds: 500), () async {
          try {
            final opportunityController = Get.find<OpportunityController>();
            await Future.wait<void>([
              opportunityController.getPendingAppliedOpportunitiesApi(),
              opportunityController.hitOpportunitiesScheduleApi(),
              opportunityController.getSpecificPreBookContractorApi()
            ]);
            log('✅ Data refreshed successfully');
          } catch (e) {
            log('❌ Error refreshing data: $e');
          }
        });

        return false; // Prevent default back
      } else {
        // Normal back - allow default behavior
        // Get.back();
        Get.offAllNamed(Routes.homeScreen);

        // Refresh data AFTER navigation
        Future.delayed(const Duration(milliseconds: 500), () async {
          try {
            final opportunityController = Get.find<OpportunityController>();
            await Future.wait<void>([
              opportunityController.getPendingAppliedOpportunitiesApi(),
              opportunityController.hitOpportunitiesScheduleApi(),
              opportunityController.getSpecificPreBookContractorApi()
            ]);
            log('✅ Data refreshed successfully');
          } catch (e) {
            log('❌ Error refreshing data: $e');
          }
        });
        log('↩️ Normal back navigation');
        return true; // Allow default back
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: _handleBackNavigation,
        child: Scaffold(
          body: CustomBackgroundContainer(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      CommonToolBar(
                        onBackPressed: _handleBackNavigation,
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      // ScanQrDetailDialog()
                      Obx(() {
                        if (scanQrController.isLoading.value) {
                          return SizedBox(
                            height: 70.h,
                            child: Center(
                              child: CustomWidgets.cupertino(),
                            ),
                          );
                        }

                        final eventData = scanQrController.eventData;

                        // Use a Map to ensure uniqueness - key is normalized date, value is formatted date
                        final Map<String, String> dateMap = {};

                        for (var item in eventData.value.positions ?? []) {
                          if (item.startDate != null &&
                              item.startDate!.isNotEmpty) {
                            try {
                              final date = DateTime.parse(item.startDate!);
                              final normalizedDate =
                                  DateFormat('yyyy-MM-dd').format(date);
                              // Only add if not already present (this ensures uniqueness)
                              if (!dateMap.containsKey(normalizedDate)) {
                                dateMap[normalizedDate] =
                                    DateFormat('EEE MM/dd/yyyy').format(date);
                              }
                            } catch (e) {
                              // Skip invalid dates
                            }
                          }
                        }

                        // Get sorted list of unique normalized dates
                        final List<String> uniqueDates = dateMap.keys.toList()
                          ..sort();

                        if (selectedDate == null &&
                            scanQrController.givenDate.value.isNotEmpty) {
                          // Normalize the given date to match the format
                          try {
                            final givenDate = DateTime.parse(
                                scanQrController.givenDate.value);
                            final normalizedGivenDate =
                                DateFormat('yyyy-MM-dd').format(givenDate);

                            if (uniqueDates.contains(normalizedGivenDate)) {
                              selectedDate = normalizedGivenDate;

                              final List filtered = (eventData.value.positions
                                      ?.where((item) {
                                    if (item.startDate == null) return false;
                                    try {
                                      final itemDate =
                                          DateTime.parse(item.startDate!);
                                      final normalizedItemDate =
                                          DateFormat('yyyy-MM-dd')
                                              .format(itemDate);
                                      return normalizedItemDate == selectedDate;
                                    } catch (e) {
                                      return false;
                                    }
                                  }).toList() ??
                                  []);

                              if (filtered.length == 1) {
                                if (filtered[0] is PositionModel) {
                                  selectedPosition = filtered[0].id;
                                } else {
                                  selectedPosition = filtered[0]["_id"];
                                }
                              }
                            }
                          } catch (e) {
                            // Invalid date format, skip
                          }
                        } else if (selectedDate == null &&
                            uniqueDates.isNotEmpty) {
                          selectedDate = uniqueDates[0];

                          final List filtered = (eventData.value.positions
                                  ?.where((item) {
                                if (item.startDate == null) return false;
                                try {
                                  final itemDate =
                                      DateTime.parse(item.startDate!);
                                  final normalizedItemDate =
                                      DateFormat('yyyy-MM-dd').format(itemDate);
                                  return normalizedItemDate == selectedDate;
                                } catch (e) {
                                  return false;
                                }
                              }).toList() ??
                              []);

                          if (filtered.length == 1) {
                            if (filtered[0] is PositionModel) {
                              selectedPosition = filtered[0].id;
                            } else {
                              selectedPosition = filtered[0]["_id"];
                            }
                          }
                        }

                        // Ensure selectedDate is valid before rendering dropdown
                        if (selectedDate != null &&
                            !uniqueDates.contains(selectedDate)) {
                          selectedDate =
                              uniqueDates.isNotEmpty ? uniqueDates[0] : null;
                        }

                        // Filter positions based on the selected date
                        final List<PositionModel> filteredPositions =
                            selectedDate != null
                                ? (eventData.value.positions ?? [])
                                    .where((item) {
                                    if (item.startDate == null) return false;
                                    try {
                                      final itemDate =
                                          DateTime.parse(item.startDate!);
                                      final normalizedItemDate =
                                          DateFormat('yyyy-MM-dd')
                                              .format(itemDate);
                                      return normalizedItemDate == selectedDate;
                                    } catch (e) {
                                      return false;
                                    }
                                  }).toList()
                                : [];
                        print("filteredPositions $filteredPositions");

                        if (selectedPosition != null &&
                            filteredPositions.isNotEmpty &&
                            lastPrepopulatedPosition != selectedPosition) {
                          final selectedPos = filteredPositions.firstWhere(
                            (pos) => pos.id == selectedPosition,
                            orElse: () => PositionModel(),
                          );

                          _prepopulateFields(selectedPos);
                          lastPrepopulatedPosition =
                              selectedPosition; // Update the flag
                        }
                        return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Center(
                                child: CustomText(
                                  text: 'Log Hours',
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.bold,
                                  textSize: 16,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8.0),
                                decoration: BoxDecoration(
                                  // color: blackColor,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: pinkColor),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Center(
                                      child: CustomText(
                                        text:
                                            "Event: ${eventData.value.eventName ?? "N/A"}",
                                        textColor: pinkColor,
                                        textSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Center(
                                      child: CustomText(
                                        text:
                                            "Session: ${eventData.value.sessionName ?? "N/A"}",
                                        textColor: whiteColor,
                                        textSize: 11,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const CustomText(
                                      text: "Date:",
                                      textColor: whiteColor,
                                      textSize: 10,
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: whiteColor),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton2<String>(
                                          isDense: true,
                                          dropdownStyleData: DropdownStyleData(
                                            decoration: BoxDecoration(
                                              border:
                                                  Border.all(color: whiteColor),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              color: Colors.black,
                                            ),
                                          ),
                                          items: uniqueDates.isEmpty
                                              ? [
                                                  const DropdownMenuItem<
                                                      String>(
                                                    value: null,
                                                    enabled: false,
                                                    child: CustomText(
                                                      text:
                                                          "No dates available",
                                                      textSize: 10,
                                                      textColor: Colors.grey,
                                                    ),
                                                  )
                                                ]
                                              : uniqueDates.map<
                                                      DropdownMenuItem<String>>(
                                                  (normalizedDate) {
                                                  // Use the formatted date from the map for display
                                                  String formattedDate =
                                                      dateMap[normalizedDate] ??
                                                          normalizedDate;
                                                  return DropdownMenuItem<
                                                      String>(
                                                    value: normalizedDate,
                                                    child: CustomText(
                                                      text: formattedDate,
                                                      textSize: 10,
                                                      textColor: whiteColor,
                                                    ),
                                                  );
                                                }).toList(),
                                          value: selectedDate,
                                          onChanged: (value) {
                                            setState(() {
                                              selectedDate = value;
                                              lastPrepopulatedPosition = null;
                                              _clearAllControllers();

                                              final List<dynamic> newFiltered =
                                                  (eventData.value.positions ??
                                                          [])
                                                      .where((item) {
                                                if (item.startDate == null)
                                                  return false;
                                                try {
                                                  final itemDate =
                                                      DateTime.parse(
                                                          item.startDate!);
                                                  final normalizedItemDate =
                                                      DateFormat('yyyy-MM-dd')
                                                          .format(itemDate);
                                                  return normalizedItemDate ==
                                                      selectedDate;
                                                } catch (e) {
                                                  return false;
                                                }
                                              }).toList();

                                              if (newFiltered.length == 1) {
                                                if (newFiltered[0]
                                                    is PositionModel) {
                                                  selectedPosition =
                                                      newFiltered[0].id;
                                                } else {
                                                  selectedPosition =
                                                      newFiltered[0]["_id"];
                                                }
                                              } else {
                                                selectedPosition = null;
                                              }
                                            });
                                          },
                                          hint: const Text(
                                            "Select Date",
                                            style:
                                                TextStyle(color: Colors.grey),
                                          ),
                                          style: const TextStyle(
                                              color: Colors.black),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    if (selectedDate != null)
                                      filteredPositions.length > 1
                                          ? Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const CustomText(
                                                  text: "Select Position:",
                                                  textColor: whiteColor,
                                                  textSize: 10,
                                                ),
                                                const SizedBox(height: 4),
                                                Container(
                                                  width: double.infinity,
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 8),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                    border: Border.all(
                                                        color: whiteColor),
                                                  ),
                                                  child:
                                                      DropdownButtonHideUnderline(
                                                    child:
                                                        DropdownButton2<String>(
                                                      isExpanded: true,
                                                      isDense: true,
                                                      dropdownStyleData:
                                                          DropdownStyleData(
                                                        decoration:
                                                            BoxDecoration(
                                                          border: Border.all(
                                                              color:
                                                                  whiteColor),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          color: Colors.black,
                                                        ),
                                                      ),
                                                      items: filteredPositions
                                                              .isEmpty
                                                          ? [
                                                              const DropdownMenuItem<
                                                                  String>(
                                                                value: null,
                                                                enabled: false,
                                                                child:
                                                                    CustomText(
                                                                  text:
                                                                      "No positions available",
                                                                  textSize: 10,
                                                                  textColor:
                                                                      Colors
                                                                          .grey,
                                                                ),
                                                              )
                                                            ]
                                                          : filteredPositions.map<
                                                                  DropdownMenuItem<
                                                                      String>>(
                                                              (position) {
                                                              return DropdownMenuItem<
                                                                  String>(
                                                                value:
                                                                    position.id,
                                                                child:
                                                                    CustomText(
                                                                  text: position.positionOrder !=
                                                                              null &&
                                                                          position.positionOrder! !=
                                                                              0
                                                                      ? "${position.positionName ?? 'Unknown'} - ${position.positionOrder}"
                                                                      : position
                                                                              .positionName ??
                                                                          "Unknown",
                                                                  textSize: 10,
                                                                  textColor:
                                                                      whiteColor,
                                                                ),
                                                              );
                                                            }).toList(),
                                                      value: selectedPosition,
                                                      onChanged: (value) {
                                                        setState(() {
                                                          selectedPosition =
                                                              value;
                                                          lastPrepopulatedPosition =
                                                              null;
                                                        });
                                                        // scanQrController
                                                        //     .retrieveQRGenerateTimeLogs(
                                                        //         value ?? "");
                                                      },
                                                      hint: const Text(
                                                        "Select Position",
                                                        style: TextStyle(
                                                            color: Colors.grey),
                                                      ),
                                                      style: const TextStyle(
                                                          color: Colors.black),
                                                    ),
                                                  ),
                                                ),
                                                // SizedBox(
                                                //   height: 1.5.h,
                                                // ),
                                                // if (scanQrController
                                                //         .lastQRGenerateTime.isNotEmpty &&
                                                //     scanQrController
                                                //             .lastQRGenerateTime.value !=
                                                //         '')
                                                //   CustomText(
                                                //     text:
                                                //         "Last QR Generated for this position on: ${CustomWidgets.formattedStringDateAndTime(scanQrController.lastQRGenerateTime.value, false)}",
                                                //     textColor: whiteColor,
                                                //     textSize: 9,
                                                //   ),
                                              ],
                                            )
                                          : Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    const CustomText(
                                                      text:
                                                          "Selected Position:",
                                                      textColor: whiteColor,
                                                      textSize: 10,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Expanded(
                                                      child: CustomText(
                                                        text: filteredPositions[
                                                                            0]
                                                                        .positionOrder !=
                                                                    null &&
                                                                filteredPositions[
                                                                            0]
                                                                        .positionOrder! !=
                                                                    0
                                                            ? "${filteredPositions[0].positionName ?? ''} - ${filteredPositions[0].positionOrder}"
                                                            : filteredPositions[
                                                                        0]
                                                                    .positionName ??
                                                                "",
                                                        textSize: 10,
                                                        textColor: whiteColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: 1.5.h,
                                                ),
                                                // if (scanQrController
                                                //         .lastQRGenerateTime.isNotEmpty &&
                                                //     scanQrController
                                                //             .lastQRGenerateTime.value !=
                                                //         '')
                                                //   CustomText(
                                                //     text:
                                                //         "Last QR Generated for this position on: ${CustomWidgets.formattedStringDateAndTime(scanQrController.lastQRGenerateTime.value, false)}",
                                                //     textColor: whiteColor,
                                                //     textSize: 9,
                                                //   ),
                                              ],
                                            )
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: whiteColor)),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildTimeField(
                                            'Check In',
                                            checkInController,
                                            whiteColor,
                                            'checkIn',
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _buildTimeField(
                                            'Check Out',
                                            checkOutController,
                                            whiteColor,
                                            'checkOut',
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 70.0),
                                      child: Divider(
                                        color: pinkColor,
                                      ),
                                    ),
                                    // const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildTimeField(
                                            '1st Break Start',
                                            mealBreakOutController,
                                            whiteColor,
                                            'mealBreakOut',
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _buildTimeField(
                                            '1st Break End',
                                            mealBreakInController,
                                            whiteColor,
                                            'mealBreakIn',
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (firstBreakDuration != null)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            top: 4, bottom: 2),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.timer_outlined,
                                              color: pinkColor,
                                              size: 14,
                                            ),
                                            const SizedBox(width: 4),
                                            CustomText(
                                              text:
                                                  '1st Break Duration: $firstBreakDuration',
                                              textColor: pinkColor,
                                              textSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ],
                                        ),
                                      ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildTimeField(
                                            '2nd Break Start',
                                            secondBreakOutController,
                                            whiteColor,
                                            'secondBreakOut',
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _buildTimeField(
                                            '2nd Break End',
                                            secondBreakInController,
                                            whiteColor,
                                            'secondBreakIn',
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (secondBreakDuration != null)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            top: 4, bottom: 2),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.timer_outlined,
                                              color: pinkColor,
                                              size: 14,
                                            ),
                                            const SizedBox(width: 4),
                                            CustomText(
                                              text:
                                                  '2nd Break Duration: $secondBreakDuration',
                                              textColor: pinkColor,
                                              textSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              // SizedBox(
                              //   height: 2.h,
                              // ),
                              // Row(
                              //   children: [
                              //     CustomText(
                              //       text: "QR code scan time: ",
                              //       textColor: whiteColor,
                              //       textSize: 12,
                              //     ),
                              //     InkWell(
                              //       onTap: () {
                              //         _selectTime(context, null, isFromQrTime: true);
                              //       },
                              //       child: Row(
                              //         children: [
                              //           CustomText(
                              //             text:
                              //                 qrCodeScanTime, // Now this will update properly
                              //             textColor: whiteColor,
                              //             textSize: 12,
                              //             underline: true,
                              //           ),
                              //           SizedBox(
                              //             width: 2.w,
                              //           ),
                              //           const Icon(
                              //             Icons.edit,
                              //             color: whiteColor,
                              //             size: 16,
                              //           )
                              //         ],
                              //       ),
                              //     ),
                              //   ],
                              // ),
                              SizedBox(
                                height: 2.h,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    // flex: 2,
                                    child: CustomButton(
                                        onTap: () {
                                          // Check if event and position are selected
                                          if (scanQrController.eventId.value ==
                                                  null ||
                                              scanQrController
                                                  .eventId.value.isEmpty) {
                                            CustomWidgets.errorSnackBar(
                                                content:
                                                    "Please scan a valid QR code first");
                                            return;
                                          }

                                          // Determine position ID
                                          String? positionId;
                                          final eventData =
                                              scanQrController.eventData.value;

                                          if (selectedDate != null) {
                                            final List<PositionModel>
                                                filteredPositions =
                                                (eventData.positions ?? [])
                                                    .where((item) {
                                              if (item.startDate == null)
                                                return false;
                                              try {
                                                final itemDate = DateTime.parse(
                                                    item.startDate!);
                                                final normalizedItemDate =
                                                    DateFormat('yyyy-MM-dd')
                                                        .format(itemDate);
                                                return normalizedItemDate ==
                                                    selectedDate;
                                              } catch (e) {
                                                return false;
                                              }
                                            }).toList();

                                            if (filteredPositions.length == 1) {
                                              positionId =
                                                  filteredPositions[0].id;
                                            } else if (filteredPositions
                                                        .length >
                                                    1 &&
                                                selectedPosition != null) {
                                              positionId = selectedPosition;
                                            }
                                          }

                                          if (positionId == null ||
                                              positionId.isEmpty) {
                                            CustomWidgets.errorSnackBar(
                                                content:
                                                    "Please select a position before uploading media");
                                            return;
                                          }

                                          // Set the required values in scheduleController
                                          scheduleController.eventId.value =
                                              scanQrController.eventId.value;
                                          scheduleController.positionId.value =
                                              positionId;

                                          // Show upload dialog
                                          UploadMediaDialog.show(
                                            context,
                                            onUpload:
                                                (files, caption, date, time) {
                                              Get.back();
                                              scheduleController
                                                  .uploadPositionMedia(
                                                files: files,
                                                caption: caption,
                                                date: date,
                                                time: time,
                                              );
                                            },
                                          );
                                        },
                                        color: pinkColor,
                                        title: "Add Media"),
                                  ),
                                  SizedBox(width: 2.w),
                                  // Expanded(
                                  //   child: CustomStrokeBtn(
                                  //       onTap: () {
                                  //         Get.back();
                                  //       },
                                  //       title: "Cancel"),
                                  // ),
                                  // SizedBox(
                                  //   width: 2.w,
                                  // ),
                                  Expanded(
                                      child: CustomButton(
                                          onTap: () async {
                                            if (selectedDate == null) {
                                              CustomWidgets.errorSnackBar(
                                                  content:
                                                      "Please select a date before submitting");
                                              return;
                                            }

                                            // Determine the correct position ID
                                            String? positionId;
                                            if (filteredPositions.length > 1) {
                                              positionId = selectedPosition;
                                            } else if (filteredPositions
                                                    .length ==
                                                1) {
                                              positionId =
                                                  filteredPositions[0].id;
                                            }

                                            if (positionId == null) {
                                              CustomWidgets.errorSnackBar(
                                                  content:
                                                      "No position available for the selected date");
                                              return;
                                            }

                                            Map<String, dynamic> requestData = {
                                              "sessionId": scanQrController
                                                  .sessionId.value,
                                              "id": positionId,
                                            };

                                            // Use the selected date instead of DateTime.now()
                                            DateTime submitDate =
                                                DateTime.now();
                                            if (selectedDate != null) {
                                              try {
                                                submitDate = DateTime.parse(
                                                    selectedDate!);
                                              } catch (e) {
                                                log("Error parsing selectedDate: $e");
                                              }
                                            }

                                            if (selectedField == 'checkIn') {
                                              requestData[
                                                      "contractor_actualStart"] =
                                                  CustomWidgets.convertToUtc(
                                                      checkInController.text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                              requestData["actualStart"] =
                                                  CustomWidgets.convertToUtc(
                                                      checkInController.text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                              qrCodeScanTime =
                                                  CustomWidgets.convertToUtc(
                                                      checkInController.text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                            } else if (selectedField ==
                                                'checkOut') {
                                              requestData[
                                                      "contractor_actualEnd"] =
                                                  CustomWidgets.convertToUtc(
                                                      checkOutController.text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                              requestData["actualEnd"] =
                                                  CustomWidgets.convertToUtc(
                                                      checkOutController.text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                              qrCodeScanTime =
                                                  CustomWidgets.convertToUtc(
                                                      checkOutController.text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                            } else if (selectedField ==
                                                'mealBreakOut') {
                                              requestData["mealBreak"] =
                                                  CustomWidgets.convertToUtc(
                                                      mealBreakOutController
                                                          .text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                              requestData[
                                                      "contractor_firstBreak"] =
                                                  CustomWidgets.convertToUtc(
                                                      mealBreakOutController
                                                          .text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                              qrCodeScanTime =
                                                  CustomWidgets.convertToUtc(
                                                      mealBreakOutController
                                                          .text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                            } else if (selectedField ==
                                                'mealBreakIn') {
                                              requestData["mealBreakIn"] =
                                                  CustomWidgets.convertToUtc(
                                                      mealBreakInController
                                                          .text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                              requestData[
                                                      "contractor_afterFirstBreakIn"] =
                                                  CustomWidgets.convertToUtc(
                                                      mealBreakInController
                                                          .text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                              qrCodeScanTime =
                                                  CustomWidgets.convertToUtc(
                                                      mealBreakInController
                                                          .text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                            } else if (selectedField ==
                                                'secondBreakIn') {
                                              requestData["secondBreakIn"] =
                                                  CustomWidgets.convertToUtc(
                                                      secondBreakInController
                                                          .text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                              requestData[
                                                      "contractor_afterSecondBreakIn"] =
                                                  CustomWidgets.convertToUtc(
                                                      secondBreakInController
                                                          .text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                              qrCodeScanTime =
                                                  CustomWidgets.convertToUtc(
                                                      secondBreakInController
                                                          .text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                            } else if (selectedField ==
                                                'secondBreakOut') {
                                              requestData["secondBreakOut"] =
                                                  CustomWidgets.convertToUtc(
                                                      secondBreakOutController
                                                          .text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                              requestData[
                                                      "contractor_secondBreak"] =
                                                  CustomWidgets.convertToUtc(
                                                      secondBreakOutController
                                                          .text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                              qrCodeScanTime =
                                                  CustomWidgets.convertToUtc(
                                                      secondBreakOutController
                                                          .text,
                                                      submitDate,
                                                      scanQrController
                                                              .eventData
                                                              .value
                                                              .eventTimezone ??
                                                          "");
                                            }

                                            // ✅ Call the API with success callback
                                            await scanQrController
                                                .hitUpdateCheckInCheckOut(
                                              {
                                                "positions": [requestData]
                                              },
                                              qrCodeScanTime,
                                              onSuccess: () async {
                                                // ✅ Reset the flag so fields get repopulated with fresh data
                                                setState(() {
                                                  lastPrepopulatedPosition =
                                                      null;
                                                });

                                                // ✅ Navigate back after successful submission
                                                log('✅ Check-in/out submitted successfully, navigating back');
                                                await _handleBackNavigation();
                                              },
                                            );
                                          },
                                          color: pinkColor,
                                          title: "Submit"))
                                ],
                              )
                            ]);
                      })
                    ],
                  ),
                ),
              ),
            ),
          ),
          // floatingActionButton: FloatingActionButton.extended(
          //   onPressed: () {
          //     // Check if event and position are selected
          //     if (scanQrController.eventId.value == null ||
          //         scanQrController.eventId.value.isEmpty) {
          //       CustomWidgets.errorSnackBar(
          //           content: "Please scan a valid QR code first");
          //       return;
          //     }

          //     // Determine position ID
          //     String? positionId;
          //     final eventData = scanQrController.eventData.value;

          //     if (selectedDate != null) {
          //       final List<PositionModel> filteredPositions =
          //           (eventData.positions ?? []).where((item) {
          //         if (item.startDate == null) return false;
          //         try {
          //           final itemDate = DateTime.parse(item.startDate!);
          //           final normalizedItemDate =
          //               DateFormat('yyyy-MM-dd').format(itemDate);
          //           return normalizedItemDate == selectedDate;
          //         } catch (e) {
          //           return false;
          //         }
          //       }).toList();

          //       if (filteredPositions.length == 1) {
          //         positionId = filteredPositions[0].id;
          //       } else if (filteredPositions.length > 1 &&
          //           selectedPosition != null) {
          //         positionId = selectedPosition;
          //       }
          //     }

          //     if (positionId == null || positionId.isEmpty) {
          //       CustomWidgets.errorSnackBar(
          //           content: "Please select a position before uploading media");
          //       return;
          //     }

          //     // Set the required values in scheduleController
          //     scheduleController.eventId.value = scanQrController.eventId.value;
          //     scheduleController.positionId.value = positionId;

          //     // Show upload dialog
          //     UploadMediaDialog.show(
          //       context,
          //       onUpload: (files, caption, date, time) {
          //         Get.back();
          //         scheduleController.uploadPositionMedia(
          //           files: files,
          //           caption: caption,
          //           date: date,
          //           time: time,
          //         );
          //       },
          //     );
          //   },
          //   backgroundColor: pinkColor,
          //   label: Row(
          //     children: [
          //       const Icon(Icons.cloud_upload_outlined, color: whiteColor),
          //       SizedBox(width: 1.w),
          //       const CustomText(
          //         text: "Add Media",
          //         textColor: whiteColor,
          //         fontWeight: FontWeight.w500,
          //         textSize: 12,
          //       ),
          //     ],
          //   ),
          // ),
        ));
  }

  void _clearAllControllers() {
    checkInController.clear();
    checkOutController.clear();
    mealBreakInController.clear();
    mealBreakOutController.clear();
    secondBreakInController.clear();
    secondBreakOutController.clear();
    filledFields.clear();
    firstBreakDuration = null;
    secondBreakDuration = null;
  }

  /// Calculates the duration between two time strings in "hh:mm a" format.
  /// Returns a formatted string like "30 min" or "1 hr 15 min", or null if
  /// either time is empty / cannot be parsed.
  String? _calculateBreakDuration(String startTime, String endTime) {
    if (startTime.isEmpty || endTime.isEmpty) return null;
    try {
      final format = DateFormat("hh:mm a");
      final start = format.parse(startTime);
      final end = format.parse(endTime);
      int diffMinutes = end.difference(start).inMinutes;
      // Handle overnight wrap-around (e.g. start 11:50 PM, end 12:10 AM)
      if (diffMinutes < 0) diffMinutes += 24 * 60;
      if (diffMinutes == 0) return "0 min";
      final hours = diffMinutes ~/ 60;
      final minutes = diffMinutes % 60;
      if (hours == 0) return "$minutes min";
      if (minutes == 0) return "$hours hr";
      return "$hours hr $minutes min";
    } catch (_) {
      return null;
    }
  }

  void _prepopulateFields(PositionModel position) {
    _clearAllControllers();
    disabledFields.clear();

    // Check In
    if (position.contractorActualStart != null &&
        position.contractorActualStart!.isNotEmpty) {
      checkInController.text = CustomWidgets.utcToTimezone(
        position.contractorActualStart ?? "",
        scanQrController.eventData.value.eventTimezone ?? "",
        // TimezoneConstants.getCurrentTimezone()
      );
      disabledFields.add('checkIn');
    }

    // Check Out
    if (position.contractorActualEnd != null &&
        position.contractorActualEnd!.isNotEmpty) {
      checkOutController.text = CustomWidgets.utcToTimezone(
        position.contractorActualEnd ?? "",
        scanQrController.eventData.value.eventTimezone ?? "",
        // TimezoneConstants.getCurrentTimezone()
      );
      disabledFields.add('checkOut');
    }

    // 1st Break Start (mealBreakOut corresponds to firstBreak)
    if (position.contractorFirstBreak != null &&
        position.contractorFirstBreak!.isNotEmpty) {
      mealBreakOutController.text = CustomWidgets.utcToTimezone(
        position.contractorFirstBreak ?? "",
        scanQrController.eventData.value.eventTimezone ?? "",
        // TimezoneConstants.getCurrentTimezone()
      );
      disabledFields.add('mealBreakOut');
    }

    // 1st Break End (mealBreakIn corresponds to afterFirstBreakIn)
    if (position.contractorAfterFirstBreakIn != null &&
        position.contractorAfterFirstBreakIn!.isNotEmpty) {
      mealBreakInController.text = CustomWidgets.utcToTimezone(
        position.contractorAfterFirstBreakIn ?? "",
        scanQrController.eventData.value.eventTimezone ?? "",
        // TimezoneConstants.getCurrentTimezone()
      );
      disabledFields.add('mealBreakIn');
    }

    // 2nd Break Start (secondBreakOut corresponds to secondBreak)
    if (position.contractorSecondBreak != null &&
        position.contractorSecondBreak!.isNotEmpty) {
      secondBreakOutController.text = CustomWidgets.utcToTimezone(
        position.contractorSecondBreak ?? "",
        scanQrController.eventData.value.eventTimezone ?? "",
        // TimezoneConstants.getCurrentTimezone()
      );
      disabledFields.add('secondBreakOut');
    }

    // 2nd Break End (secondBreakIn corresponds to afterSecondBreakIn)
    if (position.contractorAfterSecondBreakIn != null &&
        position.contractorAfterSecondBreakIn!.isNotEmpty) {
      secondBreakInController.text = CustomWidgets.utcToTimezone(
        position.contractorAfterSecondBreakIn!,
        scanQrController.eventData.value.eventTimezone ?? "",
        // TimezoneConstants.getCurrentTimezone()
      );
      disabledFields.add('secondBreakIn');
    }

    // Recalculate break durations after all fields are populated
    // so the duration labels show immediately when data is loaded from the server
    _recalculateBreakDurations();
  }

  Widget _buildTimeField(String label, TextEditingController controller,
      Color color, String fieldKey) {
    final bool isFieldDisabled = disabledFields.contains(fieldKey);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Radio<String>(
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              fillColor: WidgetStatePropertyAll(
                  isFieldDisabled ? Colors.grey : whiteColor),
              value: fieldKey,
              groupValue: selectedField,
              onChanged: isFieldDisabled
                  ? null
                  : (String? value) {
                      setState(() {
                        // Clear previously selected field's text
                        if (selectedField != null) {
                          _clearPreviousField(selectedField!);
                        }
                        selectedField = value;
                      });

                      if (value != null) {
                        controller.text = qrCodeScanTime;
                        filledFields.add(fieldKey);
                        // Recalculate break durations immediately when
                        // a radio is selected and the time value is set
                        setState(() {
                          _recalculateBreakDurations();
                        });
                      }
                    },
            ),
            Expanded(
              child: CustomText(
                text: label,
                textSize: 10,
                textColor: isFieldDisabled ? Colors.grey : color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        CustomTextField(
          controller: controller,
          hintText: 'hh:mm aa',
          borderColor: isFieldDisabled ? Colors.grey : pinkColor,
          maxLines: 1,
          readOnly: true,
          // Update this line to check both conditions
          enabled: !isFieldDisabled &&
              selectedField == fieldKey &&
              !filledFields.contains(fieldKey),
          onTap: () {
            // Update this condition too
            if (!isFieldDisabled &&
                selectedField == fieldKey &&
                !filledFields.contains(fieldKey)) {
              _selectTime(context, controller);
            }
            return null;
          },
        ),
      ],
    );
  }

  void _clearPreviousField(String field) {
    // Don't clear disabled fields
    if (disabledFields.contains(field)) {
      return;
    }

    filledFields.remove(field); // Add this line

    switch (field) {
      case 'checkIn':
        checkInController.clear();
        break;
      case 'checkOut':
        checkOutController.clear();
        break;
      case 'mealBreakIn':
        mealBreakInController.clear();
        break;
      case 'mealBreakOut':
        mealBreakOutController.clear();
        break;
      case 'secondBreakIn':
        secondBreakInController.clear();
        break;
      case 'secondBreakOut':
        secondBreakOutController.clear();
        break;
    }
  }

  Future<void> _selectTime(
      BuildContext context, TextEditingController? timeController,
      {bool isFromQrTime = false}) async {
    TimeOfDay? pickedTime = await showIntervalTimePicker(
      // interval: 30,
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime != null) {
      final now = DateTime.now();
      final dt = DateTime(
          now.year, now.month, now.day, pickedTime.hour, pickedTime.minute);
      final format = DateFormat("hh:mm a");

      setState(() {
        if (isFromQrTime) {
          qrCodeScanTime = format.format(dt);
        } else if (timeController != null) {
          timeController.text = format.format(dt);

          // Recalculate break durations whenever a time is picked
          _recalculateBreakDurations();
        }
      });
    }
  }

  void _recalculateBreakDurations() {
    // 1st break
    if (mealBreakOutController.text.isNotEmpty &&
        mealBreakInController.text.isNotEmpty) {
      firstBreakDuration = _calculateBreakDuration(
          mealBreakOutController.text, mealBreakInController.text);
    } else {
      firstBreakDuration = null;
    }
    // 2nd break
    if (secondBreakOutController.text.isNotEmpty &&
        secondBreakInController.text.isNotEmpty) {
      secondBreakDuration = _calculateBreakDuration(
          secondBreakOutController.text, secondBreakInController.text);
    } else {
      secondBreakDuration = null;
    }
  }

  Future<void> updateUserProfile() async {
    try {
      final userModel = Get.find<Storage>().restoreUserData();
      String url;

      if ((userModel.userRole ?? "") == "FreelanceEC") {
        url = ApiUrls.getUserProfileFreelanceEc;
      } else {
        url = ApiUrls.getUserProfile;
      }

      final value = await DioClient().get(url);

      if (value != null && value.statusCode == 200) {
        final storage = Get.find<Storage>();
        final existingUser = storage.restoreUserData();
        final newUser = UserModel.fromJson(value.data['data']);

        // Update storage
        final mergedUser = existingUser.copyWithNonNull(newUser);
        storage.storeUserData(mergedUser);

        // Use Get.put() to ensure controller exists
        final onboardingController = Get.put(OnboardingController());
        onboardingController.userModel.value = mergedUser;

        // Fetch contractor details if user is a contractor
        if ((mergedUser.userRole ?? "") == "contractor") {
          await fetchContractorDetail();
        }

        log("✅ User profile updated successfully in ScanQrDetailScreen");
      }
    } catch (e) {
      log("❌ Error updating user profile in ScanQrDetailScreen: $e");
    }
  }

// Add this method
  Future<void> fetchContractorDetail() async {
    try {
      final storage = Get.find<Storage>();
      final userModel = storage.restoreUserData();

      final value =
          await DioClient().get("${ApiUrls.getContractor}/${userModel.id}");

      if (value != null) {
        var response = SingleResponse<UserModel>.fromJson(
          value.data,
          (json) => UserModel.fromJson(json),
        );

        if (response.success ?? false) {
          final updatedUser = response.data ?? UserModel();

          // Update storage
          storage.storeUserData(updatedUser);

          // Update OnboardingController
          final onboardingController = Get.put(OnboardingController());
          onboardingController.userModel.value = updatedUser;

          log("✅ Contractor details fetched successfully");
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    } catch (e) {
      log("❌ Error fetching contractor details: $e");
    }
  }
}
