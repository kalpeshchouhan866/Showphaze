// lib/ui/admin/home/approved_events/helper/checkbox_helper.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class CheckboxHelper {
  /// Select All Checkbox with Label (For RxBool - used in AdminApprovedPositionScreen)
  static Widget buildSelectAllCheckbox({
    required RxBool isAllSelected,
    required VoidCallback onTap,
    String label = "Select All",
  }) {
    return InkWell(
      onTap: onTap,
      child: Center(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() => isAllSelected.value
                ? Image(
                    image: const AssetImage(
                        "assets/images/ic_pink_check_box.png"),
                    height: 3.h,
                  )
                : Container(
                    height: 2.5.h,
                    width: 2.5.h,
                    decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  )),
            SizedBox(width: 2.w),
            CustomText(
              text: label,
              textColor: whiteColor,
              textSize: 12,
              fontWeight: FontWeight.w300,
            ),
          ],
        ),
      ),
    );
  }

  /// Select All Checkbox with Label (For regular bool - used in AdminApprovedEstimatePositionScreen)
  static Widget buildSelectAllCheckboxSimple({
    required bool isAllSelected,
    required Function(bool) onChanged,
    String label = "Select All",
  }) {
    return InkWell(
      onTap: () => onChanged(!isAllSelected),
      child: Center(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            isAllSelected
                ? Image(
                    image: const AssetImage(
                        "assets/images/ic_pink_check_box.png"),
                    height: 3.h,
                  )
                : Container(
                    height: 2.5.h,
                    width: 2.5.h,
                    decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
            SizedBox(width: 2.w),
            CustomText(
              text: label,
              textColor: whiteColor,
              textSize: 12,
              fontWeight: FontWeight.w300,
            ),
          ],
        ),
      ),
    );
  }

  /// Single Position Checkbox
  static Widget buildPositionCheckbox({
    required bool isSelected,
    required VoidCallback onTap,
    double topPadding = 30,
  }) {
    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            isSelected
                ? Image(
                    image: const AssetImage(
                        "assets/images/ic_pink_check_box.png"),
                    height: 3.h,
                  )
                : Container(
                    height: 2.5.h,
                    width: 2.5.h,
                    decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}