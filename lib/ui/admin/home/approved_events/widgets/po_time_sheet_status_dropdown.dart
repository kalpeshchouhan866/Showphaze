import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_sow_and_po_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/payment_schedule_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class PoTimeSheetStatusDropdown extends StatelessWidget {
  final PositionsDetails positionsDetails;
  final String eventId;
  final String? contractorId;
  final bool isFromContractor;
  PoTimeSheetStatusDropdown(
      {super.key,
      required this.positionsDetails,
      required this.eventId,
      this.contractorId,
      this.isFromContractor = false});

  final UserModel userModel =
      Get.find<Storage>().restoreUserData() ?? UserModel();

  // Convert "auto-approved" → "Auto Approved"
  String formatStatus(String status) {
    // Handle special case for payment-scheduled
    if (status == "payment-scheduled" || status == "paymentscheduled") {
      return "Payment Scheduled";
    }
    return status
        .replaceAll("-", " ")
        .split(" ")
        .map((word) =>
            word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : "")
        .join(" ");
  }

  AdminSowAndPoController adminSowAndPoController =
      Get.put(AdminSowAndPoController());

  void _showPaymentScheduleDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => PaymentScheduleDialog(
        initialDate: DateTime.now(),
        onSave: (DateTime selectedDate) async {
          // Format the DateTime to yyyy-MM-dd string
          final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);

          final payload = {
            "scheduledDate": formattedDate,
          };
          final success =
              await adminSowAndPoController.updatePoPaymentScheduledStatus(
            poId: positionsDetails.latestPODocId?.id ?? '',
            payload: payload,
          );
          if (success) {
            !isFromContractor
                ? await Get.find<AdminApprovedEventAndPositionsController>()
                    .fetchSessionPositions(eventIds: eventId ?? '')
                : await Get.find<AdminApprovedEventAndPositionsController>()
                    .hitGetAssignedContractorsForEventApi(eventId ?? '',
                        isLoading: true);
            // await Get.find<AdminApprovedEventAndPositionsController>()
            //     .fetchSessionPositions(eventIds: eventId ?? '');
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pod = positionsDetails.latestPODocId;

    final bool isDisabled = pod == null;
    final String? rawStatus = pod?.poStatus;
    final String? formattedStatus =
        rawStatus != null ? formatStatus(rawStatus) : null;

    // List of valid dropdown values
    final validStatuses = [
      'Sent',
      'Seen',
      'Approved',
      'Auto Approved',
      'Rejected',
      // 'Payment Scheduled',
      'Paid',
    ];

    // Only use formattedStatus if it matches a valid item
    final dropdownValue =
        formattedStatus != null && validStatuses.contains(formattedStatus)
            ? formattedStatus
            : null;

    return Row(
      children: [
        const CustomText(
          text: "PO/TimeSheet Status:",
          textColor: whiteColor,
          textSize: 10,
          fontWeight: FontWeight.w500,
        ),
        SizedBox(width: 2.w),
        Expanded(
          child: IgnorePointer(
            ignoring: userModel.userRole == 'coordinator' || isDisabled,
            child: Opacity(
              opacity:
                  userModel.userRole == 'coordinator' || isDisabled ? 0.5 : 1,
              child: Container(
                height: 4.5.h,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: pinkColor, width: 1),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton2<String>(
                    isExpanded: true,
                    isDense: true,
                    dropdownStyleData: DropdownStyleData(
                      decoration: BoxDecoration(
                        color: blackColor,
                        border: Border.all(color: pinkColor, width: 1),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    style: const TextStyle(
                      color: whiteColor,
                      fontSize: 10,
                    ),
                    hint: CustomText(
                      text: isDisabled
                          ? "Pending"
                          : (formattedStatus ?? "Select Status"),
                      textColor: whiteColor,
                      textSize: 10,
                    ),
                    value: dropdownValue,
                    items: validStatuses.map((String status) {
                      return DropdownMenuItem<String>(
                        value: status,
                        child: CustomText(
                          text: status,
                          textColor: whiteColor,
                          textSize: 10,
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) async {
                      if (newValue != null) {
                        if (newValue == 'Payment Scheduled') {
                          _showPaymentScheduleDialog(context);
                        } else {
                          final apiValue =
                              newValue.toLowerCase().replaceAll(" ", "-");
                          final payload = {
                            "platform": "app",
                            "status": apiValue,
                          };
                          final success =
                              await adminSowAndPoController.updateSavedPOStatus(
                            eventID: eventId,
                            contractorId: contractorId ?? "",
                            payload: payload,
                          );
                          if (success) {
                            !isFromContractor
                                ? await Get.find<
                                        AdminApprovedEventAndPositionsController>()
                                    .fetchSessionPositions(
                                        eventIds: eventId ?? '')
                                : await Get.find<
                                        AdminApprovedEventAndPositionsController>()
                                    .hitGetAssignedContractorsForEventApi(
                                        eventId ?? '',
                                        isLoading: true);
                          }
                        }
                      }
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

void showPoTimeSheetStatus(List<PoStatusTimestamp> poStatusTimestamp) {
  // final submittedEventsController = Get.put(SubmittedEventsController());

  // Filter and sort the list: only include items with status != null, sorted by updatedAt descending (most recent first)
  List<PoStatusTimestamp> validStatuses =
      poStatusTimestamp.where((e) => e.status != null).toList()
        ..sort((a, b) {
          DateTime? dateA =
              a.updatedAt != null ? DateTime.tryParse(a.updatedAt!) : null;
          DateTime? dateB =
              b.updatedAt != null ? DateTime.tryParse(b.updatedAt!) : null;
          if (dateA == null && dateB == null) return 0;
          if (dateA == null) return 1;
          if (dateB == null) return -1;
          return dateB.compareTo(dateA);
        });
  String _formatStatus(String status) {
    if (status.isEmpty) return status;
    return status
        .split('-')
        .map((word) => word.isNotEmpty
            ? word[0].toUpperCase() + word.substring(1).toLowerCase()
            : word)
        .join(' ');
  }

  showDialog(
      context: Get.context!,
      builder: (context) {
        return Dialog(
          // insetPadding: EdgeInsets.zero,
          child: Container(
            // margin: EdgeInsets.all(24),
            padding: const EdgeInsets.all(12),
            width: double.infinity,
            decoration: BoxDecoration(
              color: blackColor,
              border: Border.all(color: pinkColor),
              borderRadius: BorderRadius.circular(5),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (validStatuses.isEmpty)
                    const CustomText(
                      text: "No status updates available.",
                      textColor: whiteColor,
                      textSize: 12,
                    )
                  else
                    for (var i = 0; i < validStatuses.length; i++)
                      Column(
                        children: [
                          Row(
                            children: [
                              const CustomText(
                                text: "Status: ",
                                textColor: pinkColor,
                                textSize: 10,
                              ),
                              // SizedBox(
                              //   width: 2.w,
                              // ),
                              Expanded(
                                child: CustomText(
                                  text: _formatStatus(
                                      validStatuses[i].status ?? ""),
                                  textColor: whiteColor,
                                  textSize: 10,
                                ),
                              )
                            ],
                          ),
                          Row(
                            children: [
                              const CustomText(
                                text: "At: ",
                                textColor: pinkColor,
                                textSize: 10,
                              ),
                              SizedBox(
                                width: 2.w,
                              ),
                              Expanded(
                                child: CustomText(
                                  text:
                                      CustomWidgets.formattedStringDateAndTime(
                                              validStatuses[i].updatedAt ?? "",
                                              false) ??
                                          "",
                                  textColor: whiteColor,
                                  textSize: 10,
                                ),
                              )
                            ],
                          ),
                          if (i != validStatuses.length - 1)
                            Divider(
                              color: pinkColor,
                              height: 2.h,
                            ),
                        ],
                      )
                ],
              ),
            ),
          ),
        );
      });
}
