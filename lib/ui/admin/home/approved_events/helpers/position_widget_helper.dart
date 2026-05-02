import 'package:flutter/material.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/ui/admin/home/helper/position_actions_popup_helper.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

import '../../../../../widgets/custom_widgets.dart';
import '../../../widget/over_night_icon.dart';

class PositionWidgetHelper {
  /// Builds a position name widget with double-tap action popup
  ///
  /// Shows position name with optional suffix and opens action popup on double tap
  /// Backup positions are not interactive (no popup)
  static Widget buildPositionNameWithAction({
    required BuildContext context,
    required PositionsDetails positionsDetails,
    required String? eventId,
    required String? sessionId,
    Function(VoidCallback proceed)? onDoubleAction,
    // FontWeight? fontWeight,
  }) {
    return GestureDetector(
      onDoubleTapDown: (TapDownDetails details) {
        // Don't show popup for backup positions
        if (positionsDetails.isBackupPosition == true) {
          return;
        }

        void proceed() {
          // Show action popup for regular positions
          PositionActionsPopupHelper.showPopup(
            context: context,
            tapPosition: details.globalPosition,
            positionsDetails: positionsDetails,
            eventId: eventId,
            sessionId: sessionId,
          );
        }

        if (onDoubleAction != null) {
          onDoubleAction(proceed);
        } else {
          proceed();
        }
      },
      child: CustomText(
        text: _buildPositionDisplayText(positionsDetails),
        textSize: 12,
        textColor: whiteColor,
        // fontWeight: fontWeight,
      ),
    );
  }

  /// Builds a simple position name widget without action
  ///
  /// Use this when you don't need the double-tap functionality
  static Widget buildPositionName({
    required dynamic positionsDetails,
    // double textSize = 10,
    // Color textColor = whiteColor,
    FontWeight? fontWeight,
  }) {
    return CustomText(
      text: _buildPositionDisplayText(positionsDetails),
      textSize: 12,
      textColor: whiteColor,
    );
  }

  /// Helper method to build the display text for position name with suffix
  static String _buildPositionDisplayText(dynamic positionsDetails) {
    final positionName = positionsDetails.positionName ?? "";
    final suffix = positionsDetails.positionOrder != null &&
            positionsDetails.positionOrder != 0
        ? " -${positionsDetails.positionOrder}"
        : "";

    return "$positionName$suffix";
  }

  static Widget buildPositionTimeRow({
    required PositionsDetails positionsDetails,
    required EventData eventData,
    // double textSize = 8,
    Color textColor = whiteColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Time display (TBD or actual times)
        if (positionsDetails.timeIn == "TBD" ||
            positionsDetails.timeOut == "TBD")
          Flexible(
            child: CustomText(
              text: _buildTBDTimeText(positionsDetails),
              textColor: textColor,
              textSize: isTab() ? 9 : 9,
            ),
          )
        else
          Flexible(
            child: CustomText(
              text: _buildActualTimeText(positionsDetails, eventData),
              textColor: textColor,
              textSize: isTab() ? 9 : 9,
            ),
          ),

        SizedBox(width: 2.w),

        // Overnight icon
        if (positionsDetails.overNightShift == true) const OverNightIcon(),
      ],
    );
  }

  static String _buildTBDTimeText(PositionsDetails positionsDetails) {
    final formattedDate =
        CustomWidgets.formattedStringDates(positionsDetails.startDate ?? "");
    final hours = positionsDetails.numberOfHours ?? "";

    return "$formattedDate TBD ($hours Hours)";
  }

  static String _buildActualTimeText(
    PositionsDetails positionsDetails,
    EventData eventData,
  ) {
    final formattedDate =
        CustomWidgets.formattedStringDates(positionsDetails.startDate ?? "");

    final timeZone = eventData.eventTimeZone ?? "UTC";

    final timeIn = CustomWidgets.utcToTimezone(
      positionsDetails.timeIn ?? "",
      timeZone,
    );

    final timeOut = CustomWidgets.utcToTimezone(
      positionsDetails.timeOut ?? "",
      timeZone,
    );

    return "$formattedDate\n$timeIn - $timeOut";
  }
}
