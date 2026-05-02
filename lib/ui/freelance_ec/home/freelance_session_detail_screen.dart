import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/multiple_assign_contractor_dialog.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/freelance_ec/model/session_positions_response_model.dart';
import 'package:showphaze/utils/keyboard_dismiss_on_tap.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../network/model/new_request_details_position_list.dart';
import '../../../routes/Routes.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_text_field.dart';
import '../../admin/home/approved_events/controller/admin_approved_event_controller.dart';
import '../../admin/home/approved_events/controller/admin_sow_and_po_controller.dart';
import '../../admin/home/approved_events/helpers/position_header_helper.dart';
import '../../admin/home/approved_events/helpers/position_widget_helper.dart';
import '../../admin/home/approved_events/helpers/session_info_widget_helper.dart';
import '../../admin/home/approved_events/widgets/build_contractor_info.dart';
import '../../admin/widget/add_new_user_dialog.dart';
import '../../admin/widget/custom_alert_dialog.dart';
import '../controller/freelance_events_controller.dart';
import '../widget/freelance_session_filter.dart';

class FreelanceSessionDetailScreen extends StatefulWidget {
  const FreelanceSessionDetailScreen({super.key});

  @override
  State<FreelanceSessionDetailScreen> createState() =>
      _FreelanceSessionDetailScreenState();
}

class _FreelanceSessionDetailScreenState
    extends State<FreelanceSessionDetailScreen> {
  final TextEditingController eventStartDateController =
      TextEditingController();
  final TextEditingController eventEndDateController = TextEditingController();
  final TextEditingController _contractorSearchController =
      TextEditingController();
  DateTime selectedDatePosition = DateTime.now();
  final FreelanceEventsController controller =
      Get.find<FreelanceEventsController>();

  final buildYourEventController = Get.put(BuildYourEventController());

  final approvedEventController = Get.put(AdminApprovedEventController());

  AdminSowAndPoController adminSowAndPoController =
      Get.put(AdminSowAndPoController());

  Map<String, dynamic> arguments = Get.arguments;
  String? sessionId;
  String? eventId;
  var eventData;
  var sessionData;
  String? startDate;
  String? endDates;
  Map<String, bool> expandedMap = {};

  Map<DateTime, bool> dateExpansionStates = {};

  // Track if "Select All" is enabled
  var isAllPositionsSelected = false.obs;

  @override
  void initState() {
    super.initState();
    Get.put(AdminApprovedEventController());
    sessionId = arguments['sessionId'] as String?;
    eventId = arguments['eventId'] as String?;
    eventData = arguments['eventData'];
    sessionData = arguments['sessionData'];
    startDate = arguments['startDate'] as String?;
    endDates = arguments['endDate'] as String?;

    // Clear any previous selections
    WidgetsBinding.instance.addPostFrameCallback((_) {
      buildYourEventController.isAllPositionEnable.value = false;
      buildYourEventController.positionsSelection.clear();

      if (sessionId != null) {
        controller.getSessionPositionDetails(sessionId!, hideLoader: false);
      }
    });
  }

  @override
  void dispose() {
    buildYourEventController.isAllPositionEnable.value = false;
    buildYourEventController.positionsSelection.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: KeyboardDismissOnTap(
        child: CustomBackgroundContainer(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Column(
              children: [
                CommonToolBar(),
                SizedBox(height: 2.h),

                // Event and Session Name
                // Column(
                //   mainAxisAlignment: MainAxisAlignment.center,
                //   crossAxisAlignment: CrossAxisAlignment.center,
                //   children: [
                //     CustomText(
                //       text: eventData?.eventName ?? "",
                //       textColor: whiteColor,
                //     ),
                //     CustomText(
                //       text: "(${sessionData?.sessionName ?? 'Session'})",
                //       fontWeight: FontWeight.w300,
                //       textColor: greenColor,
                //     ),
                //   ],
                // ),
                SessionInfoWidgetHelper.buildCompleteSessionInfo(
                    eventName: eventData.eventName ?? "",
                    sessionName: sessionData.sessionName ?? "",
                    positionsCount: sessionData.positionsCount ?? 0,
                    shiftCount: sessionData.shiftCount ?? 0,
                    startDate: startDate ?? "",
                    endDate: endDates ?? "",
                    eventVenue: eventData.eventVenue ?? "",
                    venueCity: eventData.venueCity ?? "",
                    venueState: eventData.venueState ?? ""),
                SizedBox(height: 1.5.h),

                PositionHeaderHelper.buildPositionsHeaderRow(
                  onAddNewTap:
                      null, // Set to null to hide add button for freelance
                  onFilterTap: (tapDownDetails) {
                    final positions =
                        controller.sessionPositionDetails[sessionId] ?? [];
                    showFreelanceSessionFilterOption(
                      tapDownDetails.globalPosition,
                      positions
                          .map((sp) => PositionsDetails.fromJson(sp.toJson()))
                          .toList(),
                      _contractorSearchController,
                      setState,
                      isFromEventDetail: false,
                    );
                  },
                  onCalendarTap: (tapDownDetails) {
                    _showSessionCalenderFilterOption(
                        tapDownDetails.globalPosition);
                  },
                  filterCount: Get.find<AdminSowAndPoController>().filterCount,
                ),
                SizedBox(height: 1.5.h),
                // Positions Selection Header
                Obx(() {
                  var positions =
                      controller.sessionPositionDetails[sessionId] ?? [];

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Select All Checkbox
                      InkWell(
                        onTap: () {
                          setState(() {
                            bool newValue = !buildYourEventController
                                .isAllPositionEnable.value;
                            buildYourEventController.isAllPositionEnable.value =
                                newValue;

                            if (newValue) {
                              // Select all positions - convert SessionPosition to PositionsDetails
                              buildYourEventController.positionsSelection
                                  .clear();
                              for (var pos in positions) {
                                buildYourEventController.positionsSelection.add(
                                    PositionsDetails.fromJson(pos.toJson()));
                              }
                            } else {
                              // Deselect all
                              buildYourEventController.positionsSelection
                                  .clear();
                            }
                          });
                        },
                        child: Center(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              buildYourEventController.isAllPositionEnable.value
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
                              const CustomText(
                                text: "Select All",
                                textColor: whiteColor,
                                textSize: 12,
                                fontWeight: FontWeight.w300,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Assign Contractor Button (shown when positions selected)
                      if (buildYourEventController.isAllPositionEnable.value ||
                          buildYourEventController
                              .positionsSelection.isNotEmpty)
                        InkWell(
                          onTap: () {
                            if (buildYourEventController
                                .positionsSelection.isEmpty) {
                              CustomWidgets.errorSnackBar(
                                  content: "Please select positions");
                              return;
                            }

                            showMutipleAssignContractorDialog(
                              sessionName: sessionData?.sessionName ?? "",
                              eventId: eventId ?? "",
                              sessionId: sessionId ?? "",
                              isFreelanceEC:
                                  true, // NEW: Set to true for freelance users
                            );
                          },
                          child: const CustomText(
                            text: "Assign Contractor",
                            textColor: pinkColor,
                            textSize: 12,
                            underline: true,
                          ),
                        ),
                    ],
                  );
                }),

                SizedBox(height: 1.5.h),

                // Positions List
                Expanded(child: Obx(() {
                  List<SessionPosition> positions =
                      controller.sessionPositionDetails[sessionId] ?? [];

                  if (positions.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(color: whiteColor),
                    );
                  }

                  Map<DateTime, List<SessionPosition>> groupedPositions = {};
                  for (var position in positions) {
                    DateTime date = DateTime.parse(
                        position.startDate ?? DateTime.now().toString());
                    if (!groupedPositions.containsKey(date)) {
                      groupedPositions[date] = [];
                    }
                    groupedPositions[date]!.add(position);
                  }

                  List<DateTime> sortedDates = groupedPositions.keys.toList()
                    ..sort();

                  return RefreshIndicator(
                    backgroundColor: pinkColor,
                    color: whiteColor,
                    onRefresh: () async {
                      await controller.getSessionPositionDetails(sessionId!,
                          hideLoader: false);
                    },
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: sortedDates.length,
                      itemBuilder: (context, dateIndex) {
                        DateTime date = sortedDates[dateIndex];

                        if (!_hasVisiblePositions(date, groupedPositions)) {
                          return const SizedBox.shrink();
                        }

                        List<SessionPosition> datePositions =
                            groupedPositions[date] ?? [];

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PositionHeaderHelper.buildDateExpansionHeader(
                              date: date.toString(),
                              isExpanded: dateExpansionStates[date] ?? true,
                              onTap: () {
                                setState(() {
                                  dateExpansionStates[date] =
                                      !(dateExpansionStates[date] ?? true);
                                });
                              },
                            ),
                            SizedBox(height: 1.5.h),
                            if (dateExpansionStates[date] ?? true)
                              ListView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: datePositions.length,
                                itemBuilder: (context, posIndex) {
                                  SessionPosition position =
                                      datePositions[posIndex];

                                  if (!_positionMatchesFilters(position)) {
                                    return const SizedBox.shrink();
                                  }
                                  final positionId = position.sId;
                                  bool isExpanded =
                                      expandedMap.containsKey(positionId)
                                          ? expandedMap[positionId]!
                                          : false;

                                  // Check if this position is selected
                                  bool isSelected = buildYourEventController
                                      .positionsSelection
                                      .any((p) => p.sId == positionId);

                                  return GestureDetector(
                                    onTap: () => setState(() {
                                      expandedMap[positionId!] = !isExpanded;
                                    }),
                                    child: Container(
                                      width: double.infinity,
                                      margin: const EdgeInsets.only(bottom: 10),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: whiteColor),
                                        color: position.isBackupPosition == true
                                            ? highlightedColor.withOpacity(0.5)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Column(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                // Position Name with Checkbox
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Row(
                                                        children: [
                                                          PositionWidgetHelper
                                                              .buildPositionName(
                                                                  positionsDetails:
                                                                      position)
                                                          // CustomText(
                                                          //   text:
                                                          //       "${position.positionName ?? 'N/A'}"
                                                          //       "${position.positionOrder != 0 ? ' -${position.positionOrder}' : ''}",
                                                          //   textColor:
                                                          //       whiteColor,
                                                          //   textSize: 10,
                                                          // ),
                                                        ],
                                                      ),
                                                    ),
                                                    // Checkbox
                                                    InkWell(
                                                      onTap: () {
                                                        setState(() {
                                                          if (isSelected) {
                                                            buildYourEventController
                                                                .positionsSelection
                                                                .removeWhere((p) =>
                                                                    p.sId ==
                                                                    positionId);
                                                          } else {
                                                            // Convert SessionPosition to PositionsDetails
                                                            buildYourEventController
                                                                .positionsSelection
                                                                .add(PositionsDetails
                                                                    .fromJson(
                                                                        position
                                                                            .toJson()));
                                                          }

                                                          // Update "All Positions" state
                                                          buildYourEventController
                                                                  .isAllPositionEnable
                                                                  .value =
                                                              buildYourEventController
                                                                      .positionsSelection
                                                                      .length ==
                                                                  positions
                                                                      .length;
                                                        });
                                                      },
                                                      child: isSelected
                                                          ? Image(
                                                              image: const AssetImage(
                                                                  "assets/images/ic_pink_check_box.png"),
                                                              height: 3.h,
                                                            )
                                                          : Container(
                                                              height: 2.5.h,
                                                              width: 2.5.h,
                                                              decoration:
                                                                  BoxDecoration(
                                                                border: Border.all(
                                                                    color:
                                                                        pinkColor),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            4),
                                                              ),
                                                            ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(height: 1.h),

                                                // Time In/Out
                                                CustomText(
                                                  text: position.timeIn ==
                                                              "TBD" ||
                                                          position.timeOut ==
                                                              "TBD"
                                                      ? "${CustomWidgets.formattedStringDates(position.startDate ?? '')} TBD (${position.numberOfHours ?? ''} Hours)"
                                                      : "${CustomWidgets.formattedStringDates(position.startDate ?? '')} ${CustomWidgets.utcToTimezone(position.timeIn ?? '', eventData?.eventTimezone ?? 'UTC')} - ${CustomWidgets.utcToTimezone(position.timeOut ?? '', eventData?.eventTimezone ?? 'UTC')}",
                                                  textColor: whiteColor,
                                                  textSize: isTab() ? 9 : 8,
                                                ),
                                                SizedBox(height: 1.5.h),

                                                // Assigned Contractor
                                                Row(
                                                  children: [
                                                    const CustomText(
                                                      text:
                                                          "Assigned Contractor : ",
                                                      textColor: whiteColor,
                                                      textSize: 10,
                                                    ),
                                                    Expanded(
                                                      child: position
                                                                  .outSourceContractorId !=
                                                              null
                                                          ? buildContractorInfo(
                                                              context,
                                                              position,
                                                              eventId: eventId,
                                                              isFreelanceEC:
                                                                  true,
                                                            )
                                                          : buildContractorInfo(
                                                              context, position,
                                                              isFreelanceEC:
                                                                  true,
                                                              isFlagged: position
                                                                      .isContractorFlagged ??
                                                                  false,
                                                              isRestricted:
                                                                  position.isContractorRestricted ??
                                                                      false,
                                                              eventId: eventId),
                                                    ),
                                                  ],
                                                ),

                                                // Row(
                                                //   children: [
                                                //     const CustomText(
                                                //       text:
                                                //           "Assigned Contractor: ",
                                                //       textColor: whiteColor,
                                                //       textSize: 10,
                                                //     ),
                                                //     Expanded(
                                                //       child: CustomText(
                                                //         text: position
                                                //                     .contractorName !=
                                                //                 null
                                                //             ? (position.userRole ==
                                                //                     "thirdPartyContractor"
                                                //                 ? (position
                                                //                         .outSourceContractorName ??
                                                //                     "Not Assigned")
                                                //                 : (position.preferredName !=
                                                //                             null &&
                                                //                         position
                                                //                             .preferredName!
                                                //                             .isNotEmpty)
                                                //                     ? position
                                                //                         .preferredName!
                                                //                     : position
                                                //                         .contractorName!)
                                                //             : "N/A",
                                                //         textColor:
                                                //             position.contractorName !=
                                                //                     null
                                                //                 ? greenColor
                                                //                 : Colors.grey,
                                                //         textSize: 10,
                                                //       ),
                                                //     ),
                                                //   ],
                                                // ),
                                                SizedBox(height: 0.5.h),

                                                // Breaks
                                                Row(
                                                  children: [
                                                    const CustomText(
                                                      text: "Breaks: ",
                                                      textColor: whiteColor,
                                                      textSize: 10,
                                                    ),
                                                    CustomText(
                                                      text: position
                                                                  .contractorFirstBreak !=
                                                              null
                                                          ? "${CustomWidgets.utcToTimezone(position.contractorFirstBreak ?? '', eventData?.eventTimezone ?? 'UTC')} - ${CustomWidgets.utcToTimezone(position.contractorAfterFirstBreakIn ?? '', eventData?.eventTimezone ?? 'UTC')}"
                                                          : "-",
                                                      textColor: whiteColor,
                                                      textSize: 9,
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(height: 1.h),

                                                // Applied Contractor Rate
                                                Row(
                                                  children: [
                                                    const CustomText(
                                                      text:
                                                          "Applied Contractor Rate: ",
                                                      textColor: pinkColor,
                                                      textSize: 10,
                                                    ),
                                                    CustomText(
                                                      text:
                                                          "\$${position.updatedContractorRate ?? position.positionData?.defaultRate ?? '0'}",
                                                      textColor: whiteColor,
                                                      textSize: 10,
                                                    ),
                                                  ],
                                                ),

                                                // CA Rate (shown only if californiaContractorPO_SOW is true)
                                                if (controller
                                                    .californiaContractorPO_SOW
                                                    .value)
                                                  Row(
                                                    children: [
                                                      const CustomText(
                                                        text: "CA Rate: ",
                                                        textColor: pinkColor,
                                                        textSize: 10,
                                                      ),
                                                      CustomText(
                                                        text:
                                                            "\$${position.californiaContractorRate ?? '0'}",
                                                        textColor: whiteColor,
                                                        textSize: 10,
                                                      ),
                                                    ],
                                                  ),

                                                // Expanded Content
                                                if (isExpanded) ...[
                                                  Divider(
                                                    color: pinkColor,
                                                    height: 2.h,
                                                  ),
                                                  SizedBox(height: 1.h),

                                                  // Contractor Name Field - REPLACE WITH THIS
                                                  const Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: CustomText(
                                                      text: "Contractor:",
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 12,
                                                      textColor: whiteColor,
                                                    ),
                                                  ),
                                                  SizedBox(height: 0.5.h),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: InkWell(
                                                          onTap: () {
                                                            // Clear previous selection and add only this position
                                                            buildYourEventController
                                                                .positionsSelection
                                                                .clear();
                                                            buildYourEventController
                                                                .positionsSelection
                                                                .add(PositionsDetails
                                                                    .fromJson(
                                                                        position
                                                                            .toJson()));

                                                            // Open assign contractor dialog
                                                            showMutipleAssignContractorDialog(
                                                              sessionName:
                                                                  sessionData
                                                                          ?.sessionName ??
                                                                      "",
                                                              eventId:
                                                                  eventId ?? "",
                                                              sessionId:
                                                                  sessionId ??
                                                                      "",
                                                              isFreelanceEC:
                                                                  true, // For freelance users
                                                            );
                                                          },
                                                          child: Container(
                                                            width:
                                                                double.infinity,
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(14),
                                                            decoration:
                                                                BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          5),
                                                              border: Border.all(
                                                                  color:
                                                                      whiteColor),
                                                            ),
                                                            child: CustomText(
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 11,
                                                              text: position
                                                                          .contractorName !=
                                                                      null
                                                                  ? (position.userRole ==
                                                                          "thirdPartyContractor"
                                                                      ? (position
                                                                              .outSourceContractorName ??
                                                                          "Select Contractor")
                                                                      : (position.preferredName != null &&
                                                                              position
                                                                                  .preferredName!.isNotEmpty)
                                                                          ? position
                                                                              .preferredName!
                                                                          : position
                                                                              .contractorName!)
                                                                  : "Select Contractor",
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(width: 1.w),
                                                      // 3-dot menu icon
                                                      InkWell(
                                                        onTapDown: (e) {
                                                          showMenu(
                                                            context: context,
                                                            position:
                                                                RelativeRect
                                                                    .fromLTRB(
                                                              e.globalPosition
                                                                  .dx,
                                                              e.globalPosition
                                                                  .dy,
                                                              e.globalPosition
                                                                  .dx,
                                                              e.globalPosition
                                                                  .dy,
                                                            ),
                                                            items: [
                                                              // Assign New Contractor option
                                                              PopupMenuItem(
                                                                onTap: () {
                                                                  showNewUserAddDialog(
                                                                      title:
                                                                          "Assign Contractor User",
                                                                      btnName:
                                                                          "Assign User",
                                                                      onTap:
                                                                          (payload) async {
                                                                        // Add assignment-specific data to payload
                                                                        payload['isInviteContractor'] =
                                                                            true;
                                                                        payload[
                                                                            'positionIds'] = [
                                                                          {
                                                                            "id":
                                                                                position.sId
                                                                          }
                                                                        ];

                                                                        // Add assignment payload for auto-assignment
                                                                        payload['assignToPositions'] =
                                                                            true;
                                                                        payload['sessionId'] =
                                                                            sessionId;
                                                                        payload['eventId'] =
                                                                            eventId;
                                                                        payload[
                                                                            'positions'] = [
                                                                          {
                                                                            "Id":
                                                                                position.sId,
                                                                            "positionId":
                                                                                position.positionId,
                                                                            "sessionId":
                                                                                sessionId,
                                                                            // "positionDate":
                                                                            //     position.startDate,
                                                                            "isFreelanceEC":
                                                                                true
                                                                          }
                                                                        ];

                                                                        // Call appropriate API method based on contractor type
                                                                        final approvedEventController =
                                                                            Get.find<AdminApprovedEventController>();
                                                                        // bool
                                                                        //     hasEmail =
                                                                        //     (payload['email'] as String?)?.isNotEmpty ??
                                                                        //         false;
                                                                        // bool
                                                                        //     hasPhone =
                                                                        //     (payload['mobile'] as String?)?.isNotEmpty ??
                                                                        //         false;
                                                                        // bool
                                                                        //     isProvisional =
                                                                        //     hasPhone &&
                                                                        //         !hasEmail;
                                                                        // if (isProvisional) {
                                                                        //   // Phone only - use provisional API for 3rd party/outsourced/normal
                                                                        //   await approvedEventController.hitAddContractorAPi(
                                                                        //       payload,
                                                                        //       eventId ?? "",
                                                                        //       isProvisional: true);
                                                                        //   // print(payload);
                                                                        // }

                                                                        bool
                                                                            result =
                                                                            false;
                                                                        if (payload['is3rdParty'] ==
                                                                            true) {
                                                                          String
                                                                              contractorType =
                                                                              payload['contractorType'] ?? "thirdParty";

                                                                          if (contractorType == "outSource" ||
                                                                              contractorType == "thirdParty") {
                                                                            result = await approvedEventController.hitAddOutsourcedContractorApi(payload,
                                                                                eventId ?? "",
                                                                                isFromFreelance: true,
                                                                                sessionId: sessionId);
                                                                          }
                                                                        } else {
                                                                          result = await approvedEventController.hitAddContractorAPi(
                                                                              payload,
                                                                              eventId ?? "",
                                                                              isFromFreelance: true,
                                                                              sessionId: sessionId,
                                                                              isProvisional: false);
                                                                        }

                                                                        // Refresh position details after assignment
                                                                        if (result) {
                                                                          await controller
                                                                              .getSessionPositionDetails(
                                                                            sessionId!,
                                                                            hideLoader:
                                                                                true,
                                                                          );
                                                                        }
                                                                        return result;
                                                                      });
                                                                },
                                                                child:
                                                                    CustomText(
                                                                  text:
                                                                      "Assign New Contractor",
                                                                  textColor:
                                                                      pinkColor,
                                                                  textSize:
                                                                      isTab()
                                                                          ? 4.sp
                                                                          : 8.sp,
                                                                ),
                                                              ),

                                                              if (position.assignedContractor !=
                                                                      null &&
                                                                  position.isGeneratedPo ==
                                                                      false)
                                                                PopupMenuItem(
                                                                  onTap: () {
                                                                    CustomAlertDialog.showAlertDialog(
                                                                        onTap: () {
                                                                          Get.back();
                                                                          final payload =
                                                                              {
                                                                            "Ids":
                                                                                [
                                                                              {
                                                                                "Id": position.sId,
                                                                                "contractorId": position.assignedContractor,
                                                                              }
                                                                            ]
                                                                          };
                                                                          approvedEventController
                                                                              .hitRemoveAssignedContractor(
                                                                            payload,
                                                                            eventId ??
                                                                                "",
                                                                            isFromFreelance:
                                                                                true,
                                                                            sessionId:
                                                                                sessionId ?? "",
                                                                          );
                                                                        },
                                                                        title: "Alert",
                                                                        btnText: "Unassign",
                                                                        subTitle: "Are you sure, you want to remove this contractor from this positon .");
                                                                  },
                                                                  child:
                                                                      CustomText(
                                                                    text:
                                                                        "Unassign Contractor",
                                                                    textColor:
                                                                        pinkColor,
                                                                    textSize: isTab()
                                                                        ? 4.sp
                                                                        : 8.sp,
                                                                  ),
                                                                ),
                                                            ],
                                                          );
                                                        },
                                                        child: const Icon(
                                                          Icons
                                                              .more_vert_rounded,
                                                          color: whiteColor,
                                                          size: 26,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 1.3.h),

                                                  // Assigned By Field
                                                  const Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: CustomText(
                                                      text: "Assigned By:",
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 12,
                                                      textColor: whiteColor,
                                                    ),
                                                  ),
                                                  SizedBox(height: 0.5.h),
                                                  Container(
                                                    width: double.infinity,
                                                    padding:
                                                        const EdgeInsets.all(
                                                            14),
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                      border: Border.all(
                                                          color: whiteColor),
                                                    ),
                                                    child: CustomText(
                                                      textColor: whiteColor,
                                                      textSize: 11,
                                                      text: position
                                                              .assignedByName ??
                                                          "Not Assigned",
                                                    ),
                                                  ),
                                                  SizedBox(height: 1.3.h),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      Expanded(
                                                        child: CustomButton(
                                                            onTap:
                                                                position.isBackupPosition ==
                                                                        true
                                                                    ? null
                                                                    : () {
                                                                        void showDisabledReasonDialog(
                                                                            List<String>
                                                                                reasons) {
                                                                          showDialog(
                                                                            context:
                                                                                context,
                                                                            builder: (context) =>
                                                                                AlertDialog(
                                                                              backgroundColor: blackColor,
                                                                              shape: RoundedRectangleBorder(
                                                                                borderRadius: BorderRadius.circular(15),
                                                                                side: const BorderSide(color: pinkColor, width: 1),
                                                                              ),
                                                                              title: const CustomText(
                                                                                text: "Cannot Generate SOW",
                                                                                textColor: pinkColor,
                                                                                fontWeight: FontWeight.bold,
                                                                                textSize: 16,
                                                                              ),
                                                                              content: Column(
                                                                                mainAxisSize: MainAxisSize.min,
                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                children: reasons
                                                                                    .map((reason) => Padding(
                                                                                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                                                                                          child: Row(
                                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                                            children: [
                                                                                              const CustomText(text: "• ", textColor: whiteColor),
                                                                                              Expanded(
                                                                                                child: CustomText(
                                                                                                  text: reason,
                                                                                                  textColor: whiteColor,
                                                                                                  textSize: 14,
                                                                                                ),
                                                                                              ),
                                                                                            ],
                                                                                          ),
                                                                                        ))
                                                                                    .toList(),
                                                                              ),
                                                                              actions: [
                                                                                CustomButton(
                                                                                  onTap: () => Navigator.pop(context),
                                                                                  title: "OK",
                                                                                  color: pinkColor,
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          );
                                                                        }

                                                                        final contractor =
                                                                            position.assignedContractor;
                                                                        List<String>
                                                                            reasons =
                                                                            [];

                                                                        if (contractor ==
                                                                            null) {
                                                                          reasons
                                                                              .add("No contractor assigned to this position.");
                                                                        } else {
                                                                          if (position.isAgreementAccepted ==
                                                                              false) {
                                                                            reasons.add("Contractor has not accepted the required agreements yet.");
                                                                          }
                                                                          if (position.isGustoApproved ==
                                                                              false) {
                                                                            reasons.add("Contractor is not HR approved.");
                                                                          }
                                                                        }

                                                                        if (reasons
                                                                            .isNotEmpty) {
                                                                          showDisabledReasonDialog(
                                                                              reasons);
                                                                          return;
                                                                        }

                                                                        adminSowAndPoController
                                                                            .sessionId
                                                                            .value = sessionId ?? "";
                                                                        adminSowAndPoController
                                                                            .eventId
                                                                            .value = eventId ?? "";
                                                                        adminSowAndPoController
                                                                            .positionId
                                                                            .value = position
                                                                                .sId ??
                                                                            "";
                                                                        position.assignedContractor !=
                                                                                null
                                                                            ? Get.toNamed(Routes.adminSowAndPoGenerateScreen, arguments: {
                                                                                "isFromFrom": true,
                                                                                "assignedContractor": position.assignedContractor,
                                                                                "isFromFreelance": true,
                                                                              })
                                                                            : null;
                                                                      },
                                                            height: 5.h,
                                                            isElevation: position
                                                                    .isGeneratedSow!
                                                                ? 2
                                                                : 0,
                                                            color: position
                                                                        .isBackupPosition ==
                                                                    true
                                                                ? const Color(
                                                                    0xff4d4d4d)
                                                                : position.assignedContractor !=
                                                                        null
                                                                    ? (position.isAgreementAccepted ==
                                                                                false ||
                                                                            position.isGustoApproved ==
                                                                                false)
                                                                        ? const Color(
                                                                            0xff4d4d4d)
                                                                        : position.isGeneratedSow ==
                                                                                true
                                                                            ? nameColor
                                                                            : pinkColor
                                                                    : const Color(
                                                                        0xff4d4d4d),
                                                            title: position
                                                                        .isGeneratedSow ==
                                                                    true
                                                                ? "Regenerate SOW"
                                                                : "Generate SOW"),
                                                      ),
                                                      if (position
                                                              .isGeneratedSow ==
                                                          true)
                                                        IconButton(
                                                          padding:
                                                              EdgeInsets.zero,
                                                          onPressed: () {
                                                            showAlertDailogSavedByList(
                                                                position.savedBy ??
                                                                    [],
                                                                context,
                                                                eventData
                                                                        ?.eventTimezone ??
                                                                    'UTC');
                                                          },
                                                          icon: const Icon(
                                                            Icons.info_outline,
                                                            color: Colors.white,
                                                          ),
                                                        )
                                                    ],
                                                  ),
                                                  SizedBox(height: 1.3.h),
                                                ],
                                              ],
                                            ),
                                          ),

                                          // Expand/Collapse Button
                                          Container(
                                            width: double.infinity,
                                            decoration: const BoxDecoration(
                                              color: pinkColor,
                                              borderRadius: BorderRadius.only(
                                                bottomLeft: Radius.circular(5),
                                                bottomRight: Radius.circular(5),
                                              ),
                                            ),
                                            child: InkWell(
                                              onTap: () {
                                                setState(() {
                                                  expandedMap[positionId!] =
                                                      !isExpanded;
                                                });
                                              },
                                              child: Center(
                                                child: Icon(
                                                  isExpanded
                                                      ? Icons.keyboard_arrow_up
                                                      : Icons
                                                          .keyboard_arrow_down,
                                                  color: appColor,
                                                  size: 24,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            SizedBox(height: 1.h),
                          ],
                        );
                      },
                    ),
                  );
                })),
              ],
            ),
          ),
        ),
      ),
    );
  }

  showAlertDailogSavedByList(
      List<dynamic> save, BuildContext context, String timeZone) {
    // save.sort((a, b) => b.date.compareTo(a.date));
    save.sort((a, b) => b['date'].compareTo(a['date']));

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: const EdgeInsets.symmetric(horizontal: 15),
          backgroundColor: Colors.transparent,
          content: Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < save.length; i++) ...[
                    Row(
                      children: [
                        const CustomText(
                          text: "Saved by: ",
                          textColor: greenColor,
                          textSize: 12,
                        ),
                        CustomText(
                          text: save[i]['name'] ?? 'N/A',
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const CustomText(
                          text: "Saved at: ",
                          textColor: greenColor,
                          textSize: 9,
                        ),
                        CustomText(
                          text: CustomWidgets.utcToLocalInMDYT(save[i]['date']),
                          textColor: whiteColor,
                          textSize: 9,
                        ),
                      ],
                    ),
                    if (i != save.length - 1) const Divider(color: pinkColor),
                  ]
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showSessionCalenderFilterOption(dynamic offset) {
    showMenu(
      color: blackColor,
      context: context,
      position:
          RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
      items: [
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () {
                  _selectDatePositionCalender(
                      context, true, startDate, endDates);
                },
                child: CustomTextField(
                  maxLines: 1,
                  controller: eventStartDateController,
                  hintText: "MM/DD/YYYY",
                  suffixIcon: 'assets/images/ic_calender.png',
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  enabled: false,
                  heading: "Start Date  ",
                ),
              )
            ],
          ),
        ),
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 1.h),
              InkWell(
                onTap: () {
                  _selectDatePositionCalender(
                      context, false, startDate, endDates);
                },
                child: CustomTextField(
                  maxLines: 1,
                  controller: eventEndDateController,
                  hintText: "MM/DD/YYYY",
                  suffixIcon: 'assets/images/ic_calender.png',
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  enabled: false,
                  heading: "End Date  ",
                ),
              )
            ],
          ),
        ),
        PopupMenuItem(
          enabled: false,
          child: Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: () {
                setState(() {
                  eventStartDateController.clear();
                  eventEndDateController.clear();
                });
              },
              child: const CustomText(
                text: "Clear",
                textColor: pinkColor,
                textSize: 11,
              ),
            ),
          ),
        ),
      ],
    );
  }

  DateTime? parseDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return null;
    }

    try {
      return DateTime.parse(dateTimeString);
    } catch (e) {
      log('Error parsing date: $e');
      return null;
    }
  }

  Future<void> _selectDatePositionCalender(
    BuildContext context,
    bool fromDate,
    startDate,
    endDates,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: parseDateTime(startDate.toString()) ?? DateTime.now(),
      firstDate: parseDateTime(startDate.toString()) ?? DateTime.now(),
      lastDate: parseDateTime(endDates.toString()) ?? DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        selectedDatePosition = picked;
        if (fromDate) {
          eventStartDateController.text = CustomWidgets.formattedStringDateYy(
            selectedDatePosition.toIso8601String(),
          );
        } else {
          eventEndDateController.text = CustomWidgets.formattedStringDateYy(
            selectedDatePosition.toIso8601String(),
          );
        }
      });
    }
  }

  String getContractorDisplayName(dynamic contractor) {
    // If contractor is a String (contractorId), return empty or handle differently
    if (contractor is String) {
      return '';
    }

    // If contractor is null, return empty
    if (contractor == null) {
      return '';
    }

    // Check if preferredName exists and is not empty
    if (contractor.preferredName != null &&
        contractor.preferredName!.isNotEmpty) {
      return contractor.preferredName!;
    }

    // Check if contractorName exists and is not empty
    if (contractor.contractorName != null &&
        contractor.contractorName!.isNotEmpty) {
      return contractor.contractorName!;
    }

    // Fall back to firstName and lastName logic
    return "${contractor.firstName ?? ''} ${contractor.lastName ?? ''}".trim();
  }

  bool _positionMatchesFilters(SessionPosition position) {
    DateFormat dateFormat1 = DateFormat('E MM/dd/yyyy');
    DateFormat dateFormat2 = DateFormat('yyyy-MM-dd');

    DateTime? positionStartDate;
    try {
      positionStartDate = position.startDate != null
          ? dateFormat1.parse(position.startDate!)
          : null;
    } catch (e) {
      positionStartDate = position.startDate != null
          ? dateFormat2.parse(position.startDate!)
          : null;
    }

    DateTime? filterStartDate = eventStartDateController.text.isNotEmpty
        ? dateFormat1.parse(eventStartDateController.text)
        : null;
    DateTime? filterEndDate = eventEndDateController.text.isNotEmpty
        ? dateFormat1.parse(eventEndDateController.text)
        : null;

    bool matchesDate = true;
    if (positionStartDate != null) {
      if (filterStartDate != null && filterEndDate != null) {
        matchesDate = (positionStartDate.isAfter(filterStartDate) ||
                positionStartDate.isAtSameMomentAs(filterStartDate)) &&
            (positionStartDate.isBefore(filterEndDate) ||
                positionStartDate.isAtSameMomentAs(filterEndDate));
      } else if (filterStartDate != null) {
        matchesDate = positionStartDate.isAfter(filterStartDate) ||
            positionStartDate.isAtSameMomentAs(filterStartDate);
      } else if (filterEndDate != null) {
        matchesDate = positionStartDate.isBefore(filterEndDate) ||
            positionStartDate.isAtSameMomentAs(filterEndDate);
      }
    }

    bool matchesPosition =
        Get.find<AdminSowAndPoController>().filterPositionName.value.isEmpty ||
            position.positionName ==
                Get.find<AdminSowAndPoController>().filterPositionName.value;

    bool matchesContractor = Get.find<AdminSowAndPoController>()
            .filterContractorName
            .value
            .isEmpty ||
        (position.contractorName != null &&
            ((position.userRole == "thirdPartyContractor"
                    ? position.outSourceContractorName
                    : (position.preferredName != null &&
                            position.preferredName!.isNotEmpty
                        ? position.preferredName
                        : position.contractorName)) ==
                Get.find<AdminSowAndPoController>()
                    .filterContractorName
                    .value));

    if (Get.find<AdminSowAndPoController>()
            .filterPositionName
            .value
            .isNotEmpty &&
        Get.find<AdminSowAndPoController>()
            .filterContractorName
            .value
            .isNotEmpty) {
      return matchesPosition && matchesContractor && matchesDate;
    } else if (Get.find<AdminSowAndPoController>()
        .filterPositionName
        .value
        .isNotEmpty) {
      return matchesPosition && matchesDate;
    } else if (Get.find<AdminSowAndPoController>()
        .filterContractorName
        .value
        .isNotEmpty) {
      return matchesContractor && matchesDate;
    } else {
      return matchesDate;
    }
  }

  bool _hasVisiblePositions(
      DateTime date, Map<DateTime, List<SessionPosition>> groupedPositions) {
    return groupedPositions[date]?.any((position) {
          return _positionMatchesFilters(position);
        }) ??
        false;
  }
}
