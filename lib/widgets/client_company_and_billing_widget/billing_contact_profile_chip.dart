import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class BillingContactProfileChip extends StatelessWidget {
  final List<Map<String, String>> profiles;
  final Function(int) onRemove;
  const BillingContactProfileChip(
      {super.key, required this.profiles, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: profiles.asMap().entries.map((entry) {
        int index = entry.key;
        Map<String, String> profile = entry.value;
        return InkWell(
          onTapDown: (details) {
            showMenu(
              color: blackColor,
              context: Get.context!,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: pinkColor, width: 1.5),
              ),
              position: RelativeRect.fromLTRB(
                  details.globalPosition.dx,
                  details.globalPosition.dy,
                  details.globalPosition.dx,
                  details.globalPosition.dy),
              items: [
                PopupMenuItem(
                  height: 0,
                  enabled: false,
                  child: ListTile(
                    horizontalTitleGap: 0,
                    minTileHeight: 0,
                    title: Row(
                      children: [
                        CustomText(
                          text: "Name:",
                          textSize: 10,
                          textColor: pinkColor,
                        ),
                        SizedBox(width: 2.w),
                        CustomText(
                          text: profile['name'] ?? '',
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                      ],
                    ),
                  ),
                ),
                PopupMenuItem(
                  height: 0,
                  enabled: false,
                  child: ListTile(
                    horizontalTitleGap: 0,
                    minTileHeight: 0,
                    title: Row(
                      children: [
                        CustomText(
                          text: "Phone:",
                          textSize: 10,
                          textColor: pinkColor,
                        ),
                        SizedBox(width: 2.w),
                        CustomText(
                          text: profile['phone'] ?? '',
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                      ],
                    ),
                  ),
                ),
                PopupMenuItem(
                  height: 0,
                  enabled: false,
                  child: ListTile(
                    horizontalTitleGap: 0,
                    minTileHeight: 0,
                    title: Row(
                      children: [
                        CustomText(
                          text: "Email:",
                          textSize: 10,
                          textColor: pinkColor,
                        ),
                        SizedBox(width: 2.w),
                        CustomText(
                          text: profile['email'] ?? '',
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: pinkColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomText(
                  text: profile['name'] ?? '',
                  textColor: whiteColor,
                  textSize: 10,
                ),
                SizedBox(width: 6),
                InkWell(
                  onTap: () => onRemove(index),
                  child: Icon(
                    Icons.close,
                    color: whiteColor,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
