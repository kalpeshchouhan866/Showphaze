import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/positions.dart';
import 'package:showphaze/network/model/opportunity_conflict_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
import 'package:showphaze/ui/admin/home/controller/send_opportunity_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../home/approved_events/admin_assign_coordinator_screen.dart';

class CustomAlertDialog {
  final submittedContractorsController = Get.put(SubmitContractors());

  static void showAlertDialog({
    required VoidCallback onTap,
    required String title,
    required String subTitle,
    String? btnText,
    String? cancelBtnText,
    bool showCancelButton = true,
    Color? color,
    List<Widget> additionalWidgets =
        const [], // New parameter for custom widgets
  }) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.symmetric(horizontal: 10),
        insetPadding: EdgeInsets.symmetric(horizontal: 20),
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: pinkColor, width: 2),
          borderRadius: BorderRadius.circular(10),
        ),
        content: Wrap(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: blackColor,
                borderRadius: BorderRadius.circular(6),
                // border: Border.all(color: pinkColor, width: 1),
              ),
              padding: const EdgeInsets.all(0),
              child: Column(
                children: [
                  CustomText(
                    text: title,
                    textColor: whiteColor,
                  ),
                  if (subTitle != "") SizedBox(height: 2.h),
                  if (subTitle != "")
                    CustomText(
                      text: subTitle,
                      textColor: whiteColor,
                      textAlign: TextAlign.center,
                      textSize: 12,
                    ),
                  ...additionalWidgets, // Insert custom widgets here
                  SizedBox(height: 2.5.h),
                  Row(
                    children: [
                      if (showCancelButton)
                        Expanded(
                          child: CustomStrokeBtn(
                            onTap: () => Get.back(),
                            title: cancelBtnText ?? "Cancel",
                          ),
                        ),
                      if (showCancelButton) SizedBox(width: 2.h),
                      Expanded(
                        child: CustomButton(
                          onTap: onTap,
                          color: color ?? pinkColor,
                          title: btnText ?? "Delete",
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void showDelayedDeleteDialog({
    required VoidCallback onTap,
    required String title,
    required String subTitle,
    String? btnText,
    String? cancelBtnText,
    Color? color,
  }) {
    int remainingSeconds = 5;
    Timer? timer;

    showDialog(
      context: Get.context!,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
              if (remainingSeconds > 0) {
                setState(() {
                  remainingSeconds--;
                });
              } else {
                t.cancel();
              }
            });

            return AlertDialog(
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              insetPadding: const EdgeInsets.symmetric(horizontal: 20),
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: pinkColor, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
              content: Wrap(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: blackColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: const EdgeInsets.all(0),
                    child: Column(
                      children: [
                        CustomText(
                          text: title,
                          textColor: whiteColor,
                        ),
                        if (subTitle != "") SizedBox(height: 2.h),
                        if (subTitle != "")
                          CustomText(
                            text: subTitle,
                            textColor: whiteColor,
                            textAlign: TextAlign.center,
                            textSize: 12,
                          ),
                        SizedBox(height: 2.5.h),
                        Row(
                          children: [
                            Expanded(
                              child: CustomStrokeBtn(
                                onTap: () {
                                  timer?.cancel();
                                  Get.back();
                                },
                                title: cancelBtnText ?? "Cancel",
                              ),
                            ),
                            SizedBox(width: 2.h),
                            Expanded(
                              child: CustomButton(
                                onTap: () {
                                  if (remainingSeconds == 0) {
                                    timer?.cancel();
                                    onTap();
                                  }
                                },
                                color: remainingSeconds > 0
                                    ? Colors.grey
                                    : (color ?? pinkColor),
                                title: remainingSeconds > 0
                                    ? "${btnText ?? 'Delete'} ($remainingSeconds)"
                                    : (btnText ?? "Delete"),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).then((_) {
      timer?.cancel();
    });
  }

  static void showRestrictedContractorAlert({
    HoldDownAndScheduleBooking? restrictedContractors,
  }) {
    showDialog(
      context: Get.context!,
      builder: (_) => Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        child: Wrap(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(Get.context!).size.height * 0.8,
              ),
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                      color: blackColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: pinkColor, width: 1)),
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CustomText(
                        text: "Warning",
                        textSize: 14,
                        fontWeight: FontWeight.w500,
                        textColor: pinkColor,
                      ),
                      SizedBox(height: 1.5.h),
                      const CustomText(
                        text: "Restricted Contractors",
                        textSize: 11,
                        textColor: whiteColor,
                        fontWeight: FontWeight.bold,
                      ),
                      CustomText(
                        text: restrictedContractors?.message ??
                            "This contractor is restricted from being added to any event.",
                        textSize: 10,
                        textColor: whiteColor,
                      ),
                      SizedBox(height: 1.h),
                      if (restrictedContractors?.contractors != null &&
                          restrictedContractors!.contractors!.isNotEmpty)
                        _buildRestrictedContractorsTable(
                            restrictedContractors.contractors!),
                      SizedBox(height: 2.h),
                      CustomStrokeBtn(
                        onTap: () {
                          Get.back();
                        },
                        title: "Close",
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildRestrictedContractorsTable(
      List<HoldDownAndScheduleContractor> contractors) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        border: TableBorder.all(
          color: whiteColor,
          style: BorderStyle.solid,
          width: 1,
        ),
        headingRowColor: WidgetStateProperty.all(dimGray),
        columns: [
          DataColumn(label: _buildDataTableHeader("Contractor Name")),
          DataColumn(label: _buildDataTableHeader("Remark")),
          DataColumn(label: _buildDataTableHeader("Restricted By")),
        ],
        rows: contractors
            .map(
              (c) => DataRow(
                cells: [
                  DataCell(_buildDataTableCell(
                      (c.preferredName != null && c.preferredName!.isNotEmpty)
                          ? c.preferredName!
                          : c.name ?? "")),
                  DataCell(_buildDataTableCell(c.restrictedRemark ?? "-")),
                  DataCell(_buildDataTableCell(c.restrictedBy?.name ?? "-")),
                ],
              ),
            )
            .toList(),
      ),
    );
  }

  static void showAlertError(
      {required String title,
      required List<String> subTitle,
      String? btnText}) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: SingleChildScrollView(
          child: Wrap(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                    color: blackColor,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: pinkColor, width: 1)),
                padding: const EdgeInsets.all(15),
                child: Column(
                  children: [
                    CustomText(
                      text: title,
                      textColor: whiteColor,
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    CustomText(
                      text: subTitle.join('\n'),
                      textColor: whiteColor,
                      textAlign: TextAlign.start,
                      textSize: 12,
                    ),
                    SizedBox(
                      height: 2.5.h,
                    ),
                    CustomStrokeBtn(
                        onTap: () {
                          Get.back();
                        },
                        title: "Cancel")
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void showContractorListAlert(
      List<PositionContractor>? contractor, BuildContext context) {
    showDialog(
      context: Get.context!,
      builder: (_) => Dialog(
        // contentPadding: EdgeInsets.zero,

        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        child: SingleChildScrollView(
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                color: blackColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor, width: 1)),
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: contractor?.length,
                    itemBuilder: (BuildContext context, int index) {
                      final data = contractor?[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: pinkColor)),
                        child: ListTile(
                          horizontalTitleGap: 0,
                          dense: true,
                          isThreeLine: true,
                          minTileHeight: 0,
                          title: CustomText(
                            text: "${data?.firstName} ${data?.lastName}",
                            textColor: whiteColor,
                            textSize: 9,
                          ),
                          subtitle: CustomText(
                            text: "Email: ${data?.email}",
                            textColor: whiteColor,
                            textSize: 9,
                          ),
                          trailing: CustomText(
                            text:
                                "Phone: ${CustomWidgets.formatMobileNumber(data?.mobile)}",
                            textColor: whiteColor,
                            textSize: 9,
                          ),
                        ),
                      );
                    }),
                CustomStrokeBtn(
                    onTap: () {
                      Get.back();
                    },
                    title: "Cancel")
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void showOpportunitySendConflictAlert({
    OpportunityWarning? warning,
    required VoidCallback onTap,
    VoidCallback? onRefereshClick,
    HoldDownAndScheduleBooking? holdDownContractors,
    HoldDownAndScheduleBooking? scheduledConflict,
    String? eventId,
    String? sessionId,
    bool? isOnlyWarning,
    bool isBothConfilct = false,
    bool isFromViewOpportunity = false,
    Function(List<HoldDownAndScheduleContractor>)? onScheduledConflictSend,
    Function(List<WarningContractor>)? onWarningSend,
    Function(List<HoldDownAndScheduleContractor>)? onHoldDownSend,
  }) {
    final sendOpportunityController = Get.put(SendOpportunityController());

    // Check if multiple conflicts exist
    final hasMultipleConflicts = [
          scheduledConflict != null,
          warning != null,
          holdDownContractors != null,
        ].where((e) => e).length >
        1;

    showDialog(
      context: Get.context!,
      builder: (_) => Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        child: Wrap(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(Get.context!).size.height * 0.8,
              ),
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                      color: blackColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: pinkColor, width: 1)),
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: isFromViewOpportunity
                                ? "Waring"
                                : "Conflict Alert",
                            textSize: 14,
                            fontWeight: FontWeight.w500,
                            textColor: pinkColor,
                          ),
                          if (!isFromViewOpportunity)
                            InkWell(
                              onTap: onRefereshClick,
                              child: const CircleAvatar(
                                backgroundColor: pinkColor,
                                child: Center(child: Icon(Icons.refresh)),
                              ),
                            )
                        ],
                      ),
                      SizedBox(height: 1.5.h),

                      // Scheduling Conflict Section
                      if (scheduledConflict != null) ...[
                        const CustomText(
                          text: "Scheduling Conflict Detected",
                          textSize: 11,
                          textColor: whiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                        CustomText(
                          text: scheduledConflict.message ?? "",
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                        SizedBox(height: 1.h),
                        _buildScheduledConflictDataTable(
                            eventId, isFromViewOpportunity),
                        if (!isFromViewOpportunity &&
                            isOnlyWarning == false &&
                            hasMultipleConflicts) ...[
                          SizedBox(height: 1.h),
                          Align(
                            alignment: Alignment.centerRight,
                            child: CustomButton(
                              onTap: () {
                                if (onScheduledConflictSend != null) {
                                  onScheduledConflictSend(
                                      sendOpportunityController
                                          .scheduledConflictList);
                                }
                              },
                              color: pinkColor,
                              title: "Send Anyway",
                            ),
                          ),
                        ],
                        SizedBox(height: 1.5.h),
                      ],

                      // Work Hour Limit Exceeded Section
                      if (warning != null) ...[
                        const CustomText(
                          text: "Work Hour Limit Exceeded",
                          textSize: 11,
                          textColor: whiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                        CustomText(
                          text: warning.message ?? "",
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                        SizedBox(height: 1.h),
                        _buildWarningTable(warning.contractors ?? []),
                        if (!isFromViewOpportunity &&
                            (hasMultipleConflicts ||
                                isOnlyWarning == true)) ...[
                          SizedBox(height: 1.h),
                          Align(
                            alignment: Alignment.centerRight,
                            child: CustomButton(
                              onTap: () {
                                if (onWarningSend != null) {
                                  onWarningSend(sendOpportunityController
                                      .warningContractor);
                                }
                              },
                              color: pinkColor,
                              title: "Send Anyway",
                            ),
                          ),
                        ],
                        SizedBox(height: 1.5.h),
                      ],

                      // Hold Down Date Conflict Section
                      if (holdDownContractors != null) ...[
                        const CustomText(
                          text: "Hold Down Date Conflict",
                          textSize: 11,
                          textColor: whiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                        CustomText(
                          text: holdDownContractors.message ?? "",
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                        SizedBox(height: 1.h),
                        _buildHoldDownContractorsTable(),
                        if (!isFromViewOpportunity &&
                            isOnlyWarning == false &&
                            hasMultipleConflicts) ...[
                          SizedBox(height: 1.h),
                          Align(
                            alignment: Alignment.centerRight,
                            child: CustomButton(
                              onTap: () {
                                if (onHoldDownSend != null) {
                                  onHoldDownSend(sendOpportunityController
                                      .holdDownBookingList);
                                }
                              },
                              color: pinkColor,
                              title: "Send Anyway",
                            ),
                          ),
                        ],
                        SizedBox(height: 1.5.h),
                      ],

                      // Prompt Text
                      if (isOnlyWarning == false)
                        const CustomText(
                          text:
                              "Send opportunities to contractors with conflicts?",
                          textSize: 11,
                          textColor: whiteColor,
                        ),
                      SizedBox(height: 2.h),

                      // Bottom Buttons
                      isOnlyWarning == true
                          ? CustomStrokeBtn(
                              onTap: () {
                                Get.back();
                              },
                              title: "Cancel")
                          : Row(
                              children: [
                                Expanded(
                                    child: CustomStrokeBtn(
                                        onTap: () {
                                          Get.back();
                                        },
                                        title: "Cancel")),
                                SizedBox(width: 2.h),
                                Expanded(
                                    child: CustomButton(
                                  onTap: onTap,
                                  title: isFromViewOpportunity
                                      ? "Update Anyway"
                                      : isBothConfilct
                                          ? "Send Anyway To All"
                                          : "Send Anyway",
                                  color: pinkColor,
                                )),
                              ],
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void showAssignContractorConflictAlert({
    OpportunityWarning? warning,
    required VoidCallback onTap,
    HoldDownAndScheduleBooking? holdDownContractors,
    HoldDownAndScheduleBooking? scheduledConflict,
    HoldDownAndScheduleBooking? alreadyAssigned,
    HoldDownAndScheduleBooking? reimbursementAttachedPositions,
    HoldDownAndScheduleBooking? reimbursementAttachedToContractors,
    HoldDownAndScheduleBooking? backupConflictContractors,
    String? eventId,
    String? sessionId,
    bool? isOnlyWarning,
    bool isBothConfilct = false,
    bool isFreelanceEC = false,
    Function(List<HoldDownAndScheduleContractor>)? onScheduledConflictAssign,
    Function(List<WarningContractor>)? onWarningAssign,
    Function(List<HoldDownAndScheduleContractor>)? onHoldDownAssign,
  }) {
    final approvedEventController = Get.put(AdminApprovedEventController());

    // Check if multiple conflicts exist
    final hasMultipleConflicts = [
          scheduledConflict != null,
          warning != null,
          holdDownContractors != null,
        ].where((e) => e).length >
        1;

    showDialog(
      context: Get.context!,
      builder: (_) => Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        child: Wrap(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(Get.context!).size.height * 0.8,
              ),
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                      color: blackColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: pinkColor, width: 1)),
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CustomText(
                        text: "Conflict Alert",
                        textSize: 14,
                        fontWeight: FontWeight.w500,
                        textColor: pinkColor,
                      ),
                      SizedBox(height: 1.5.h),

                      // Show Conflict Table if there are conflicts
                      // if (conflict.isNotEmpty) ...[
                      //   CustomText(
                      //     text:
                      //         "These contractors are having schedule conflicts:",
                      //     textSize: 11,
                      //     textColor: whiteColor,
                      //   ),
                      //   SizedBox(height: 1.h),
                      //   _buildConflictTable(conflict),
                      //   SizedBox(height: 1.5.h),
                      // ],

                      // Show Warning Table if there are warnings
                      if (scheduledConflict != null) ...[
                        const CustomText(
                          text: "Scheduling Conflict Detected",
                          textSize: 11,
                          textColor: whiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                        CustomText(
                          text: scheduledConflict.message ?? "",
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                        SizedBox(height: 1.h),
                        _buildAssignContractorScheduledConflictDataTable(
                            eventId, isFreelanceEC),
                        if (isOnlyWarning == false && hasMultipleConflicts) ...[
                          SizedBox(height: 1.h),
                          Align(
                            alignment: Alignment.centerRight,
                            child: CustomButton(
                              onTap: () {
                                if (onScheduledConflictAssign != null) {
                                  onScheduledConflictAssign(
                                      approvedEventController
                                          .scheduledConflictList);
                                }
                              },
                              color: pinkColor,
                              title: "Assign Anyway",
                            ),
                          ),
                        ],
                        SizedBox(height: 1.5.h),
                      ],

                      // Already Assigned Section
                      if (alreadyAssigned != null) ...[
                        const CustomText(
                          text: "Already Assigned",
                          textSize: 11,
                          textColor: whiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                        CustomText(
                          text: alreadyAssigned.message ?? "",
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                        SizedBox(height: 1.h),
                        _buildAlreadyAssignContractorScheduledConflictDataTable(
                            eventId),
                        // if (isBothConfilct) SizedBox(height: 1.h),
                        // if (isBothConfilct)
                        //   CustomButton(
                        //       width: 40.w,
                        //       onTap: () {

                        //       },
                        //       color: pinkColor,
                        //       title: "Send Anyway"),
                        SizedBox(height: 1.5.h),
                      ],
                      if (warning != null) ...[
                        const CustomText(
                          text: "Work Hour Limit Exceeded",
                          textSize: 11,
                          textColor: whiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                        CustomText(
                          text: warning.message ?? "",
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                        SizedBox(height: 1.h),
                        _buildAssignContractorWarningTable(
                            warning.contractors ?? []),
                        if (isOnlyWarning == false && hasMultipleConflicts) ...[
                          SizedBox(height: 1.h),
                          Align(
                            alignment: Alignment.centerRight,
                            child: CustomButton(
                              onTap: () {
                                if (onWarningAssign != null) {
                                  onWarningAssign(approvedEventController
                                      .warningContractor);
                                }
                              },
                              color: pinkColor,
                              title: "Assign Anyway",
                            ),
                          ),
                        ],
                        SizedBox(height: 1.5.h),
                      ],

                      // Hold Down Date Conflict Section
                      if (holdDownContractors != null) ...[
                        const CustomText(
                          text: "Hold Down Date Conflict",
                          textSize: 11,
                          textColor: whiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                        CustomText(
                          text: holdDownContractors.message ?? "",
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                        SizedBox(height: 1.h),
                        _buildAssignContractorHoldDownTable(),
                        if (isOnlyWarning == false && hasMultipleConflicts) ...[
                          SizedBox(height: 1.h),
                          Align(
                            alignment: Alignment.centerRight,
                            child: CustomButton(
                              onTap: () {
                                if (onHoldDownAssign != null) {
                                  onHoldDownAssign(approvedEventController
                                      .holdDownBookingList);
                                }
                              },
                              color: pinkColor,
                              title: "Assign Anyway",
                            ),
                          ),
                        ],
                        SizedBox(height: 1.5.h),
                      ],

                      // Reimbursement Section
                      if (reimbursementAttachedPositions != null) ...[
                        const CustomText(
                          text: "Reimbursement/Deduction",
                          textSize: 11,
                          textColor: whiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                        CustomText(
                          text: reimbursementAttachedPositions.message ?? "",
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                        SizedBox(height: 1.h),
                        _buildAssignReimbursementTable(),
                        // if (isBothConfilct) SizedBox(height: 1.h),
                        // if (isBothConfilct)
                        //   CustomButton(
                        //       width: 40.w,
                        //       onTap: () {},
                        //       color: pinkColor,
                        //       title: "Send Anyway"),
                        SizedBox(height: 1.5.h),
                      ],

                      if (reimbursementAttachedToContractors != null) ...[
                        const CustomText(
                          text:
                              "Reimbursement/Deduction Attached To Contractors",
                          textSize: 11,
                          textColor: whiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                        CustomText(
                          text:
                              reimbursementAttachedToContractors.message ?? "",
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                        SizedBox(height: 1.h),
                        _buildDeleteConflictTable(
                            reimbursementAttachedToContractors.contractors ??
                                []),
                        // if (isBothConfilct) SizedBox(height: 1.h),
                        // if (isBothConfilct)
                        //   CustomButton(
                        //       width: 40.w,
                        //       onTap: () {},
                        //       color: pinkColor,
                        //       title: "Send Anyway"),
                        SizedBox(height: 1.5.h),
                      ],
                      if (backupConflictContractors != null) ...[
                        const CustomText(
                          text: "Backup Conflict Detected",
                          textSize: 11,
                          textColor: whiteColor,
                          fontWeight: FontWeight.bold,
                        ),
                        CustomText(
                          text: backupConflictContractors.message ?? "",
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                        SizedBox(height: 1.h),
                        _buildBackupConflictTable(
                            backupConflictContractors.contractors ?? []),
                        // if (isBothConfilct) SizedBox(height: 1.h),
                        // if (isBothConfilct)
                        //   CustomButton(
                        //       width: 40.w,
                        //       onTap: () {},
                        //       color: pinkColor,
                        //       title: "Send Anyway"),
                        SizedBox(height: 1.5.h),
                      ],

                      // Prompt Text
                      // if (isOnlyWarning == false)
                      //   CustomText(
                      //     text:
                      //         "Send opportunities to contractors with conflicts?",
                      //     textSize: 11,
                      //     textColor: whiteColor,
                      //   ),
                      SizedBox(height: 2.h),

                      // Bottom Buttons
                      if (backupConflictContractors != null)
                        Column(
                          children: [
                            CustomStrokeBtn(
                                onTap: () {
                                  Get.back();
                                },
                                title: "Cancel"),
                            SizedBox(height: 2.h),
                            CustomButton(
                              onTap: onTap,
                              title: "Remove from backup and Assign here",
                              color: pinkColor,
                            ),
                          ],
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                                child: CustomStrokeBtn(
                                    onTap: () {
                                      Get.back();
                                    },
                                    title: "Close")),
                            SizedBox(width: 2.h),
                            Expanded(
                                child: CustomButton(
                              onTap: onTap,
                              title: "Assign Anyway",
                              color: pinkColor,
                            )),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void showDeleteConflictAlert({
    required VoidCallback onTap,
    HoldDownAndScheduleBooking? deletedConflict,
    HoldDownAndScheduleBooking? contractorConflict,
    String? btnText,
  }) {
    // final sendOpportunityController = Get.put(SendOpportunityController());

    showDialog(
      context: Get.context!,
      builder: (_) => Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        child: Wrap(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(Get.context!).size.height * 0.8,
                // maxWidth: MediaQuery.of(Get.context!).size.width * 0.9,
              ),
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                      color: blackColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: pinkColor, width: 1)),
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CustomText(
                        text: "Warning",
                        textSize: 14,
                        fontWeight: FontWeight.w500,
                        textColor: pinkColor,
                      ),
                      SizedBox(height: 1.5.h),
                      if (deletedConflict != null) ...[
                        CustomText(
                          text: deletedConflict.message ?? "",
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                        SizedBox(height: 1.h),
                        _buildDeleteConflictTable(
                            deletedConflict.contractors ?? []),
                      ],
                      if (contractorConflict != null) ...[
                        SizedBox(height: 2.h),
                        CustomText(
                          text: contractorConflict.message ?? "",
                          textSize: 10,
                          textColor: whiteColor,
                        ),
                        SizedBox(height: 1.h),
                        _buildContractorConflictTable(
                            contractorConflict.contractors ?? []),
                      ],

                      SizedBox(height: 2.h),

                      // Buttons
                      Row(
                        children: [
                          Expanded(
                              child: CustomStrokeBtn(
                                  onTap: () {
                                    Get.back();
                                  },
                                  title: "Close")),
                          SizedBox(width: 2.h),
                          Expanded(
                              child: CustomButton(
                            onTap: onTap,
                            title: btnText ?? "Delete Anyway",
                            color: pinkColor,
                          )),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void showOpportunityAcceptConflictAlert(
      List<OpportunityConflict> conflict, VoidCallback onTap) {
    showDialog(
      context: Get.context!,
      builder: (_) => Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        child: Wrap(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                  color: blackColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: pinkColor, width: 1)),
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CustomText(
                    text: "Conflict Alert",
                    textSize: 14,
                    fontWeight: FontWeight.w500,
                    textColor: pinkColor,
                  ),
                  SizedBox(height: 1.5.h),

                  // Show Conflict Table if there are conflicts
                  if (conflict.isNotEmpty) ...[
                    const CustomText(
                      text:
                          "You have a schedule conflict with these opportunity's!",
                      textSize: 11,
                      textColor: whiteColor,
                    ),
                    SizedBox(height: 1.h),
                    _buildConflictTable(conflict),
                    SizedBox(height: 1.5.h),
                  ],

                  const CustomText(
                    text: "Are you sure you want to accept anyway?",
                    textSize: 11,
                    textColor: whiteColor,
                  ),
                  SizedBox(height: 2.h),
                  // Buttons
                  Row(
                    children: [
                      Expanded(
                          child: CustomStrokeBtn(
                              onTap: () {
                                Get.back();
                              },
                              title: "Cancel")),
                      SizedBox(width: 2.h),
                      Expanded(
                          child: CustomButton(
                        onTap: onTap,
                        title: "Accept Anyway",
                        color: pinkColor,
                      )),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

// Helper method to build the conflict table
  static Widget _buildConflictTable(List<OpportunityConflict> conflict) {
    return Table(
      border: TableBorder.all(
        color: whiteColor,
        style: BorderStyle.solid,
        width: 1,
      ),
      children: [
        TableRow(
          decoration: const BoxDecoration(
            color: dimGray,
          ),
          children: [
            _buildTableHeader("Position Name"),
            _buildTableHeader("Contractor Name"),
            _buildTableHeader("Start Datee"),
          ],
        ),
        ...conflict.map((c) => TableRow(
              children: [
                _buildTableCell(c.positionName ?? ""),
                _buildTableCell(
                    (c.preferredName != null && c.preferredName!.isNotEmpty)
                        ? c.preferredName!
                        : c.name ?? ""),
                _buildTableCell(c.startDate ?? ""),
              ],
            )),
      ],
    );
  }

  static Widget _buildHoldDownContractorsTable() {
    final sendOpportunityController = Get.put(SendOpportunityController());

    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          border: TableBorder.all(
            color: whiteColor,
            style: BorderStyle.solid,
            width: 1,
          ),
          headingRowColor: WidgetStateProperty.all(dimGray),
          columns: [
            DataColumn(label: _buildDataTableHeader("Position Name")),
            DataColumn(label: _buildDataTableHeader("Contractor Name")),
            DataColumn(label: _buildDataTableHeader("Start Datee1")),
            DataColumn(label: _buildDataTableHeader("Remove")),
          ],
          rows: sendOpportunityController.holdDownBookingList
              .map(
                (c) => DataRow(
                  cells: [
                    DataCell(_buildDataTableCell(c.positionName ?? "")),
                    DataCell(_buildDataTableCell(
                        (c.preferredName != null && c.preferredName!.isNotEmpty)
                            ? c.preferredName!
                            : c.name ?? "")),
                    DataCell(_buildDataTableCell(
                        CustomWidgets.formattedStringDateYy(c.date ?? ""))),
                    DataCell(
                      _buildDataTableCell(
                        "",
                        isDelete: true,
                        onTap: () {
                          sendOpportunityController.holdDownBookingList
                              .remove(c);
                          sendOpportunityController.update();
                        },
                      ),
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  static Widget _buildAssignContractorHoldDownTable() {
    final approvedEventController = Get.put(AdminApprovedEventController());

    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          border: TableBorder.all(
            color: whiteColor,
            style: BorderStyle.solid,
            width: 1,
          ),
          headingRowColor: WidgetStateProperty.all(dimGray),
          columns: [
            DataColumn(label: _buildDataTableHeader("Position Name")),
            DataColumn(label: _buildDataTableHeader("Contractor Name")),
            DataColumn(label: _buildDataTableHeader("Start Datee3")),
          ],
          rows: approvedEventController.holdDownBookingList
              .map(
                (c) => DataRow(
                  cells: [
                    DataCell(_buildDataTableCell(c.positionName ?? "")),
                    DataCell(_buildDataTableCell(
                        (c.preferredName != null && c.preferredName!.isNotEmpty)
                            ? c.preferredName!
                            : c.name ?? "")),
                    DataCell(_buildDataTableCell(
                        CustomWidgets.formattedStringDateYy(c.date ?? ""))),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  static Widget _buildDeleteConflictTable(
      List<HoldDownAndScheduleContractor> conflict) {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 100, // Increase spacing between columns
          border: TableBorder.all(
            color: whiteColor,
            style: BorderStyle.solid,
            width: 1,
          ),
          headingRowColor: WidgetStateProperty.all(dimGray),
          columns: [
            DataColumn(label: _buildDataTableHeader("Position Name")),
            DataColumn(label: _buildDataTableHeader("Start Dateyy")),
          ],
          rows: conflict
              .map(
                (c) => DataRow(
                  cells: [
                    DataCell(_buildDataTableCell(c.positionName ?? "")),
                    DataCell(_buildDataTableCell(
                        CustomWidgets.formattedStringDateYy(c.date ?? ""))),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  static Widget _buildBackupConflictTable(
      List<HoldDownAndScheduleContractor> conflict) {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 100, // Increase spacing between columns
          border: TableBorder.all(
            color: whiteColor,
            style: BorderStyle.solid,
            width: 1,
          ),
          headingRowColor: WidgetStateProperty.all(dimGray),
          columns: [
            DataColumn(label: _buildDataTableHeader("Event Name")),
            DataColumn(label: _buildDataTableHeader("Session")),
            DataColumn(label: _buildDataTableHeader("Start Datedd")),
          ],
          rows: conflict
              .map(
                (c) => DataRow(
                  cells: [
                    DataCell(_buildDataTableCell(c.eventName ?? "")),
                    DataCell(_buildDataTableCell(c.sessionName ?? "")),
                    DataCell(_buildDataTableCell(
                        CustomWidgets.formattedStringDateYy(c.date ?? ""))),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  static Widget _buildContractorConflictTable(
      List<HoldDownAndScheduleContractor> conflict) {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 100, // Increase spacing between columns
          border: TableBorder.all(
            color: whiteColor,
            style: BorderStyle.solid,
            width: 1,
          ),
          headingRowColor: WidgetStateProperty.all(dimGray),
          columns: [
            DataColumn(label: _buildDataTableHeader("Contractor Name")),
            DataColumn(label: _buildDataTableHeader("Mobile")),
            DataColumn(label: _buildDataTableHeader("Email")),
          ],
          rows: conflict
              .map(
                (c) => DataRow(
                  cells: [
                    DataCell(_buildDataTableCell(c.contractorName ?? "")),
                    DataCell(_buildDataTableCell(c.mobile ?? "")),
                    DataCell(_buildDataTableCell(c.email ?? "")),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  static Widget _buildAssignReimbursementTable() {
    final approvedEventController = Get.put(AdminApprovedEventController());

    return Obx(
      () => SizedBox(
        width: double.infinity,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 100, // Increase spacing between columns
            border: TableBorder.all(
              color: whiteColor,
              style: BorderStyle.solid,
              width: 1,
            ),
            headingRowColor: WidgetStateProperty.all(dimGray),
            columns: [
              DataColumn(label: _buildDataTableHeader("Position Name")),
              DataColumn(label: _buildDataTableHeader("Start Dateff")),
            ],
            rows: approvedEventController.reimbursementAttached
                .map(
                  (c) => DataRow(
                    cells: [
                      DataCell(_buildDataTableCell(c.positionName ?? "")),
                      DataCell(_buildDataTableCell(
                          CustomWidgets.formattedStringDateYy(c.date ?? ""))),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }

  static Widget _buildScheduledConflictDataTable(
      String? eventId, bool isFromViewOpportunity) {
    final sendOpportunityController = Get.put(SendOpportunityController());

    // SubmittedEventsController submittedEventsController =
    //     Get.put(SubmittedEventsController());
    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          border: TableBorder.all(
            color: whiteColor,
            style: BorderStyle.solid,
            width: 1,
          ),
          headingRowColor: WidgetStateProperty.all(dimGray),
          dataRowMaxHeight: double.infinity,
          columns: [
            DataColumn(
                label: _buildDataTableHeader("Position Name"),
                headingRowAlignment: MainAxisAlignment.center),
            DataColumn(
                label: _buildDataTableHeader("Contractor Name"),
                headingRowAlignment: MainAxisAlignment.center),
            DataColumn(
                label: _buildDataTableHeader("Start Datecc"),
                headingRowAlignment: MainAxisAlignment.center),
            DataColumn(
                label: _buildDataTableHeader("Assigned Role & Event"),
                headingRowAlignment: MainAxisAlignment.center),
            DataColumn(
                label: _buildDataTableHeader("Remove"),
                headingRowAlignment: MainAxisAlignment.center),
          ],
          rows: sendOpportunityController.scheduledConflictList
              .map(
                (c) => DataRow(
                  cells: [
                    DataCell(_buildDataTableCell(c.positionName ?? "")),
                    DataCell(_buildDataTableCell(
                        (c.preferredName != null && c.preferredName!.isNotEmpty)
                            ? c.preferredName!
                            : c.name ?? "")),
                    DataCell(_buildDataTableCell(
                        CustomWidgets.formattedStringDateYy(c.date ?? ""))),
                    DataCell(_buildDataTableCell(
                        widget: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          // mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < c.assignedRoles!.length; i++)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4.0),
                                child: InkWell(
                                  onTap: isFromViewOpportunity
                                      ? null
                                      : () async {
                                          if (c.assignedRoles?[i].eventId ==
                                              null) {
                                            return;
                                          }
                                          final currentEventId =
                                              c.assignedRoles?[i].eventId;

                                          CustomWidgets.showLoader();

                                          await Get.put(
                                                  AdminApprovedEventAndPositionsController())
                                              .hitGetActionRequiredDetailApi(
                                                  c.assignedRoles?[i].eventId ??
                                                      "",
                                                  isEventsTab: true,
                                                  hideLoader: false);

                                          CustomWidgets.hideLoader();

                                          // Close the conflict dialog first
                                          Get.back();

                                          // Use Get.off instead of Get.toNamed to replace current route
                                          Get.off(
                                            () =>
                                                const AdminAssignCoordinatorScreen(),
                                            arguments: {
                                              'startDate':
                                                  c.assignedRoles?[i].startDate,
                                              'id':
                                                  c.assignedRoles?[i].sessionId,
                                              'endDate':
                                                  c.assignedRoles?[i].startDate,
                                              'eventId':
                                                  c.assignedRoles?[i].eventId,
                                              'isFromEventTab': true,
                                              'isFromConfilict': true,
                                              'previousEventId': currentEventId,
                                            },
                                          );
                                        },
                                  child: CustomText(
                                    underline:
                                        c.assignedRoles?[i].eventId != null
                                            ? true
                                            : false,
                                    text:
                                        "${c.assignedRoles?[i].assignedPositionName ?? ""} - ${c.assignedRoles?[i].eventName ?? ""}",
                                    textColor: whiteColor,
                                    textSize: 9,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        isUnderline: isFromViewOpportunity ? false : true,
                        onTap: () {
                      // Get.back();
                      // Get.toNamed(Routes.approvedEventDetailScreen,
                      //     arguments: {'event': eventId, 'index': 2});
                    }, "${c.assignedRoles?.first.assignedPositionName ?? ""} - ${c.assignedRoles?.first.eventName ?? ""}")),
                    DataCell(
                      _buildDataTableCell(
                        "",
                        isDelete: true,
                        onTap: () {
                          sendOpportunityController.scheduledConflictList
                              .remove(c);
                          sendOpportunityController.update();
                        },
                      ),
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  static Widget _buildAssignContractorScheduledConflictDataTable(
      String? eventId, bool isFreelanceEC) {
    final approvedEventController = Get.put(AdminApprovedEventController());

    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          border: TableBorder.all(
            color: whiteColor,
            style: BorderStyle.solid,
            width: 1,
          ),
          headingRowColor: WidgetStateProperty.all(dimGray),
          dataRowMaxHeight: double.infinity,
          columns: [
            DataColumn(
                label: _buildDataTableHeader("Position Name"),
                headingRowAlignment: MainAxisAlignment.center),
            DataColumn(
                label: _buildDataTableHeader("Contractor Name"),
                headingRowAlignment: MainAxisAlignment.center),
            DataColumn(
                label: _buildDataTableHeader("Start Date"),
                headingRowAlignment: MainAxisAlignment.center),
            DataColumn(
                label: _buildDataTableHeader("Assigned Role & Event"),
                headingRowAlignment: MainAxisAlignment.center),
          ],
          rows: approvedEventController.scheduledConflictList
              .map(
                (c) => DataRow(
                  cells: [
                    DataCell(_buildDataTableCell(c.positionName ?? "")),
                    DataCell(_buildDataTableCell(
                        (c.preferredName != null && c.preferredName!.isNotEmpty)
                            ? c.preferredName!
                            : c.name ?? "")),
                    DataCell(_buildDataTableCell(
                        CustomWidgets.formattedStringDateYy(c.date ?? ""))),
                    DataCell(_buildDataTableCell(
                        widget: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < c.assignedRoles!.length; i++)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4.0),
                                child: InkWell(
                                  onTap: isFreelanceEC
                                      ? null
                                      : () async {
                                          if (c.assignedRoles?[i].eventId ==
                                              null) {
                                            return;
                                          }
                                          final currentEventId =
                                              c.assignedRoles?[i].eventId;

                                          CustomWidgets.showLoader();

                                          await Get.put(
                                                  AdminApprovedEventAndPositionsController())
                                              .hitGetActionRequiredDetailApi(
                                                  c.assignedRoles?[i].eventId ??
                                                      "",
                                                  isEventsTab: true,
                                                  hideLoader: false);

                                          CustomWidgets.hideLoader();

                                          // Close the conflict dialog first
                                          Get.back();

                                          // Use Get.off instead of Get.toNamed to replace current route
                                          Get.off(
                                            () =>
                                                const AdminAssignCoordinatorScreen(),
                                            arguments: {
                                              'startDate':
                                                  c.assignedRoles?[i].startDate,
                                              'id':
                                                  c.assignedRoles?[i].sessionId,
                                              'endDate':
                                                  c.assignedRoles?[i].startDate,
                                              'eventId':
                                                  c.assignedRoles?[i].eventId,
                                              'isFromEventTab': true,
                                              'isFromConfilict': true,
                                              'previousEventId': currentEventId,
                                            },
                                          );
                                        },
                                  child: CustomText(
                                    underline: isFreelanceEC
                                        ? false
                                        : c.assignedRoles?[i].eventId != null
                                            ? true
                                            : false,
                                    text:
                                        "${c.assignedRoles?[i].assignedPositionName ?? ""} - ${c.assignedRoles?[i].eventName ?? ""}",
                                    textColor: whiteColor,
                                    textSize: 9,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        isUnderline: false,
                        onTap: () {},
                        "${c.assignedRoles?.first.assignedPositionName ?? ""} - ${c.assignedRoles?.first.eventName ?? ""}")),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  static Widget _buildAlreadyAssignContractorScheduledConflictDataTable(
      String? eventId) {
    final approvedEventController = Get.put(AdminApprovedEventController());

    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          border: TableBorder.all(
            color: whiteColor,
            style: BorderStyle.solid,
            width: 1,
          ),
          headingRowColor: WidgetStateProperty.all(dimGray),
          dataRowMaxHeight: double.infinity,
          columns: [
            DataColumn(
                label: _buildDataTableHeader("Position Name"),
                headingRowAlignment: MainAxisAlignment.center),
            DataColumn(
                label: _buildDataTableHeader("Contractor Name"),
                headingRowAlignment: MainAxisAlignment.center),
            DataColumn(
                label: _buildDataTableHeader("Start Datert"),
                headingRowAlignment: MainAxisAlignment.center),
          ],
          rows: approvedEventController.alreadyAssignedList
              .map(
                (c) => DataRow(
                  cells: [
                    DataCell(_buildDataTableCell(c.positionName ?? "")),
                    DataCell(_buildDataTableCell(
                        (c.preferredName != null && c.preferredName!.isNotEmpty)
                            ? c.preferredName!
                            : c.name ?? "")),
                    DataCell(_buildDataTableCell(
                        CustomWidgets.formattedStringDateYy(c.date ?? ""))),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  // Helper method to build the warning table
  static Widget _buildWarningTable(List<WarningContractor> warning) {
    final sendOpportunityController = Get.put(SendOpportunityController());

    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          // columnSpacing: 20,
          // dataRowMinHeight: 40,
          // dataRowMaxHeight: 60,
          headingRowColor: WidgetStateProperty.all(dimGray),
          border: TableBorder.all(
            color: whiteColor,
            style: BorderStyle.solid,
            width: 1,
          ),
          columns: [
            DataColumn(label: _buildDataTableHeader("Position Name")),
            DataColumn(label: _buildDataTableHeader("Contractor Name")),
            DataColumn(label: _buildDataTableHeader("Start Datehn")),
            DataColumn(label: _buildDataTableHeader("Remove")),
          ],
          rows: sendOpportunityController.warningContractor
              .map(
                (c) => DataRow(
                  cells: [
                    DataCell(_buildDataTableCell(c.positionName ?? "")),
                    DataCell(_buildDataTableCell(
                        (c.preferredName != null && c.preferredName!.isNotEmpty)
                            ? c.preferredName!
                            : c.name ?? "")),
                    DataCell(_buildDataTableCell(
                        CustomWidgets.formattedStringDateYy(
                            c.startDate ?? ""))),
                    DataCell(
                      _buildDataTableCell(
                        "",
                        isDelete: true,
                        onTap: () {
                          sendOpportunityController.warningContractor.remove(c);
                          sendOpportunityController.update();
                        },
                      ),
                    ),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  static Widget _buildAssignContractorWarningTable(
      List<WarningContractor> warning) {
    final approvedEventController = Get.put(AdminApprovedEventController());

    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          // columnSpacing: 20,
          // dataRowMinHeight: 40,
          // dataRowMaxHeight: 60,
          headingRowColor: WidgetStateProperty.all(dimGray),
          border: TableBorder.all(
            color: whiteColor,
            style: BorderStyle.solid,
            width: 1,
          ),
          columns: [
            DataColumn(label: _buildDataTableHeader("Position Name")),
            DataColumn(label: _buildDataTableHeader("Contractor Name")),
            DataColumn(label: _buildDataTableHeader("Start Datekm")),
          ],
          rows: approvedEventController.warningContractor
              .map(
                (c) => DataRow(
                  cells: [
                    DataCell(_buildDataTableCell(c.positionName ?? "")),
                    DataCell(_buildDataTableCell(
                        (c.preferredName != null && c.preferredName!.isNotEmpty)
                            ? c.preferredName!
                            : c.name ?? "")),
                    DataCell(_buildDataTableCell(
                        CustomWidgets.formattedStringDateYy(
                            c.startDate ?? ""))),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  // return Table(
  //   border: TableBorder.all(
  //     color: whiteColor,
  //     style: BorderStyle.solid,
  //     width: 1,
  //   ),
  //   children: [
  //     TableRow(
  //       decoration: const BoxDecoration(
  //         color: dimGray,
  //       ),
  //       children: [
  //         _buildTableHeader("Position Name"),
  //         _buildTableHeader("Contractor Name"),
  //         _buildTableHeader("Start Date"),
  //       ],
  //     ),
  //     ...warning.map((w) => TableRow(
  //           children: [
  //             _buildTableCell(w.positionName ?? ""),
  //             _buildTableCell(w.name ?? ""),
  //             _buildTableCell(w.startDate ?? ""),
  //           ],
  //         )),
  //   ],
  // );

// Helper for table headers
  static Widget _buildTableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Center(
        child: CustomText(
          text: text,
          textColor: whiteColor,
          textSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

// Helper for table cells
  static Widget _buildTableCell(String text,
      {bool isDelete = false, VoidCallback? onTap}) {
    return isDelete
        ? InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(
                child: Image(
                  image: const AssetImage("assets/images/ic_delete_admin.png"),
                  height: 3.5.h,
                ),
              ),
            ),
          )
        : Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: CustomText(
                text: text,
                textColor: whiteColor,
                textSize: 9,
              ),
            ),
          );
  }

  static Widget _buildDataTableHeader(String text) {
    return Center(
      child: CustomText(
        text: text,
        textColor: whiteColor,
        textSize: 10,
        fontWeight: FontWeight.bold,
      ),
    );
  }

// Helper for table cells
  static Widget _buildDataTableCell(String text,
      {bool isDelete = false,
      VoidCallback? onTap,
      bool? isUnderline = false,
      Widget? widget}) {
    return widget ??
        (isDelete
            ? InkWell(
                onTap: onTap,
                child: Center(
                  child: Image(
                    image:
                        const AssetImage("assets/images/ic_delete_admin.png"),
                    height: 3.5.h,
                  ),
                ),
              )
            : InkWell(
                onTap: onTap,
                child: Center(
                  child: CustomText(
                    underline: isUnderline,
                    text: text,
                    textColor: whiteColor,
                    textSize: 9,
                  ),
                ),
              ));
  }
}
