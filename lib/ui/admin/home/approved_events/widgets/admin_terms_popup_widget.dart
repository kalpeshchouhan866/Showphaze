import 'dart:developer';
import 'dart:async'; // Add this import

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/utils.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';

import 'package:sizer/sizer.dart';

import '../../../../../network/client/api_url.dart';
import '../../../../../network/client/dio_client.dart';
import '../../../../../utils/calculator.dart';
import '../controller/admin_approved_event_and_positions_controller.dart';

class AdminTermsPopupWidget {
  static void showSessionTermsDialog(
      PositionsDetails position, String eventId, num? estimateAppliedRate,
      {Terms? terms,
      bool hideHalfDayRow = false,
      Function(int? halfDayHours, int? fullDayHours, int? overTimeHours)?
          onTermsChanged,
      VoidCallback? onValueChanged}) {
    final isCalifornia = position.isCaliforniaPositionDailyRate ?? false;

    final AdminApprovedEventController controller =
        Get.find<AdminApprovedEventController>();
    print("Position Terms: ${position.positionTerms?.fullDayHours}");
    controller.isHourlyRate.value =
        (position.positionTerms?.clientHourlyRate ?? false) ||
            (position.positionTerms?.contractorHourlyRate ?? false);
    controller.isHalfDay.value =
        (position.positionTerms?.clientHalfDayInc ?? false) ||
            (position.positionTerms?.contractorHalfDayInc ?? false);

    final TextEditingController halfDayController = TextEditingController(
        text: position.positionTerms?.halfDayHours?.toString() ?? '5');
    final TextEditingController fullDayController = TextEditingController(
        text: position.positionTerms?.fullDayHours?.toString() ??
            (isCalifornia ? '8' : '10'));
    final TextEditingController overTimeController = TextEditingController(
        text: position.positionTerms?.overTimeHours?.toString() ??
            (isCalifornia ? '4' : '2'));

    // Add these variables for debouncing and loading states
    Timer? debounceTimer;
    final RxBool isHalfDayLoading = false.obs;
    final RxBool isFullDayLoading = false.obs;
    final RxBool isOverTimeLoading = false.obs;

    // Track original values to detect changes
    final originalHalfDay = position.positionTerms?.halfDayHours;
    final originalFullDay = position.positionTerms?.fullDayHours;
    final originalOverTime = position.positionTerms?.overTimeHours;

    // Updated function to handle debounced API calls
    void updateTermsIfChanged({
      bool isHalfDay = false,
      bool isFullDay = false,
      bool isOverTime = false,
    }) {
      // Cancel any existing timer
      debounceTimer?.cancel();

      // Set loading state for the specific field
      if (isHalfDay) isHalfDayLoading.value = true;
      if (isFullDay) isFullDayLoading.value = true;
      if (isOverTime) isOverTimeLoading.value = true;

      // Start a new timer
      debounceTimer = Timer(const Duration(milliseconds: 800), () async {
        bool hasChanges = false;

        if (halfDayController.text.isNotEmpty) {
          final newValue = int.tryParse(halfDayController.text);
          if (newValue != originalHalfDay) {
            position.positionTerms?.halfDayHours = newValue;
            hasChanges = true;
          }
        }

        if (fullDayController.text.isNotEmpty) {
          final newValue = int.tryParse(fullDayController.text);
          if (newValue != originalFullDay) {
            position.positionTerms?.fullDayHours = newValue;
            hasChanges = true;
          }
        }

        if (overTimeController.text.isNotEmpty) {
          final newValue = int.tryParse(overTimeController.text);
          if (newValue != originalOverTime) {
            position.positionTerms?.overTimeHours = newValue;
            hasChanges = true;
          }
        }

        if (hasChanges) {
          await _updatePositionTermsApi(position, eventId, isLoading: false);

          if (onTermsChanged != null) {
            onTermsChanged(
              halfDayController.text.isNotEmpty
                  ? int.tryParse(halfDayController.text)
                  : null,
              fullDayController.text.isNotEmpty
                  ? int.tryParse(fullDayController.text)
                  : null,
              overTimeController.text.isNotEmpty
                  ? int.tryParse(overTimeController.text)
                  : null,
            );
          }

          if (onValueChanged != null) {
            onValueChanged();
          }
        }

        // Reset loading states
        isHalfDayLoading.value = false;
        isFullDayLoading.value = false;
        isOverTimeLoading.value = false;
      });
    }

    showDialog(
      context: Get.context!,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: pinkColor),
        ),
        child: Obx(
          () => Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const CustomText(
                      text: "Terms:",
                      textSize: 12,
                      textColor: pinkColor,
                    ),
                    SizedBox(
                      width: 1.w,
                    ),
                    InkWell(
                      onTapDown: (details) {
                        showMenu(
                            context: Get.context!,
                            position: RelativeRect.fromLTRB(
                                details.globalPosition.dx,
                                details.globalPosition.dy,
                                details.globalPosition.dx,
                                details.globalPosition.dy),
                            color: blackColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(color: pinkColor),
                            ),
                            items: [
                              const PopupMenuItem(
                                enabled: false,
                                child: CustomText(
                                  text: "Terms For:",
                                  textSize: 11,
                                  textColor: whiteColor,
                                ),
                              ),
                              PopupMenuItem(
                                enabled: false,
                                child: buildHeadingAndSwitchField(
                                    heading: "Client:",
                                    value: position
                                            .positionTerms?.termsForClient ??
                                        false,
                                    headingLeft: true,
                                    onChanged: (value) async {
                                      Get.back();
                                      position.positionTerms?.termsForClient =
                                          value;

                                      await _updatePositionTermsApi(
                                          position, eventId,
                                          isLoading: false);
                                      if (onTermsChanged != null) {
                                        onTermsChanged(
                                          halfDayController.text.isNotEmpty
                                              ? int.tryParse(
                                                  halfDayController.text)
                                              : null,
                                          fullDayController.text.isNotEmpty
                                              ? int.tryParse(
                                                  fullDayController.text)
                                              : null,
                                          overTimeController.text.isNotEmpty
                                              ? int.tryParse(
                                                  overTimeController.text)
                                              : null,
                                        );
                                      }
                                      // Call value changed callback
                                      if (onValueChanged != null) {
                                        onValueChanged();
                                      }
                                    }),
                              ),
                              PopupMenuItem(
                                enabled: false,
                                child: buildHeadingAndSwitchField(
                                    heading: "Contractor:",
                                    value: position.positionTerms
                                            ?.termsForContractor ??
                                        false,
                                    headingLeft: true,
                                    disabled:
                                        terms?.californiaContractorPO_SOW ??
                                            false,
                                    onChanged: (value) async {
                                      Get.back();

                                      position.positionTerms
                                          ?.termsForContractor = value;
                                      await _updatePositionTermsApi(
                                          position, eventId,
                                          isLoading: false);
                                      if (onTermsChanged != null) {
                                        onTermsChanged(
                                          halfDayController.text.isNotEmpty
                                              ? int.tryParse(
                                                  halfDayController.text)
                                              : null,
                                          fullDayController.text.isNotEmpty
                                              ? int.tryParse(
                                                  fullDayController.text)
                                              : null,
                                          overTimeController.text.isNotEmpty
                                              ? int.tryParse(
                                                  overTimeController.text)
                                              : null,
                                        );
                                      }
                                      // Call value changed callback
                                      if (onValueChanged != null) {
                                        onValueChanged();
                                      }
                                    }),
                              ),
                            ]);
                      },
                      child: const Icon(
                        Icons.info,
                        color: whiteColor,
                      ),
                    )
                  ],
                ),
                Visibility(
                  visible: (position.isHalfdayHours?.value ?? false) ||
                      (position.positionTerms?.clientHourlyRate ?? false),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 2.h,
                      ),
                      Row(
                        children: [
                          const CustomText(
                            text: "Client:",
                            textSize: 12,
                            textColor: pinkColor,
                          ),
                          if (position.isHalfdayHours?.value ?? false)
                            const CustomText(
                              text: "HD",
                              textSize: 12,
                              textColor: whiteColor,
                            ),
                          if ((position.isHalfdayHours?.value ?? false) &&
                              (position.positionTerms?.clientHourlyRate ??
                                  false))
                            const CustomText(
                              text: ", ",
                              textSize: 12,
                              textColor: whiteColor,
                            ),
                          if (position.positionTerms?.clientHourlyRate ?? false)
                            const CustomText(
                              text: "HR",
                              textSize: 12,
                              textColor: whiteColor,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Visibility(
                  visible:
                      (position.positionTerms?.contractorHalfDayInc ?? false) ||
                          controller.isHourlyRate.value,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 2.h,
                      ),
                      Row(
                        children: [
                          const CustomText(
                            text: "Contractor:",
                            textSize: 12,
                            textColor: pinkColor,
                          ),
                          if (position.positionTerms?.contractorHalfDayInc ??
                              false)
                            const CustomText(
                              text: "HD",
                              textSize: 12,
                              textColor: whiteColor,
                            ),
                          if ((position.positionTerms?.contractorHalfDayInc ??
                                  false) &&
                              (position.positionTerms?.contractorHourlyRate ??
                                  controller.isHourlyRate.value))
                            const CustomText(
                              text: ", ",
                              textSize: 12,
                              textColor: whiteColor,
                            ),
                          if (position.positionTerms?.contractorHourlyRate ??
                              controller.isHourlyRate.value)
                            const CustomText(
                              text: "HR",
                              textSize: 12,
                              textColor: whiteColor,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 2.h,
                ),
                buildHeadingAndInputField(
                    heading: "Half day hours:",
                    suffix: "Hours",
                    controller: halfDayController,
                    isLoading: isHalfDayLoading,
                    onChanged: () => updateTermsIfChanged(isHalfDay: true),
                    onSubmitted: (_) => updateTermsIfChanged(isHalfDay: true),
                    onFocusChanged: (hasFocus) {
                      if (!hasFocus) updateTermsIfChanged(isHalfDay: true);
                    }),
                SizedBox(
                  height: 1.h,
                ),
                buildHeadingAndInputField(
                    heading: "Full day hours:",
                    suffix: "Hours",
                    controller: fullDayController,
                    isLoading: isFullDayLoading,
                    onChanged: () => updateTermsIfChanged(isFullDay: true),
                    onSubmitted: (_) => updateTermsIfChanged(isFullDay: true),
                    onFocusChanged: (hasFocus) {
                      if (!hasFocus) updateTermsIfChanged(isFullDay: true);
                    }),
                SizedBox(
                  height: 1.h,
                ),
                buildHeadingAndInputField(
                    heading: "Over time hours:",
                    suffix: "Hours",
                    controller: overTimeController,
                    isLoading: isOverTimeLoading,
                    onChanged: () => updateTermsIfChanged(isOverTime: true),
                    onSubmitted: (_) => updateTermsIfChanged(isOverTime: true),
                    onFocusChanged: (hasFocus) {
                      if (!hasFocus) updateTermsIfChanged(isOverTime: true);
                    }),
                SizedBox(
                  height: 1.h,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Expanded(
                      flex: 4,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: CustomText(
                          text: "Hourly Rate:",
                          textSize: 11,
                          textColor: whiteColor,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    Expanded(
                      flex: 6,
                      child: Row(
                        children: [
                          CustomSwitch(
                            isActive: controller.isHourlyRate.value,
                            onChanged: (e) async {
                              if (e) {
                                await _updateHourlyRateSettings(
                                    position, eventId,
                                    contractorRate: true,
                                    onValueChanged: onValueChanged);
                                controller.isHourlyRate.value = e;
                              } else {
                                await _updateHourlyRateSettings(
                                    position, eventId,
                                    clientRate: false,
                                    contractorRate: false,
                                    onValueChanged: onValueChanged);
                                controller.isHourlyRate.value = e;
                              }
                            },
                            height: 2.8.h,
                            width: 12.w,
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          Visibility(
                            visible: controller.isHourlyRate.value,
                            child: InkWell(
                              onTapDown: (details) {
                                showMenu(
                                    context: Get.context!,
                                    position: RelativeRect.fromLTRB(
                                        details.globalPosition.dx,
                                        details.globalPosition.dy,
                                        details.globalPosition.dx,
                                        details.globalPosition.dy),
                                    color: blackColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: const BorderSide(color: pinkColor),
                                    ),
                                    items: [
                                      const PopupMenuItem(
                                        enabled: false,
                                        child: CustomText(
                                          text: "Hourly Rate For:",
                                          textSize: 11,
                                          textColor: whiteColor,
                                        ),
                                      ),
                                      PopupMenuItem(
                                        enabled: false,
                                        child: buildHourlyRateClientSwitch(
                                            position, eventId,
                                            onValueChanged: onValueChanged),
                                      ),
                                      PopupMenuItem(
                                        enabled: false,
                                        child: buildHourlyRateContractorSwitch(
                                            position, eventId,
                                            onValueChanged: onValueChanged),
                                      ),
                                    ]);
                              },
                              child: const Icon(
                                Icons.info,
                                color: whiteColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 1.h,
                ),
                if (!hideHalfDayRow) ...[
                  SizedBox(height: 1.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Expanded(
                        flex: 4,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: CustomText(
                            text: "Half Day:",
                            textSize: 11,
                            textColor: whiteColor,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      Expanded(
                        flex: 6,
                        child: Row(
                          children: [
                            CustomSwitch(
                              isActive: position.isHalfdayHours?.value ?? false,
                              onChanged: (e) async {
                                await updateHalfDayFromExternal(
                                  position,
                                  eventId,
                                  e,
                                  false,
                                  estimateAppliedRate,
                                );
                                await handleMainHalfDaySwitch(
                                    position, eventId, e,
                                    onValueChanged: onValueChanged);
                                controller.isHalfDay.value = e;
                              },
                              height: 2.8.h,
                              width: 12.w,
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            Visibility(
                              visible:
                                  (position.positionTerms?.clientHalfDayInc ??
                                          false) ||
                                      (position.positionTerms
                                              ?.contractorHalfDayInc ??
                                          false),
                              child: InkWell(
                                onTapDown: (details) {
                                  showMenu(
                                      context: Get.context!,
                                      position: RelativeRect.fromLTRB(
                                          details.globalPosition.dx,
                                          details.globalPosition.dy,
                                          details.globalPosition.dx,
                                          details.globalPosition.dy),
                                      color: blackColor,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        side:
                                            const BorderSide(color: pinkColor),
                                      ),
                                      items: [
                                        const PopupMenuItem(
                                          enabled: false,
                                          child: CustomText(
                                            text: "Half Day For:",
                                            textSize: 11,
                                            textColor: whiteColor,
                                          ),
                                        ),
                                        PopupMenuItem(
                                          enabled: false,
                                          child: buildHalfDayClientSwitch(
                                              position, eventId,
                                              onValueChanged: onValueChanged),
                                        ),
                                        PopupMenuItem(
                                          enabled: false,
                                          child: buildHalfDayContractorSwitch(
                                              position, eventId,
                                              onValueChanged: onValueChanged),
                                        ),
                                      ]);
                                },
                                child: const Icon(
                                  Icons.info,
                                  color: whiteColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    ).then((_) {
      // Clean up timer when dialog closes
      debounceTimer?.cancel();
    });
  }

  static Widget buildHeadingAndSwitchField(
      {required String heading,
      required bool value,
      bool headingLeft = false,
      bool disabled = false,
      Function(bool)? onChanged}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          flex: 4,
          child: Align(
            alignment:
                headingLeft ? Alignment.centerLeft : Alignment.centerRight,
            child: CustomText(
              text: heading,
              textSize: 11,
              textColor: whiteColor,
            ),
          ),
        ),
        SizedBox(
          width: 2.w,
        ),
        Expanded(
          flex: 6,
          child: Row(
            children: [
              CustomSwitch(
                disabled: disabled,
                isActive: value,
                onChanged: onChanged ?? (e) {},
                height: 2.8.h,
                width: 12.w,
              ),
            ],
          ),
        )
      ],
    );
  }

  static Widget buildHeadingAndInputField({
    required String heading,
    required String suffix,
    required TextEditingController controller,
    RxBool? isLoading,
    VoidCallback? onChanged,
    void Function(String)? onSubmitted,
    void Function(bool)? onFocusChanged,
  }) {
    final FocusNode focusNode = FocusNode();
    if (onFocusChanged != null) {
      focusNode.addListener(() {
        onFocusChanged(focusNode.hasFocus);
      });
    }

    return Row(
      children: [
        Expanded(
          flex: 4,
          child: CustomText(
            text: heading,
            textSize: 11,
            textColor: whiteColor,
          ),
        ),
        Expanded(
          flex: 6,
          child: Obx(
            () => CustomTextField(
              controller: controller,
              maxLines: 1,
              height: 4.h,
              hintText: "0",
              focusNode: focusNode,
              onChanged: (value) {
                if (onChanged != null) {
                  onChanged();
                }
              },
              onSumbit: onSubmitted != null
                  ? (value) {
                      onSubmitted(value ?? '');
                      return null;
                    }
                  : null,
              suffixIcons: Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: (isLoading?.value ?? false)
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(pinkColor),
                        ),
                      )
                    : CustomText(
                        text: suffix,
                        textSize: 10,
                        textColor: whiteColor,
                      ),
              ),
              textInputType: TextInputType.number,
              textInputAction: TextInputAction.next,
            ),
          ),
        ),
      ],
    );
  }

  // Helper methods for hourly rate settings
  static Widget buildHourlyRateClientSwitch(
      PositionsDetails position, String eventId,
      {VoidCallback? onValueChanged}) {
    return buildHeadingAndSwitchField(
      heading: "Client:",
      value: position.positionTerms?.clientHourlyRate ?? false,
      headingLeft: true,
      onChanged: (value) async {
        // Get.back();
        Get.back();
        await _updateHourlyRateSettings(position, eventId,
            clientRate: value, onValueChanged: onValueChanged);
      },
    );
  }

  static Widget buildHourlyRateContractorSwitch(
      PositionsDetails position, String eventId,
      {VoidCallback? onValueChanged}) {
    return buildHeadingAndSwitchField(
      heading: "Contractor:",
      value: position.positionTerms?.contractorHourlyRate ?? false,
      headingLeft: true,
      onChanged: (value) async {
        Get.back();
        await _updateHourlyRateSettings(position, eventId,
            contractorRate: value, onValueChanged: onValueChanged);
      },
    );
  }

  // Helper methods for half day settings
  static Widget buildHalfDayClientSwitch(
      PositionsDetails position, String eventId,
      {VoidCallback? onValueChanged}) {
    return buildHeadingAndSwitchField(
      heading: "Client:",
      value: position.positionTerms?.clientHalfDayInc ?? false,
      headingLeft: true,
      onChanged: (value) async {
        Get.back();
        await _updateHalfDaySettings(position, eventId,
            clientHalfDay: value, onValueChanged: onValueChanged);
      },
    );
  }

  static Widget buildHalfDayContractorSwitch(
      PositionsDetails position, String eventId,
      {VoidCallback? onValueChanged}) {
    return buildHeadingAndSwitchField(
      heading: "Contractor:",
      value: position.positionTerms?.contractorHalfDayInc ?? false,
      headingLeft: true,
      onChanged: (value) async {
        Get.back();
        await _updateHalfDaySettings(position, eventId,
            contractorHalfDay: value, onValueChanged: onValueChanged);
      },
    );
  }

  // Methods to update settings and call APIs
  static Future<void> _updateHourlyRateSettings(
    PositionsDetails position,
    String eventId, {
    bool? clientRate,
    bool? contractorRate,
    VoidCallback? onValueChanged,
  }) async {
    // Initialize positionTerms if null
    position.positionTerms ??= PositionTerms(
      halfDayHours: 5,
      fullDayHours: position.isCaliforniaPositionDailyRate ?? false ? 8 : 10,
      overTimeHours: position.isCaliforniaPositionDailyRate ?? false ? 4 : 2,
      clientHourlyRate: false,
      contractorHourlyRate: false,
      clientHalfDayInc: false,
      contractorHalfDayInc: false,
      termsForClient: false,
      termsForContractor: false,
    );

    // Get the controller
    final AdminApprovedEventController controller =
        Get.find<AdminApprovedEventController>();

    // Update the local state
    if (clientRate != null) {
      position.positionTerms?.clientHourlyRate = clientRate;
    }
    if (contractorRate != null) {
      position.positionTerms?.contractorHourlyRate = contractorRate;
      print(
          "Contractor Hourly Rate changed to: ${position.positionTerms?.contractorHourlyRate}");

      // Trigger CA rate recalculation when contractor hourly rate changes
      // Since we can't directly access the screen state from here,
      // we need to trigger it through the controller or use a different approach

      // Option 1: Store the session ID and event ID in the position or controller
      // and call the recalculation through the controller
      try {
        final adminController =
            Get.find<AdminApprovedEventAndPositionsController>();
        // Get the session ID from the controller or pass it as parameter
        String? sessionId = adminController.sessionId.value;

        if (sessionId != null) {
          // Call a method in the controller to handle CA rate recalculation
          _recalculateCARate(position, eventId, sessionId);
        }
      } catch (e) {
        log("Could not trigger CA rate recalculation: $e");
      }
    }

    // Update main switch if both values are false
    bool clientHourlyRate = position.positionTerms?.clientHourlyRate ?? false;
    bool contractorHourlyRate =
        position.positionTerms?.contractorHourlyRate ?? false;

    if (!clientHourlyRate && !contractorHourlyRate) {
      controller.isHourlyRate.value = false;
    } else {
      controller.isHourlyRate.value = true;
    }

    // Call API to update position terms
    await _updatePositionTermsApi(position, eventId, isLoading: false);

    // Call value changed callback
    if (onValueChanged != null) {
      onValueChanged();
    }
  }

  static void _recalculateCARate(
      PositionsDetails position, String eventId, String sessionId) async {
    try {
      // Calculate time difference
      double timeDiff = 0;
      if (position.timeIn != null &&
          position.timeOut != null &&
          position.timeIn != "TBD" &&
          position.timeOut != "TBD") {
        final adminController =
            Get.find<AdminApprovedEventAndPositionsController>();
        String eventTimezone = adminController
                .newRequestDetailModel.value.eventData?.eventTimeZone ??
            "UTC";

        final timeDiffData = Calculator.calculateTimeDiffNew(
            position.timeIn!, position.timeOut!, position.selectOption ?? "",
            isHalfday: position.isHalfdayHours?.value ?? false,
            terms:
                adminController.newRequestDetailModel.value.eventData?.terms);
        timeDiff = timeDiffData['timeDiff'] ?? 0;
      } else if (position.numberOfHours != null) {
        timeDiff = position.numberOfHours!.toDouble();
      }

      final adminController =
          Get.find<AdminApprovedEventAndPositionsController>();

      double? appliedContractorRate =
          position.updatedContractorRate?.toDouble() ??
              position.contractorRate?.toDouble();

      // Calculate CA rate with all conditions
      double? calculatedCARate;
      if (appliedContractorRate != null) {
        bool condition2ContractorHalfDay =
            position.positionTerms?.contractorHalfDayInc ?? false;
        bool condition3TimeDiffLessThanOrEqual5 = timeDiff <= 5;
        bool condition1ContractorHourlyRate =
            position.positionTerms?.contractorHourlyRate ?? false;
        bool isFullDay = position.isFullDay ?? false;

        // if (contractorHalfDayOn ||
        //     timeDiffLessThanOrEqual5 ||
        //     contractorHourlyRateOn) {
        //   calculatedCARate = appliedContractorRate;
        // } else {
        //   calculatedCARate = (appliedContractorRate * 10) / 11;
        // }
        if (condition3TimeDiffLessThanOrEqual5) {
          // For <= 5 hours case
          if (isFullDay &&
              !condition1ContractorHourlyRate &&
              !condition2ContractorHalfDay) {
            // Default full day is true and hourly/half-day are disabled
            calculatedCARate =
                (appliedContractorRate * 10) / 11; // California rate
          } else {
            // Others: contractor rate == California rate
            calculatedCARate = appliedContractorRate;
          }
        } else {
          // For > 5 hours case
          if (condition1ContractorHourlyRate ||
              condition2ContractorHalfDay ||
              condition3TimeDiffLessThanOrEqual5) {
            calculatedCARate = appliedContractorRate;
          } else {
            calculatedCARate = (appliedContractorRate * 10) / 11;
          }
        }

        // Update CA rate via API
        if (calculatedCARate != null) {
          var updateRatePayload = {
            "fieldsToUpdate": [
              {
                "id": position.sId,
                "sessionId": sessionId,
                "californiaContractorRate":
                    double.parse(calculatedCARate.toStringAsFixed(2))
              }
            ]
          };

          await DioClient().put(
              "${ApiUrls.updateRateForMulPositions}?eventId=$eventId",
              updateRatePayload);

          // Update local value
          position.californiaContractorRate =
              double.parse(calculatedCARate.toStringAsFixed(2));

          // Refresh UI
          adminController.filteredSessionPositions.refresh();
        }
      }
    } catch (e) {
      log("Error recalculating CA rate: $e");
    }
  }

  static Future<void> _updateHalfDaySettings(
    PositionsDetails position,
    String eventId, {
    bool? clientHalfDay,
    bool? contractorHalfDay,
    VoidCallback? onValueChanged,
  }) async {
    // Initialize positionTerms if null
    position.positionTerms ??= PositionTerms(
      halfDayHours: 5,
      fullDayHours: position.isCaliforniaPositionDailyRate ?? false ? 8 : 10,
      overTimeHours: position.isCaliforniaPositionDailyRate ?? false ? 4 : 2,
      clientHourlyRate: false,
      contractorHourlyRate: false,
      clientHalfDayInc: false,
      contractorHalfDayInc: false,
      termsForClient: false,
      termsForContractor: false,
    );

    // Get the controller
    final AdminApprovedEventController controller =
        Get.find<AdminApprovedEventController>();

    // Update the local state
    if (clientHalfDay != null) {
      position.positionTerms?.clientHalfDayInc = clientHalfDay;
    }
    if (contractorHalfDay != null) {
      position.positionTerms?.contractorHalfDayInc = contractorHalfDay;
    }

    // Update main switch if both values are false
    bool clientHalfDayInc = position.positionTerms?.clientHalfDayInc ?? false;
    bool contractorHalfDayInc =
        position.positionTerms?.contractorHalfDayInc ?? false;

    if (!clientHalfDayInc && !contractorHalfDayInc) {
      controller.isHalfDay.value = false;
    } else {
      controller.isHalfDay.value = true;
    }

    // Call API to update position terms - for the popup switches
    await _updatePositionTermsApi(position, eventId, isLoading: false);

    // Call value changed callback
    if (onValueChanged != null) {
      onValueChanged();
    }
  }

  // For external calls to update half day hours (from outside the popup)
  static Future<void> updateHalfDayFromExternal(
    PositionsDetails position,
    String eventId,
    bool isHalfDay,
    bool isManualOverride,
    num? estimateAppliedRate,
  ) async {
    final AdminApprovedEventController controller =
        Get.find<AdminApprovedEventController>();

    // Create payload for updateHalfDayHours API
    final Map<String, dynamic> payload = {
      "ids": [
        {
          "id": position.sId ?? '',
          "isHalfdayHours": isHalfDay,
          "isHalfDayManualOverride": isManualOverride,
          "estimateAppliedRate":
              estimateAppliedRate ?? position.estimateAppliedRate
        }
      ]
    };

    // Call the API
    await controller.updateHalfDayHours(
        eventId: eventId,
        payload: payload,
        updateLocalDataOnly: true,
        updatedPosition: position);
  }

  // API calls
  static Future<void> _updatePositionTermsApi(
      PositionsDetails position, String eventId,
      {bool isLoading = true}) async {
    try {
      final payload = {
        "positionIds": [
          {
            "id": position.sId ?? '',
            "positionTerms": {
              "halfDayHours": position.positionTerms?.halfDayHours ?? 5,
              "fullDayHours": position.positionTerms?.fullDayHours ?? 10,
              "overTimeHours": position.positionTerms?.overTimeHours ?? 2,
              "contractorHourlyRate":
                  position.positionTerms?.contractorHourlyRate ?? false,
              "clientHourlyRate":
                  position.positionTerms?.clientHourlyRate ?? false,
              "clientHalfDayInc":
                  position.positionTerms?.clientHalfDayInc ?? false,
              "contractorHalfDayInc":
                  position.positionTerms?.contractorHalfDayInc ?? false,
              "termsForContractor":
                  position.positionTerms?.termsForContractor ?? true,
              "termsForClient": position.positionTerms?.termsForClient ?? true,
            }
          }
        ]
      };

      final AdminApprovedEventController controller =
          Get.find<AdminApprovedEventController>();

      final response = await controller.updatePositionTerms(
          eventId: eventId,
          termsMap: payload,
          updateLocalDataOnly: true,
          updatedPosition: position,
          isLoading: isLoading);
      if (response != null) {
        final updatedValue = response['updatedEventTerms'];
        position.positionTerms ??= PositionTerms(
            halfDayHours: updatedValue['halfDayHours'],
            fullDayHours: updatedValue['fullDayHours'],
            overTimeHours: updatedValue['overTimeHours'],
            clientHourlyRate: updatedValue['clientHourlyRate'],
            contractorHourlyRate: updatedValue['contractorHourlyRate'],
            clientHalfDayInc: updatedValue['clientHalfDayInc'],
            contractorHalfDayInc: updatedValue['contractorHalfDayInc'],
            termsForClient: updatedValue['termsForClient'],
            termsForContractor: updatedValue['termsForContractor']);
      }
    } catch (e) {
      log("Error updating position terms: $e");
    }
  }

  // Handle the main half day switch in the popup dialog
  static Future<void> handleMainHalfDaySwitch(
      PositionsDetails position, String eventId, bool value,
      {VoidCallback? onValueChanged}) async {
    // Initialize positionTerms if null
    position.positionTerms ??= PositionTerms(
      halfDayHours: 5,
      fullDayHours: position.isCaliforniaPositionDailyRate ?? false ? 8 : 10,
      overTimeHours: position.isCaliforniaPositionDailyRate ?? false ? 4 : 2,
      clientHourlyRate: false,
      contractorHourlyRate: false,
      clientHalfDayInc: false,
      contractorHalfDayInc: false,
      termsForClient: false,
      termsForContractor: false,
    );

    // Update local values
    if (value) {
      // Enable half day for client by default when the main switch is turned on
      position.positionTerms?.clientHalfDayInc = true;
    } else {
      // Disable both client and contractor half day when the main switch is turned off
      position.positionTerms?.clientHalfDayInc = false;
      position.positionTerms?.contractorHalfDayInc = false;
    }

    // Use the updatePositionTerms API for the main half day switch toggle
    await _updatePositionTermsApi(position, eventId, isLoading: false);

    // Call value changed callback
    if (onValueChanged != null) {
      onValueChanged();
    }
  }
}
