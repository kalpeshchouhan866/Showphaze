import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';

import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class IssueResponseScreen extends StatelessWidget {
  String? sessionId;
  String? positionId;
  String? contractorId;
  String? eventId;
  String? sId;
  AdminApprovedEventController approvedEventController =
      Get.put(AdminApprovedEventController());

  IssueResponseScreen(
      {super.key,
      this.sessionId,
      this.contractorId,
      this.positionId,
      this.eventId,
      this.sId});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title Text

        const CustomText(
          textColor: whiteColor,
          textSize: 15,
          text: "Response to Issue",
        ),
        SizedBox(height: 2.h),

        // Text Field
        Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 0.3.w),
            borderRadius: BorderRadius.circular(2.w),
          ),
          child: TextField(
            controller: approvedEventController.responseController,
            maxLines: 4,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: "Enter text here...",
              hintStyle: TextStyle(color: Colors.grey),
              border: InputBorder.none,
            ),
          ),
        ),
        SizedBox(height: 4.h),

        // Buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Close Button
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  // Close action
                  Get.back();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black, // Background color
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2.w),
                  ),
                  elevation: 5,
                  shadowColor: Colors.grey.shade700,
                ),
                child: Text(
                  "Close",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(width: 4.w),

            // Mark as Resolved Button
            Expanded(
              child: ElevatedButton(
                onPressed: () async {
                  // Mark as Resolved action
                  await approvedEventController.hitResponseIssue(
                      sessionId, contractorId, sId);
                  await Get.find<AdminApprovedEventAndPositionsController>()
                      .hitGetActionRequiredDetailApi(eventId!,
                          isEventsTab: true);
                  await Get.find<AdminApprovedEventAndPositionsController>()
                      .fetchSessionPositions(
                          eventIds: Get.find<
                                  AdminApprovedEventAndPositionsController>()
                              .eventId
                              .value);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent, // Background color
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2.w),
                  ),
                  elevation: 5,
                  shadowColor: Colors.purple.shade700,
                ),
                child: Text(
                  "Mark as Resolved",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
