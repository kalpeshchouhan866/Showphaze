import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/admin/create_event/multiple_positions_update.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/controller/send_opportunity_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import '../controller/travel_day_controller.dart';
import 'action_button_helper.dart';
import 'checkbox_helper.dart';

class PositionActionsHelper {
  /// Complete Position Actions Row with Select All and Action Buttons
  /// Includes: Select All, Travel Day, Send Opp, Manage, Delete
  static Widget buildCompleteActionsRow({
    required BuildContext context,
    required BuildYourEventController buildYourEventController,
    required SendOpportunityController sendOpportunityController,
    required List<PositionsDetails> positionsDetailsList,
    required EventData eventData,
    required SessionData sessionData,
    required String? eventId,
    required String? sessionId,
    required VoidCallback onDeletePositions,
    required VoidCallback onUpdateSelectedPositions,
    required VoidCallback setState,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Select All Checkbox
        CheckboxHelper.buildSelectAllCheckbox(
          isAllSelected: buildYourEventController.isAllPositionEnable,
          onTap: () {
            setState();
            bool newValue = !buildYourEventController.isAllPositionEnable.value;
            buildYourEventController.isAllPositionEnable.value = newValue;

            if (newValue) {
              sendOpportunityController.positionIdList.addAll(
                  positionsDetailsList.where((e) =>
                      !sendOpportunityController.positionIdList.contains(e)));
            } else {
              sendOpportunityController.positionIdList.clear();
            }
          },
        ),

        // Action Buttons (when positions are selected)
        if (buildYourEventController.isAllPositionEnable.value ||
            positionsDetailsList
                .where(
                    (e) => sendOpportunityController.positionIdList.contains(e))
                .isNotEmpty)
          Row(
            children: [
              // Travel Day Button
              if (!sendOpportunityController.positionIdList
                  .any((position) => position.isBackupPosition == true))
                buildTravelDayButton(
                  context: context,
                  sendOpportunityController: sendOpportunityController,
                  eventData: eventData,
                  sessionData: sessionData,
                  eventId: eventId,
                  onUpdateSelectedPositions: onUpdateSelectedPositions,
                ),
              if (!sendOpportunityController.positionIdList
                  .any((position) => position.isBackupPosition == true))
                SizedBox(width: 2.w),

              // Send Opportunity Button
              buildSendOpportunityButton(
                sessionId: sessionId,
                eventData: eventData,
                sessionData: sessionData,
                sendOpportunityController: sendOpportunityController,
              ),
              SizedBox(width: 3.w),

              // Manage Positions Widget
              buildManagePositionsWidget(
                positionIdList: sendOpportunityController.positionIdList,
                sessionData: sessionData,
                eventId: eventId,
              ),
              SizedBox(width: 3.w),

              // Delete Button
              ActionButtonHelper.buildDeleteButton(
                onTap: () {
                  CustomAlertDialog.showDelayedDeleteDialog(
                    color: redColor,
                    onTap: onDeletePositions,
                    title: "Warning",
                    subTitle:
                        "Are you sure, you want to delete these selected positions?",
                  );
                },
              ),
            ],
          ),
      ],
    );
  }

  /// Travel Day Button (Standalone)
  static Widget buildTravelDayButton({
    required BuildContext context,
    required SendOpportunityController sendOpportunityController,
    required EventData eventData,
    required SessionData sessionData,
    required String? eventId,
    required VoidCallback onUpdateSelectedPositions,
  }) {
    return ActionButtonHelper.buildTextLinkButton(
      text: "Add Travel Day",
      onTap: () => _handleTravelDayAction(
        context: context,
        sendOpportunityController: sendOpportunityController,
        eventData: eventData,
        sessionData: sessionData,
        eventId: eventId,
        onUpdateSelectedPositions: onUpdateSelectedPositions,
      ),
    );
  }

  /// Send Opportunity Button (Standalone)
  static Widget buildSendOpportunityButton({
    required String? sessionId,
    required EventData eventData,
    required SessionData sessionData,
    required SendOpportunityController sendOpportunityController,
  }) {
    return ActionButtonHelper.buildTextLinkButton(
      text: "Send Opp.",
      onTap: () {
        Get.toNamed(Routes.adminSendOppurtunityScreen, arguments: {
          'sessionId': sessionId,
          'eventId': eventData.sId,
          'isMultipleOpportunity': true,
          'eventName': eventData.eventName,
          'eventTimeZone': eventData.eventTimeZone,
          'sessionName': sessionData.sessionName,
          'positionIdList': sendOpportunityController.positionIdList,
        });
      },
    );
  }

  static Widget buildManagePositionsWidgetSimple({
    required List<PositionsDetails> selectedPositions,
    required SessionData sessionData,
    required String? eventId,
    void Function(VoidCallback defaultOnTap)? wrapOnTap,
  }) {
    return AdminManagePositions(
      listOfPositions: selectedPositions as List<dynamic>,
      listOfSessions: [sessionData],
      isFromNewReuest: false,
      isFromEstimate: true, // Set to true for estimate screen
      isFromEvents: true,
      wrapOnTap: wrapOnTap,
      eventId: eventId,
      eventStartDate: Get.find<AdminApprovedEventAndPositionsController>()
              .newRequestDetailModel
              .value
              .eventData
              ?.eventStart ??
          "",
      eventEndDate: Get.find<AdminApprovedEventAndPositionsController>()
              .newRequestDetailModel
              .value
              .eventData
              ?.eventEnd ??
          "",
      eventTimeZone: Get.find<AdminApprovedEventAndPositionsController>()
              .newRequestDetailModel
              .value
              .eventData
              ?.eventTimeZone ??
          "",
    );
  }

  /// Manage Positions Widget (Standalone)
  static Widget buildManagePositionsWidget({
    required SessionData sessionData,
    required String? eventId,
    required RxList<PositionsDetails> positionIdList,
    void Function(VoidCallback defaultOnTap)? wrapOnTap,
  }) {
    return AdminManagePositions(
      listOfPositions: positionIdList as List<dynamic>,
      listOfSessions: [sessionData],
      isFromNewReuest: false,
      isFromEstimate: false,
      isFromEvents: true,
      wrapOnTap: wrapOnTap,
      eventId: eventId,
      eventStartDate: Get.find<AdminApprovedEventAndPositionsController>()
              .newRequestDetailModel
              .value
              .eventData
              ?.eventStart ??
          "",
      eventEndDate: Get.find<AdminApprovedEventAndPositionsController>()
              .newRequestDetailModel
              .value
              .eventData
              ?.eventEnd ??
          "",
      eventTimeZone: Get.find<AdminApprovedEventAndPositionsController>()
              .newRequestDetailModel
              .value
              .eventData
              ?.eventTimeZone ??
          "",
    );
  }

  /// Handle Travel Day Action (Internal)
  static void _handleTravelDayAction({
    required BuildContext context,
    required SendOpportunityController sendOpportunityController,
    required EventData eventData,
    required SessionData sessionData,
    required String? eventId,
    required VoidCallback onUpdateSelectedPositions,
  }) {
    final travelDayController = Get.put(TravelDayController());

    if (sendOpportunityController.positionIdList.length > 1) {
      // Multiple positions
      _navigateToTravelDayMultiple(
        eventId: eventId,
        eventData: eventData,
        sessionData: sessionData,
        sendOpportunityController: sendOpportunityController,
        travelDayController: travelDayController,
        onUpdateSelectedPositions: onUpdateSelectedPositions,
      );
    } else if (sendOpportunityController.positionIdList.length == 1) {
      // Single position
      _navigateToTravelDaySingle(
        eventId: eventId,
        positionsDetails: sendOpportunityController.positionIdList.first,
        travelDayController: travelDayController,
        onUpdateSelectedPositions: onUpdateSelectedPositions,
      );
    } else {
      CustomWidgets.errorSnackBar(
          content: "Please select at least one position");
    }
  }

  /// Navigate to Travel Day (Multiple Positions)
  static void _navigateToTravelDayMultiple({
    required String? eventId,
    required EventData eventData,
    required SessionData sessionData,
    required SendOpportunityController sendOpportunityController,
    required TravelDayController travelDayController,
    required VoidCallback onUpdateSelectedPositions,
  }) {
    Get.toNamed(Routes.travelDayScreen, arguments: {
      'eventId': eventId,
      'positionIdList': sendOpportunityController.positionIdList,
      'isMultiplePosition': true,
      'eventName': eventData.eventName,
      'eventTimeZone': eventData.eventTimeZone,
      'sessionName': sessionData.sessionName,
      'isEditMode': true
    })?.then((_) async {
      if (travelDayController.isDataModified.value) {
        travelDayController.isDataModified.value = false;
        await Get.find<AdminApprovedEventAndPositionsController>()
            .fetchSessionPositions(eventIds: eventId ?? '');
        onUpdateSelectedPositions();
      }
    });
  }

  /// Navigate to Travel Day (Single Position)
  static void _navigateToTravelDaySingle({
    required String? eventId,
    required PositionsDetails positionsDetails,
    required TravelDayController travelDayController,
    required VoidCallback onUpdateSelectedPositions,
  }) {
    Get.toNamed(
      Routes.travelDayScreen,
      arguments: {
        'eventId': eventId,
        'positionId': positionsDetails.sId,
        'positionName': positionsDetails.positionName,
        'contractorName': (positionsDetails.assignedContractor?.preferredName !=
                    null &&
                positionsDetails.assignedContractor!.preferredName!.isNotEmpty)
            ? positionsDetails.assignedContractor!.preferredName
            : '${positionsDetails.assignedContractor?.firstName ?? ''} ${positionsDetails.assignedContractor?.lastName ?? ''}'
                .trim(),
        'positionStartDate':
            DateTime.tryParse(positionsDetails.startDate ?? ''),
        'traveldayDetails': positionsDetails.traveldayDetails != null
            ? {
                'travelDayType':
                    positionsDetails.traveldayDetails!.travelDayType,
                'numberOfDays': positionsDetails.traveldayDetails!.numberOfDays,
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
              }
            : null,
        'isEditMode': true
      },
    )?.then((_) async {
      if (travelDayController.isDataModified.value) {
        travelDayController.isDataModified.value = false;
        await Get.find<AdminApprovedEventAndPositionsController>()
            .fetchSessionPositions(eventIds: eventId ?? '');
        onUpdateSelectedPositions();
      }
    });
  }

  static Widget buildTravelDayButtonSimple({
    required BuildContext context,
    required List<PositionsDetails> selectedPositions,
    required EventData eventData,
    required SessionData sessionData,
    required String? eventId,
    required VoidCallback onUpdateSelectedPositions,
    VoidCallback? onTap,
  }) {
    return ActionButtonHelper.buildTextLinkButton(
      text: "Add Travel Day",
      onTap: onTap ??
          () => handleTravelDayActionSimple(
                context: context,
                selectedPositions: selectedPositions,
                eventData: eventData,
                sessionData: sessionData,
                eventId: eventId,
                onUpdateSelectedPositions: onUpdateSelectedPositions,
              ),
    );
  }

  /// Handle Travel Day Action (Simple version without SendOpportunityController)
  static void handleTravelDayActionSimple({
    required BuildContext context,
    required List<PositionsDetails> selectedPositions,
    required EventData eventData,
    required SessionData sessionData,
    required String? eventId,
    required VoidCallback onUpdateSelectedPositions,
  }) {
    final travelDayController = Get.put(TravelDayController());

    if (selectedPositions.length > 1) {
      // Multiple positions
      _navigateToTravelDayMultipleSimple(
        eventId: eventId,
        eventData: eventData,
        sessionData: sessionData,
        selectedPositions: selectedPositions,
        travelDayController: travelDayController,
        onUpdateSelectedPositions: onUpdateSelectedPositions,
      );
    } else if (selectedPositions.length == 1) {
      // Single position
      _navigateToTravelDaySingle(
        eventId: eventId,
        positionsDetails: selectedPositions.first,
        travelDayController: travelDayController,
        onUpdateSelectedPositions: onUpdateSelectedPositions,
      );
    } else {
      CustomWidgets.errorSnackBar(
          content: "Please select at least one position");
    }
  }

  /// Navigate to Travel Day (Multiple Positions - Simple version)
  static void _navigateToTravelDayMultipleSimple({
    required String? eventId,
    required EventData eventData,
    required SessionData sessionData,
    required List<PositionsDetails> selectedPositions,
    required TravelDayController travelDayController,
    required VoidCallback onUpdateSelectedPositions,
  }) {
    Get.toNamed(Routes.travelDayScreen, arguments: {
      'eventId': eventId,
      'positionIdList': selectedPositions,
      'isMultiplePosition': true,
      'eventName': eventData.eventName,
      'eventTimeZone': eventData.eventTimeZone,
      'sessionName': sessionData.sessionName,
      'isEditMode': true
    })?.then((_) async {
      if (travelDayController.isDataModified.value) {
        travelDayController.isDataModified.value = false;
        await Get.find<AdminApprovedEventAndPositionsController>()
            .fetchSessionPositions(eventIds: eventId ?? '');
        onUpdateSelectedPositions();
      }
    });
  }
}
