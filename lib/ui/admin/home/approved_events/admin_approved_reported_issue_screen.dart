import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/repoted_issues_admin_model.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/Issue_response_screen.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/PositionInfo.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class AdminApprovedReportedIssueScreen extends StatefulWidget {
  const AdminApprovedReportedIssueScreen({super.key});

  @override
  State<AdminApprovedReportedIssueScreen> createState() =>
      _AdminApprovedReportedIssueScreenState();
}

class _AdminApprovedReportedIssueScreenState
    extends State<AdminApprovedReportedIssueScreen> {
  AdminApprovedEventController approvedEventController =
      Get.put(AdminApprovedEventController());
  // final submittedEventsController = Get.put(SubmittedEventsController());

  Map<String, dynamic> arguments = Get.arguments;
  String? sessionId;
  String? positionId;
  String? sId;
  String? contractorId;
  String? eventId;
  @override
  void initState() {
    sessionId = arguments['sessionId'] as String?;
    positionId = arguments['positionId'] as String?;
    contractorId = arguments['contractorId'] as String?;
    sId = arguments['sId'] as String?;
    eventId = arguments['eventId'] as String?;

    approvedEventController.hitGetReportedIssuesApi(
        sessionId ?? "", positionId ?? "", contractorId ?? "");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Obx(() {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonToolBar(),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Center(
                      child: CustomText(
                    text: "Reported Issues".toUpperCase(),
                    textColor: greenColor,
                    fontWeight: FontWeight.w500,
                    textSize: 20,
                  )),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  // CustomText(
                  //   text: "Position Information",
                  //   textColor: whiteColor,
                  //   textSize: 15,
                  // ),
                  // SizedBox(
                  //   height: 1.5.h,
                  // ),
                  // approvedEventController.isLoading.value
                  //     ? CustomWidgets.showScreenLoader()
                  //     : PositionInfo(
                  //         data: approvedEventController.dataModel.value,
                  //       ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Expanded(
                    child: approvedEventController.isLoading.value
                        ? CustomWidgets.showScreenLoader()
                        : approvedEventController.reportedIssuesList.isEmpty
                            ? const Center(
                                child: CustomText(
                                  text: "No issues",
                                  textColor: whiteColor,
                                  textSize: 15,
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                itemCount: approvedEventController
                                    .reportedIssuesList.length,
                                itemBuilder: (context, index) {
                                  ReportedIssuesAdmin model =
                                      approvedEventController
                                          .reportedIssuesList[index];

                                  ResponseMessages clientResponse =
                                      (model.contractorMessages ?? [])
                                              .isNotEmpty
                                          ? (model.contractorMessages ?? [])[0]
                                          : ResponseMessages();
                                  ResponseMessages adminResponse =
                                      (model.adminResponse ?? []).isNotEmpty
                                          ? (model.adminResponse ?? [])[0]
                                          : ResponseMessages();
                                  EventData? eventData = Get.find<
                                          AdminApprovedEventAndPositionsController>()
                                      .newRequestDetailModel
                                      .value
                                      .eventData;

                                  return Column(
                                    children: [
                                      if (!model.isIssueResolved!)
                                        const CustomText(
                                          text: "Position Information",
                                          textColor: whiteColor,
                                          textSize: 15,
                                        ),
                                      if (!model.isIssueResolved!)
                                        PositionInfo(
                                          data: approvedEventController
                                              .dataModel.value,
                                          eventData: eventData,
                                        ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 15, vertical: 15),
                                        margin: const EdgeInsets.only(top: 10),
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                                color: (model.isIssueResolved ??
                                                        false)
                                                    ? greenColor
                                                    : whiteColor),
                                            borderRadius:
                                                BorderRadius.circular(5)),
                                        child: Column(
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomText(
                                                    text: approvedEventController
                                                            .dataModel
                                                            .value
                                                            .contractorName ??
                                                        "",
                                                    textColor: whiteColor,
                                                    textSize: 13,
                                                  ),
                                                ),
                                                Expanded(
                                                    child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.end,
                                                  children: [
                                                    Container(
                                                      decoration: BoxDecoration(
                                                          color: (model
                                                                      .isIssueResolved ??
                                                                  false)
                                                              ? greenColor
                                                                  .withOpacity(
                                                                      .3)
                                                              : whiteColor
                                                                  .withAlpha(
                                                                      30),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(6)),
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 15,
                                                          vertical: 5),
                                                      child: CustomText(
                                                        text: (model.isIssueResolved ??
                                                                false)
                                                            ? "Resolved"
                                                            : "Not Responded",
                                                        textColor:
                                                            (model.isIssueResolved ??
                                                                    false)
                                                                ? greenColor
                                                                : whiteColor,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      height: 0.5.h,
                                                    ),
                                                    CustomText(
                                                      text: clientResponse
                                                                  .raisedAt !=
                                                              null
                                                          ? "Raised ${CustomWidgets.timeAgo(DateTime.parse(clientResponse.raisedAt ?? ''))}"
                                                          : "",
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w300,
                                                      textSize: 11,
                                                    ),
                                                  ],
                                                ))
                                              ],
                                            ),
                                            SizedBox(
                                              height: 1.5.h,
                                            ),
                                            SizedBox(
                                              height: 2.h,
                                              child: const Center(
                                                child: Flex(
                                                  direction: Axis.vertical,
                                                  children: [
                                                    MySeparator(
                                                        color: whiteColor),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            CustomText(
                                              text: "CONTRACTOR MESSAGE"
                                                  .toUpperCase(),
                                              textColor: whiteColor,
                                              textSize: 11,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            SizedBox(
                                              height: 1.5.h,
                                            ),
                                            Container(
                                              decoration: BoxDecoration(
                                                  color:
                                                      whiteColor.withAlpha(30),
                                                  borderRadius:
                                                      BorderRadius.circular(6)),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 15,
                                                      vertical: 5),
                                              width: double.infinity,
                                              child: CustomText(
                                                text: clientResponse.message ??
                                                    "",
                                                textColor: whiteColor,
                                                fontWeight: FontWeight.w400,
                                                textAlign: TextAlign.center,
                                                textSize: 10,
                                              ),
                                            ),
                                            (model.isIssueResolved ?? false)
                                                ? Column(
                                                    children: [
                                                      SizedBox(
                                                        height: 2.h,
                                                      ),
                                                      CustomText(
                                                        text:
                                                            "Response to Issue"
                                                                .toUpperCase(),
                                                        textColor: greenColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                      SizedBox(
                                                        height: 1.5.h,
                                                      ),
                                                      Container(
                                                        decoration: BoxDecoration(
                                                            color: greenColor
                                                                .withOpacity(
                                                                    .30),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        6)),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                horizontal: 15,
                                                                vertical: 5),
                                                        width: double.infinity,
                                                        child: CustomText(
                                                          text: adminResponse
                                                                  .message ??
                                                              "",
                                                          textColor: greenColor,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          textAlign:
                                                              TextAlign.center,
                                                          textSize: 10,
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                : Container(),
                                            SizedBox(
                                              height: 2.h,
                                            ),
                                            if (!model.isIssueResolved!)
                                              IssueResponseScreen(
                                                  sessionId: sessionId,
                                                  positionId: positionId,
                                                  contractorId: contractorId,
                                                  eventId: eventId,
                                                  sId: sId)
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                  ),
                  // IssueResponseScreen()
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class MySeparator extends StatelessWidget {
  const MySeparator({super.key, this.height = 1, this.color = Colors.black});
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 10.0;
        final dashHeight = height;
        final dashCount = (boxWidth / (2 * dashWidth)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: dashHeight,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color),
              ),
            );
          }),
        );
      },
    );
  }
}
