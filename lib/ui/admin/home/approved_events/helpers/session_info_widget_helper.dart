// lib/ui/admin/home/approved_events/helper/session_info_widget_helper.dart

import 'package:flutter/material.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class SessionInfoWidgetHelper {
  /// Event Name Display
  static Widget buildEventNameHeader({
    required String eventName,
    required String eventVenue,
    required String venueCity,
    required String venueState,
  }) {
    // Collect non-empty location values
    final locationParts = [
      eventVenue,
      venueCity,
      venueState,
    ].where((e) => e.trim().isNotEmpty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CustomText(
          text: eventName,
          textColor: whiteColor,
          textSize: 15,
          fontWeight: FontWeight.w500,
        ),

        // Show location only if at least one value exists
        if (locationParts.isNotEmpty)
          CustomText(
            text: '(${locationParts.join(', ')})',
            textColor: whiteColor,
            textSize: 13,
            fontWeight: FontWeight.w300,
          ),
      ],
    );
  }

  /// Session Info Container with border
  static Widget buildSessionInfoContainer({
    required String sessionName,
    required String startDate,
    required String endDate,
    required int positionsCount,
    required int shiftCount,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomText(
            text: sessionName,
            textColor: pinkColor,
            fontWeight: FontWeight.w400,
            textSize: 15,
            maxlines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 0.4.h),
          CustomText(
            text:
                "${CustomWidgets.formattedStringDateYy(startDate)} - ${CustomWidgets.formattedStringDateYy(endDate)}",
            textColor: whiteColor,
            fontWeight: FontWeight.w300,
            textSize: 10,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(width: 2.w),
              Image(
                image: const AssetImage("assets/images/ic_star.png"),
                height: 2.h,
              ),
              SizedBox(width: 2.w),
              CustomText(
                text: "$positionsCount Positions - $shiftCount Shifts",
                textColor: greenColor,
                fontWeight: FontWeight.w400,
                textSize: 10,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Complete Event and Session Info Display
  static Widget buildCompleteSessionInfo({
    required String eventName,
    // required dynamic sessionData,
    required String sessionName,
    required dynamic positionsCount,
    required dynamic shiftCount,
    required String startDate,
    required String endDate,
    required String eventVenue,
    required String venueCity,
    required String venueState,
  }) {
    return Column(
      children: [
        buildEventNameHeader(
            eventName: eventName,
            eventVenue: eventVenue,
            venueCity: venueCity,
            venueState: venueState), //eventData.eventName ?? ""),
        SizedBox(height: 0.4.h),
        buildSessionInfoContainer(
          sessionName: sessionName, //sessionData.sessionName ?? "",
          startDate: startDate,
          endDate: endDate,
          positionsCount: positionsCount, //sessionData.positionsCount ?? 0,
          shiftCount: shiftCount, //sessionData.shiftCount ?? 0,
        ),
      ],
    );
  }
}
