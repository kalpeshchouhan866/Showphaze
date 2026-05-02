import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/admin/home/approved_events/reimbursement_detail_screen.dart';
import 'package:showphaze/ui/admin/home/approved_events/deduction_detail_screen.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';

import '../../../../network/model/admin_model/reimbursement_deduction_model.dart';
import '../../../../network/model/new_request_details_position_list.dart';
import '../../../../routes/Routes.dart';
import '../approved_events/controller/admin_approved_event_and_positions_controller.dart';
import '../approved_events/controller/reimbursement_deduction_controller.dart';
import '../approved_events/controller/travel_day_controller.dart';
import '../approved_events/travel_day_screen.dart';
import '../estimate/controller/estimateController.dart';
import '../new_request/controllers/new_request_positions.dart';

class PositionActionsPopupHelper {
  static void showPopup({
    required BuildContext context,
    required Offset tapPosition,
    required PositionsDetails positionsDetails,
    required String? eventId,
    String? sessionId,
  }) {
    // Extract contractor name
    String? contractorName;
    if (positionsDetails.assignedContractor != null) {
      contractorName = positionsDetails.assignedContractor!.preferredName ??
          '${positionsDetails.assignedContractor!.firstName ?? ''} ${positionsDetails.assignedContractor!.lastName ?? ''}'
              .trim();
      if (contractorName!.isEmpty) contractorName = null;
    }
    final isProvisionalContractor =
        positionsDetails.outSourceContractorId != null
            ? positionsDetails.outSourceContractorId?.isProvisionalContractor ??
                false
            : positionsDetails.assignedContractor?.isProvisionalContractor ??
                false;

    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        tapPosition.dx,
        tapPosition.dy,
        tapPosition.dx,
        tapPosition.dy,
      ),
      color: blackColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: pinkColor, width: 1),
      ),
      items: [
        PopupMenuItem(
          onTap: () {
            Get.put(AdminApprovedEventAndPositionsController());
            if (positionsDetails.traveldayDetails != null) {
              final travelDayController = Get.put(TravelDayController());
              Get.toNamed(
                Routes.travelDayScreen,
                arguments: {
                  'eventId': eventId,
                  'positionId': positionsDetails.sId,
                  'positionName': positionsDetails.positionName,
                  'contractorName': contractorName,
                  'positionStartDate':
                      DateTime.tryParse(positionsDetails.startDate ?? ''),
                  'traveldayDetails': {
                    'travelDayType':
                        positionsDetails.traveldayDetails!.travelDayType,
                    'numberOfDays':
                        positionsDetails.traveldayDetails!.numberOfDays,
                    'note': positionsDetails.traveldayDetails!.note,
                    'travelDetails':
                        positionsDetails.traveldayDetails!.travelDetails
                            ?.map((e) => {
                                  'date': e.date,
                                  'rate': e.rate,
                                  'customRateValue': e.customRateValue,
                                  'chargesAppliesTo': e.chargesAppliesTo,
                                  'customRateType': e.customRateType,
                                })
                            .toList(),
                  },
                  'isEditMode': true,
                },
              )?.then((_) {
                if (travelDayController.isDataModified.value) {
                  final estimateController = Get.put(Estimatecontroller());
                  final newRequestPositionsController =
                      Get.put(NewRequestPositionsController());
                  final adminApprovedEventAndPositionsController =
                      Get.put(AdminApprovedEventAndPositionsController());

                  travelDayController.isDataModified.value =
                      false; // Reset flag
                  adminApprovedEventAndPositionsController
                      .fetchSessionPositions(eventIds: eventId ?? '');
                  newRequestPositionsController
                      .hitGetSessionPositions(sessionId ?? '');
                  estimateController.hitGetSessionsApi(eventIds: eventId ?? "");
                  // hitGetSessionPositions(); // Refresh the list
                }
              });
            } else {
              final travelDayController = Get.put(TravelDayController());
              Get.toNamed(
                Routes.travelDayScreen,
                arguments: {
                  'contractorName': contractorName,
                  'positionName': positionsDetails.positionName,
                  'contractorId': positionsDetails.assignedContractor?.id,
                  'eventId': eventId,
                  'positionId': positionsDetails.sId,
                  'positionStartDate': positionsDetails.startDate,
                  'isEditMode': true,
                },
              )?.then((_) {
                if (travelDayController.isDataModified.value) {
                  final estimateController = Get.put(Estimatecontroller());
                  final newRequestPositionsController =
                      Get.put(NewRequestPositionsController());
                  final adminApprovedEventAndPositionsController =
                      Get.put(AdminApprovedEventAndPositionsController());
                  travelDayController.isDataModified.value =
                      false; // Reset flag
                  adminApprovedEventAndPositionsController
                      .fetchSessionPositions(eventIds: eventId ?? '');

                  estimateController.hitGetSessionsApi(eventIds: eventId ?? "");
                  // newRequestPositionsController.hitGetSessionPositions(id ?? '');
                  newRequestPositionsController
                      .hitGetSessionPositions(sessionId ?? '');
                  // hitGetSessionPositions(); // Refresh the list
                }
              });
            }
          },
          child: const CustomText(
            text: "Add Travel Days",
            textColor: whiteColor,
            textSize: 12,
          ),
        ),
        if (!isProvisionalContractor)
          PopupMenuItem(
            onTap: () {
              final reimbursementDeductionController =
                  Get.put(ReimbursementDeductionController());
              Get.toNamed(
                Routes.reimbursementDetailScreen,
                arguments: {
                  'contractorName': contractorName,
                  'positionName': positionsDetails.positionName,
                  'contractorId': positionsDetails.assignedContractor?.id,
                  'eventId': eventId,
                  'positionId': positionsDetails.sId,
                  'isNewDraft': true,
                  'fetchOnInit': true, // Flag to fetch data on screen init
                  'positionStartDate': positionsDetails.startDate,
                },
              )?.then((_) {
                if (reimbursementDeductionController.isDataModified.value) {
                  final estimateController = Get.put(Estimatecontroller());
                  final newRequestPositionsController =
                      Get.put(NewRequestPositionsController());
                  final adminApprovedEventAndPositionsController =
                      Get.put(AdminApprovedEventAndPositionsController());
                  reimbursementDeductionController.isDataModified.value =
                      false; // Reset flag
                  adminApprovedEventAndPositionsController
                      .fetchSessionPositions(eventIds: eventId ?? '');
                  newRequestPositionsController
                      .hitGetSessionPositions(sessionId ?? '');
                  estimateController.hitGetSessionsApi(eventIds: eventId ?? "");
                }
              });
            },
            child: const CustomText(
              text: "Add Reimbursement",
              textColor: whiteColor,
              textSize: 12,
            ),
          ),
        if (!isProvisionalContractor)
          PopupMenuItem(
            onTap: () {
              final reimbursementDeductionController =
                  Get.put(ReimbursementDeductionController());
              Get.toNamed(
                Routes.deductionDetailScreen,
                arguments: {
                  'contractorName': contractorName,
                  'contractorId': positionsDetails.assignedContractor?.id,
                  'eventId': eventId,
                  'positionId': positionsDetails.sId,
                  'isNewDraft': true,
                  'deductions': <DeductionModel>[],
                  'positionStartDate': positionsDetails.startDate,
                  'positionName': positionsDetails.positionName,
                  // 'fetchOnInit': true, // Flag to fetch data on screen init
                },
              )?.then((_) {
                if (reimbursementDeductionController.isDataModified.value) {
                  final estimateController = Get.put(Estimatecontroller());
                  final newRequestPositionsController =
                      Get.put(NewRequestPositionsController());
                  final adminApprovedEventAndPositionsController =
                      Get.put(AdminApprovedEventAndPositionsController());
                  reimbursementDeductionController.isDataModified.value =
                      false; // Reset flag
                  adminApprovedEventAndPositionsController
                      .fetchSessionPositions(eventIds: eventId ?? '');
                  newRequestPositionsController
                      .hitGetSessionPositions(sessionId ?? '');
                  estimateController.hitGetSessionsApi(eventIds: eventId ?? "");
                  // hitGetSessionPositions(); // Refresh the list
                }
              });
            },
            child: const CustomText(
              text: "Add Deduction",
              textColor: whiteColor,
              textSize: 12,
            ),
          ),
      ],
    );
  }
}
