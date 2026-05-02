import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_sow_and_po_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/helpers/position_header_helper.dart';
import 'package:showphaze/ui/admin/home/approved_events/helpers/position_widget_helper.dart';
import 'package:showphaze/ui/admin/home/approved_events/helpers/session_info_widget_helper.dart';
import 'package:showphaze/ui/admin/home/helper/position_badge_helper.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class AdminReportedPositionsScreen extends StatefulWidget {
  const AdminReportedPositionsScreen({super.key});

  @override
  State<AdminReportedPositionsScreen> createState() =>
      _AdminReportedPositionsScreenState();
}

class _AdminReportedPositionsScreenState
    extends State<AdminReportedPositionsScreen> {
  AdminSowAndPoController adminSowAndPoController =
      Get.put(AdminSowAndPoController());

  // final submittedEventsController = Get.put(SubmittedEventsController());
  NewRequestDetailModel event = NewRequestDetailModel();

  Map<String, dynamic> arguments = Get.arguments;
  String? startDate;
  String? endDates;
  String? id;
  String? eventId;
  Map<String, bool> dateExpansionStates = {};
  Map<String, bool> expandedMap = {};

  @override
  void initState() {
    super.initState();
    startDate = arguments['startDate'] as String?;
    endDates = arguments['endDate'] as String?;
    id = arguments['id'] as String?;
    eventId = arguments['eventId'] as String?;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<AdminApprovedEventAndPositionsController>()
          .hitGetActionRequiredDetailApi(eventId ?? '', isEventsTab: true);
    });
    // submittedEventsController.sessionId.value = id!;
    // submittedEventsController.hitGetSpecificEventApi();
  }

  Map<String, List<PositionsDetails>> groupByDate(
      List<PositionsDetails> positionDataList) {
    final Map<String, List<PositionsDetails>> groupedMap = {};

    for (var model in positionDataList) {
      String startDate = model.startDate ?? "";

      // If the date doesn't exist in the map, create an entry for it
      if (!groupedMap.containsKey(startDate)) {
        groupedMap[startDate] = [];
      }

      // Add the model to the list corresponding to its startDate
      groupedMap[startDate]?.add(model);
    }

    return groupedMap;
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      EventData eventData = Get.find<AdminApprovedEventAndPositionsController>()
              .newRequestDetailModel
              .value
              .eventData ??
          EventData();
      SessionData sessionData =
          Get.find<AdminApprovedEventAndPositionsController>()
                  .newRequestDetailModel
                  .value
                  .sessionData
                  ?.where((element) => element.sId == id)
                  .first ??
              SessionData();
      List<PositionsDetails> positionsDetailsList =
          Get.find<AdminApprovedEventAndPositionsController>()
                  .sessionPositions[id] ??
              [];
      positionsDetailsList.sort((a, b) {
        // Compare by date first to maintain grouping
        int dateComparison = (a.startDate ?? '').compareTo(b.startDate ?? '');
        if (dateComparison != 0) {
          return dateComparison;
        }

        // Then by position name
        int nameComp = (a.positionName ?? '').compareTo(b.positionName ?? '');
        if (nameComp != 0) return nameComp;

        // Finally by position order
        return (a.positionOrder ?? 0).compareTo(b.positionOrder ?? 0);
      });

      // Group positions by date
      final groupedPositions = groupByDate(positionsDetailsList);
      List<String> sortedDates = groupedPositions.keys.toList()..sort();

      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomWidgets.noAppBar(),
        body: CustomBackgroundContainer(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                children: [
                  CommonToolBar(),
                  SizedBox(
                    height: 2.h,
                  ),
                  SessionInfoWidgetHelper.buildCompleteSessionInfo(
                    eventName: eventData.eventName ?? "",
                    sessionName: sessionData.sessionName ?? "",
                    positionsCount: sessionData.positionsCount ?? 0,
                    shiftCount: sessionData.shiftCount ?? 0,
                    startDate: startDate ?? "",
                    endDate: endDates ?? "",
                    eventVenue: eventData.eventVenue ?? "",
                    venueCity: eventData.venueCity ?? "",
                    venueState: eventData.venueState ?? "",
                  ),
                  SizedBox(height: 1.2.h),
                  // Date-grouped positions
                  for (String currentDate in sortedDates) ...[
                    // Date Expansion Header
                    PositionHeaderHelper.buildDateExpansionHeader(
                      date: currentDate,
                      isExpanded: dateExpansionStates[currentDate] ?? true,
                      onTap: () {
                        setState(() {
                          dateExpansionStates[currentDate] =
                              !(dateExpansionStates[currentDate] ?? true);
                        });
                      },
                    ),
                    SizedBox(height: 1.5.h),

                    // Show positions only if expanded
                    if (dateExpansionStates[currentDate] ?? true)
                      ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: groupedPositions[currentDate]?.length ?? 0,
                          itemBuilder: (context, index) {
                            PositionsDetails positionsDetails =
                                groupedPositions[currentDate]![index];
                            String posId = positionsDetails.sId ?? '';

                            bool isExpanded = expandedMap[posId] ?? false;

                            return Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                  border: Border.all(color: whiteColor),
                                  color:
                                      positionsDetails.isBackupPosition == true
                                          ? highlightedColor.withOpacity(0.5)
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(5)),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                                child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Flexible(
                                                      child: CustomText(
                                                        text:
                                                            "${positionsDetails.positionName ?? ""}${(positionsDetails.positionOrder ?? 0) != 0 ? " -${positionsDetails.positionOrder}" : ""}",
                                                        textSize: 12,
                                                        textColor: whiteColor,
                                                      ),
                                                    ),
                                                    SizedBox(width: 1.0.h),
                                                    if (PositionBadgeHelper
                                                        .shouldShowFullDayBadge(
                                                      isFullDay:
                                                          positionsDetails
                                                                  .isFullDay ??
                                                              false,
                                                      isHalfDay: (positionsDetails
                                                                  .isHalfdayHours
                                                                  ?.value ??
                                                              false)
                                                          ? (((positionsDetails
                                                                      .positionTerms
                                                                      ?.clientHalfDayInc ??
                                                                  eventData
                                                                      .terms
                                                                      ?.clientHalfDayInc ??
                                                                  false) &&
                                                              (positionsDetails
                                                                      .positionTerms
                                                                      ?.contractorHalfDayInc ??
                                                                  eventData
                                                                      .terms
                                                                      ?.contractorHalfDayInc ??
                                                                  false)))
                                                          : false,
                                                      isHourlyRate: ((positionsDetails
                                                                  .positionTerms
                                                                  ?.clientHourlyRate ??
                                                              eventData.terms
                                                                  ?.clientHourlyRate ??
                                                              false) &&
                                                          (positionsDetails
                                                                  .positionTerms
                                                                  ?.contractorHourlyRate ??
                                                              eventData.terms
                                                                  ?.contractorHourlyRate ??
                                                              false)),
                                                    ))
                                                      PositionBadgeHelper
                                                          .fullDayBadge(
                                                              context),
                                                  ],
                                                ),
                                                PositionWidgetHelper
                                                    .buildPositionTimeRow(
                                                  positionsDetails:
                                                      positionsDetails,
                                                  eventData: eventData,
                                                ),
                                              ],
                                            )),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                CustomText(
                                                  text: "Status:  ",
                                                  textColor: whiteColor,
                                                  textSize: isTab() ? 9 : 8,
                                                ),
                                                CustomText(
                                                  text: positionsDetails
                                                          .reportedIssues!
                                                          .isNotEmpty
                                                      ? positionsDetails
                                                              .reportedIssues![
                                                                  0]
                                                              .isIssueResolved
                                                          ? "Resolved"
                                                          : "Not Resolved"
                                                      : "-",
                                                  textColor: whiteColor,
                                                  textSize: isTab() ? 9 : 8,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        Visibility(
                                          visible: isExpanded,
                                          child: Column(
                                            children: [
                                              Divider(
                                                color: pinkColor,
                                                height: 2.h,
                                              ),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Row(
                                                      children: [
                                                        const CustomText(
                                                          text: "Status: ",
                                                          textColor: pinkColor,
                                                          textSize: 10,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                        CustomText(
                                                          text: positionsDetails
                                                                  .reportedIssues!
                                                                  .isNotEmpty
                                                              ? positionsDetails
                                                                      .reportedIssues![
                                                                          0]
                                                                      .isIssueResolved
                                                                  ? "Resolved"
                                                                  : "Not Resolved"
                                                              : "-",
                                                          textColor: pinkColor,
                                                          textSize: 10,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Divider(
                                                color: pinkColor,
                                                height: 2.h,
                                              ),
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  const CustomText(
                                                    text: "Reported Issue:",
                                                    textColor: pinkColor,
                                                    textSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                  SizedBox(
                                                    child: TextButton(
                                                      onPressed: () {
                                                        if (id!.isNotEmpty &&
                                                            positionsDetails
                                                                .sId!
                                                                .isNotEmpty &&
                                                            positionsDetails
                                                                    .assignedContractor !=
                                                                null) {
                                                          Get.toNamed(
                                                              Routes
                                                                  .adminApprovedReportedIssueScreen,
                                                              arguments: {
                                                                "sessionId": id,
                                                                "positionId":
                                                                    positionsDetails
                                                                        .sId,
                                                                "sId":
                                                                    positionsDetails
                                                                        .sId,
                                                                "contractorId":
                                                                    positionsDetails
                                                                        .assignedContractor
                                                                        ?.id,
                                                                "eventId":
                                                                    eventId
                                                              });
                                                        } else {
                                                          CustomWidgets
                                                              .errorSnackBar(
                                                                  content:
                                                                      "SessionId, PositionId, and ContractorId are required");
                                                        }
                                                      },
                                                      child: CustomText(
                                                        text: positionsDetails
                                                                .reportedIssues!
                                                                .isNotEmpty
                                                            ? positionsDetails
                                                                    .reportedIssues![
                                                                        0]
                                                                    .isIssueRaised
                                                                ? "View Reported Issue"
                                                                : "No Reported Issue"
                                                            : "No Reported Issue",
                                                        textColor: positionsDetails
                                                                .reportedIssues!
                                                                .isNotEmpty
                                                            ? positionsDetails
                                                                    .reportedIssues![
                                                                        0]
                                                                    .isIssueRaised
                                                                ? greenColor
                                                                : whiteColor
                                                            : whiteColor,
                                                        textSize: 10,
                                                      ),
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
                                  // Pink expand/collapse bottom bar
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
                                          expandedMap[posId] = !isExpanded;
                                        });
                                      },
                                      child: Center(
                                        child: Icon(
                                          isExpanded
                                              ? Icons.keyboard_arrow_up
                                              : Icons.keyboard_arrow_down,
                                          color: appColor,
                                          size: 24,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  hitSowDetailApi(contractorId) async {
    CustomWidgets.showLoader();
    await DioClient()
        .get(
            "${ApiUrls.getEventContractorDetailsForSowV6}?eventId=${eventId!}&contractorId=$contractorId")
        .then((value) {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SowDetailModel>.fromJson(
            value.data, (json) => SowDetailModel.fromJson(json));
        adminSowAndPoController.sowDetailModel.value =
            response.data ?? SowDetailModel();
        adminSowAndPoController.positionDataList.clear();
        for (PositionDataModel positionData
            in (adminSowAndPoController.sowDetailModel.value.positionData ??
                [])) {
          adminSowAndPoController.positionDataList.add(positionData);
        }
        Get.toNamed(Routes.adminSowAndPoGenerateScreen, arguments: {
          "isFromFrom": true,
          "assignedContractor": contractorId
        });
      }
    });
  }
}
