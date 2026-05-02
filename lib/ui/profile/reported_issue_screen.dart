import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/reported_issue_model.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:sizer/sizer.dart';

import '../../widgets/colors.dart';
import '../../widgets/custom_text.dart';
import '../../widgets/custom_widgets.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

class ReportedIssueScreen extends StatefulWidget {
  const ReportedIssueScreen({super.key});

  @override
  State<ReportedIssueScreen> createState() => _ReportedIssueScreenState();
}

class _ReportedIssueScreenState extends State<ReportedIssueScreen> {
  OnboardingController onboardingController = Get.put(OnboardingController());

  @override
  void initState() {
    super.initState();
    onboardingController.hitGetReportedIssuesApi();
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
                  Expanded(
                      child: onboardingController.isLoading.value
                          ? CustomWidgets.showScreenLoader()
                          : onboardingController.reportedIssuesList.isEmpty
                              ? Center(
                                  child: CustomText(
                                    text: "No data found",
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w500,
                                    textSize: 16,
                                  ),
                                )
                              : ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: onboardingController
                                      .reportedIssuesList.length,
                                  itemBuilder: (context, index) {
                                    ReportedIssues model = onboardingController
                                        .reportedIssuesList[index];

                                    ResponseMessages clientResponse =
                                        (model.contractorMessages ?? [])
                                                .isNotEmpty
                                            ? (model.contractorMessages ??
                                                [])[0]
                                            : ResponseMessages();
                                    ResponseMessages adminResponse =
                                        (model.adminResponse ?? []).isNotEmpty
                                            ? (model.adminResponse ?? [])[0]
                                            : ResponseMessages();

                                    return Container(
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
                                                  text: model.eventName ?? "",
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
                                                        color:
                                                            (model.isIssueResolved ??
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
                                                      text:
                                                          (model.isIssueResolved ??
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
                                                    fontWeight: FontWeight.w300,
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
                                            text: "My Request".toUpperCase(),
                                            textColor: whiteColor,
                                            textSize: 11,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          SizedBox(
                                            height: 1.5.h,
                                          ),
                                          Container(
                                            decoration: BoxDecoration(
                                                color: whiteColor.withAlpha(30),
                                                borderRadius:
                                                    BorderRadius.circular(6)),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 15, vertical: 5),
                                            width: double.infinity,
                                            child: CustomText(
                                              text:
                                                  clientResponse.message ?? "",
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
                                                      text: "Resolution"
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
                                                              .withOpacity(.30),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(6)),
                                                      padding: const EdgeInsets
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
                                              : Container()
                                        ],
                                      ),
                                    );
                                  }))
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
