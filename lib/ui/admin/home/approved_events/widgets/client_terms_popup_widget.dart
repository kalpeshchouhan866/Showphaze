import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';

import '../../../../client_side/home/controller/client_config_controller.dart';
import '../../../../client_side/home/controller/client_estimate_controller.dart';

class ClientTermsPopupWidget {
  static void showSessionTermsDialog(
      dynamic position, String eventId, num? estimateAppliedRate,
      {Terms? terms,
      bool hideHalfDayRow = false,
      bool isReadOnly = false,
      Function(int? halfDayHours, int? fullDayHours, int? overTimeHours)?
          onTermsChanged}) {
    final clientConfigController = Get.put(ClientConfigController());
    final clientEstimateController = Get.put(ClientEstimateController());

    print("Position Terms: ${position.positionTerms?.fullDayHours}");
    bool showTerms = position.positionTerms?.termsForClient ?? false;

    final estimate =
        clientConfigController.getSubmittedLatestConfigEstimate.isNotEmpty
            ? clientConfigController
                .getSubmittedLatestConfigEstimate[
                    clientEstimateController.selectedConfigIndex.value]
                .estimate
            : null;

    // Get values
    int? halfDayHours = position.positionTerms?.halfDayHours;
    int? fullDayHours = position.positionTerms?.fullDayHours;
    int? overTimeHours = position.positionTerms?.overTimeHours;

    // Check if all values are default (5, 10, 2)
    bool areDefaultValues = (halfDayHours == 5 || halfDayHours == null) &&
        (fullDayHours == 10 || fullDayHours == null) &&
        (overTimeHours == 2 || overTimeHours == null);

    // Get position-specific settings
    bool isPositionHourlyRate = position.positionTerms?.clientHourlyRate ??
        estimate?.terms?.clientHourlyRate ??
        false;
    bool isPositionHalfDay = (position.isHalfdayHours?.value ?? false)
        ? (position.positionTerms?.clientHalfDayInc ??
            estimate?.terms?.clientHalfDayInc ??
            false)
        : false;

    // Get global settings from terms
    bool isGlobalHourlyRate = estimate?.terms?.clientHourlyRate ?? false;
    bool isGlobalHalfDay = estimate?.terms?.clientHalfDayInc ?? false;

    // Determine visibility based on logic
    bool showHourlyRateToggle = isGlobalHourlyRate || isPositionHourlyRate;
    bool showHalfDayToggle = isGlobalHalfDay || isPositionHalfDay;

    final TextEditingController halfDayController = TextEditingController(
        text: halfDayHours?.toString() ?? '5');
    final TextEditingController fullDayController = TextEditingController(
        text: fullDayHours?.toString() ?? '10');
    final TextEditingController overTimeController = TextEditingController(
        text: overTimeHours?.toString() ?? '2');

    showDialog(
      context: Get.context!,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: pinkColor),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 90.w, // Reduced width to 70% of screen width
          ),
          child: IntrinsicWidth(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Row(
                    children: [
                      CustomText(
                        text: "Terms:",
                        textSize: 12,
                        textColor: pinkColor,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  // Only show hour fields if values are NOT default
                  if (!areDefaultValues && showTerms) ...[
                    buildHeadingAndInputField(
                        heading: "Half day hours:",
                        suffix: "Hours",
                        controller: halfDayController,
                        isReadOnly: true),
                    SizedBox(
                      height: 1.h,
                    ),
                    buildHeadingAndInputField(
                        heading: "Full day hours:",
                        suffix: "Hours",
                        controller: fullDayController,
                        isReadOnly: true),
                    SizedBox(
                      height: 1.h,
                    ),
                    buildHeadingAndInputField(
                        heading: "Over time hours:",
                        suffix: "Hours",
                        controller: overTimeController,
                        isReadOnly: true),
                    SizedBox(
                      height: 1.h,
                    ),
                  ],
                  // Show Hourly Rate toggle only if global OR position-specific is ON
                  if (showHourlyRateToggle) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Align(
                          alignment: Alignment.centerRight,
                          child: CustomText(
                            text: "Hourly Rate:",
                            textSize: 11,
                            textColor: whiteColor,
                          ),
                        ),
                        SizedBox(
                          width: 3.w,
                        ),
                        CustomSwitch(
                          disabled: true,
                          isActive: isPositionHourlyRate,
                          onChanged: (value) {},
                          height: 2.8.h,
                          width: 12.w,
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                  ],
                  // Show Half Day toggle only if global OR position-specific is ON AND hideHalfDayRow is false
                  if (!hideHalfDayRow && showHalfDayToggle) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Align(
                          alignment: Alignment.centerRight,
                          child: CustomText(
                            text: "Half Day:",
                            textSize: 11,
                            textColor: whiteColor,
                          ),
                        ),
                        SizedBox(
                          width: 3.w,
                        ),
                        CustomSwitch(
                          disabled: true,
                          isActive: isPositionHalfDay,
                          onChanged: (value) {},
                          height: 2.8.h,
                          width: 12.w,
                        ),
                      ],
                    ),
                  ],
                  SizedBox(
                      height: 1.h,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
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
    bool isReadOnly = false,
  }) {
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
            child: CustomTextField(
              controller: controller,
              maxLines: 1,
              height: 4.h,
              hintText: "0",
              enabled: false,
              suffixIcons: Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: CustomText(
                  text: suffix,
                  textSize: 10,
                  textColor: whiteColor,
                ),
              ),
              textInputType: TextInputType.number,
              textInputAction: TextInputAction.next,
            )),
      ],
    );
  }
}