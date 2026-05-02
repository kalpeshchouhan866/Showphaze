// lib/ui/admin/home/approved_events/helper/position_header_helper.dart

import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../../widgets/colors.dart';

class PositionHeaderHelper {
  /// Positions Header Row with Title and Add Button
  static Widget buildPositionsHeaderRow({
    VoidCallback? onAddNewTap,
    String title = "Positions",
    String addButtonText = "Add New",
    // Optional filter and calendar functionality
    Function(TapDownDetails)? onFilterTap,
    Function(TapDownDetails)? onCalendarTap,
    int filterCount = 0,
  }) {
    return Row(
      children: [
        CustomText(
          text: title,
          textColor: whiteColor,
          textSize: 15,
          fontWeight: FontWeight.w500,
        ),
        const Spacer(),
        // Show Add New button if callback provided
        if (onAddNewTap != null)
          InkWell(
            onTap: onAddNewTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFF00FF),
                    Color(0xFF8F00FF),
                  ],
                  begin: FractionalOffset(0.0, 0.0),
                  end: FractionalOffset(1.0, 0.0),
                  stops: [0.0, 1.0],
                  tileMode: TileMode.clamp,
                ),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: whiteColor),
              ),
              child: Center(
                child: CustomText(
                  text: addButtonText,
                  textColor: whiteColor,
                  textSize: 12,
                ),
              ),
            ),
          ),
        SizedBox(width: 2.w),
        // Show Filter button if callback provided
        if (onFilterTap != null)
          InkWell(
            onTapDown: onFilterTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 4.h,
                  width: 4.h,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFFF00FF),
                        Color(0xFF8F00FF),
                      ],
                      begin: FractionalOffset(0.0, 0.0),
                      end: FractionalOffset(1.0, 0.0),
                      stops: [0.0, 1.0],
                      tileMode: TileMode.clamp,
                    ),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: whiteColor),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.filter_list,
                      color: whiteColor,
                      size: isTab() ? 3.4.h : 25,
                    ),
                  ),
                ),
                if (filterCount > 0)
                  Positioned(
                    top: -10,
                    right: -4,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: pinkColor,
                        border: Border.all(color: whiteColor),
                      ),
                      child: CustomText(
                        text: filterCount.toString(),
                        textSize: 9,
                        textColor: whiteColor,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        // Add spacing between filter and calendar if both exist
        if (onFilterTap != null && onCalendarTap != null) SizedBox(width: 2.w),
        // Show Calendar button if callback provided
        if (onCalendarTap != null)
          InkWell(
            onTapDown: onCalendarTap,
            child: Container(
              height: 4.h,
              width: 4.h,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFF00FF),
                    Color(0xFF8F00FF),
                  ],
                  begin: FractionalOffset(0.0, 0.0),
                  end: FractionalOffset(1.0, 0.0),
                  stops: [0.0, 1.0],
                  tileMode: TileMode.clamp,
                ),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: whiteColor),
              ),
              child: Center(
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: whiteColor,
                  size: isTab() ? 3.4.h : 25,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Date Expansion Header
  static Widget buildDateExpansionHeader({
    required String date,
    required bool isExpanded,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: appBlueColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(5),
      ),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Icon(
              isExpanded
                  ? Icons.keyboard_arrow_down
                  : Icons.keyboard_arrow_right,
              color: whiteColor,
              size: 20,
            ),
            SizedBox(width: 1.w),
            CustomText(
              text: CustomWidgets.formattedStringDateMonthDayYear(date),
              textSize: 12,
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
            ),
          ],
        ),
      ),
    );
  }
}
