import 'package:flutter/material.dart';
import 'package:showphaze/widgets/colors.dart';

class PositionBadgeHelper {
  // Full Day Badge
  static Widget fullDayBadge(BuildContext context) {
    return InkWell(
      onTapDown: (TapDownDetails details) {
        final overlay =
            Overlay.of(context).context.findRenderObject() as RenderBox;

        showMenu(
            color: Colors.transparent,
            position: RelativeRect.fromRect(
              details.globalPosition & const Size(20, 20),
              Offset.zero & overlay.size,
            ),
            context: context,
            items: [
              PopupMenuItem(
                child: Container(
                  // width: 250,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: blackColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: pinkColor, width: 1),
                  ),
                  child: Text(
                    "Full Day",
                    style: TextStyle(
                      color: whiteColor,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ]);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          'FD',
          style: TextStyle(
            color: Colors.black,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Check if position should show Full Day badge
  static bool shouldShowFullDayBadge(
      {bool? isFullDay, bool? isHalfDay, bool? isHourlyRate}) {
    // bool isFullDay = model.isFullDay ?? false;
    // bool isHalfDay = (model.isHalfdayHours?.value ?? false)
    //     ? (model.positionTerms?.contractorHalfDayInc ??
    //         terms?.contractorHalfDayInc ??
    //         false)
    //     : false;
    // bool isHourlyRate = model.positionTerms?.contractorHourlyRate ??
    //     terms?.contractorHourlyRate ??
    //     false;
    return isFullDay! && !isHalfDay! && !isHourlyRate!;
  }
}
