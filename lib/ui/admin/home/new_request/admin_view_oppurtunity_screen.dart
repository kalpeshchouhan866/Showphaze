import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/common_models/list_response.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/opportunities_model.dart';
import 'package:showphaze/network/model/opportunity_conflict_model.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/admin/home/controller/send_opportunity_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../storage/get_storage.dart';
import '../../../onboarding_contractor/controller/onboarding_controller.dart';
import '../../widget/edit_contractor_dialog.dart';
import '../approved_events/helpers/contact_info_popup_helper.dart';
import '../approved_events/helpers/sms_consent_helper.dart';

class AdminViewOppurtunityScreen extends StatefulWidget {
  // final EventData? eventData;
  // final List<SessionData>? sessionData;
  const AdminViewOppurtunityScreen({
    super.key,
  });

  @override
  State<AdminViewOppurtunityScreen> createState() =>
      _AdminViewOppurtunityScreenState();
}

class _AdminViewOppurtunityScreenState
    extends State<AdminViewOppurtunityScreen> {
  // final submittedEventsController = Get.put(SubmittedEventsController());
  final submitContractorsController = Get.put(SubmitContractors());
  final sendOpportunityController = Get.put(SendOpportunityController());

  Map<String, dynamic> arguments = Get.arguments;
  var isLoading = false.obs;
  String? id;
  String? sessionId;
  EventData? eventData;
  List<SessionData>? sessionData;
  var opportunitiesList = <OpportunitiesModel>[].obs;
  @override
  void initState() {
    super.initState();
    sessionId = arguments['sessionId'] as String?;
    id = arguments['positionId'] as String?;
    eventData = arguments['eventData'];
    sessionData = arguments['sessionData'];
    intializeData();
  }

  Future<void> intializeData() async {
    await sendOpportunityController
        .hitGetSessionPositions(
      sessionId ?? '',
    )
        .whenComplete(() {
      if (id != null) {
        hitGetOpportunitiesApi(sessionId!, id!); // Call the API with positionId
      } else {
        CustomWidgets.errorSnackBar(content: "Position ID is missing.");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    id = arguments['positionId'] as String?;
    sessionId = arguments['sessionId'] as String?;
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonToolBar(),
                SizedBox(
                  height: 2.h,
                ),
                Obx(() {
                  List<Contractor> contractors =
                      submitContractorsController.getAllContractorsList;
                  // EventData eventData =  eventData?? EventData();
                  final session = sessionData?.firstWhere(
                        (element) => element.sId == sessionId,
                        orElse: () => SessionData(),
                      ) ??
                      SessionData();
                  PositionsDetails? positon = sendOpportunityController
                      .newRequestPositionDetailsList
                      .firstWhere(
                    (element) => element.sId == id,
                    orElse: () => PositionsDetails(),
                  );

                  return Column(
                    children: [
                      const Center(
                        child: CustomText(
                          text: 'View Opportunity',
                          textColor: whiteColor,
                          textSize: 20,
                        ),
                      ),
                      SizedBox(
                        height: 2.h,
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                            border: Border.all(color: whiteColor),
                            borderRadius: BorderRadius.circular(5)),
                        child: Column(
                          children: [
                            // Event Name (Session Name)

                            CustomText(
                              text: "${eventData?.eventName}",
                              textColor: whiteColor,
                            ),
                            CustomText(
                              text: " (${session.sessionName})",
                              fontWeight: FontWeight.w300,
                              textColor: greenColor,
                            ),

                            SizedBox(
                              height: 1.h,
                            ),
                            // Position Name
                            CustomText(
                                text: positon.positionName ?? "",
                                textSize: 16,
                                textColor: whiteColor,
                                fontWeight: FontWeight.bold),
                            SizedBox(
                              height: 1.h,
                            ),
                            positon.timeIn == 'TBD' || positon.timeOut == 'TBD'
                                ? CustomText(
                                    text:
                                        "${CustomWidgets.formattedStringDates(positon.startDate ?? "")} TBD (${positon.numberOfHours ?? ""} Hours)",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  )
                                : CustomText(
                                    text:
                                        "${CustomWidgets.formattedStringDates(positon.startDate ?? "")} ${CustomWidgets.utcToTimezone(positon.timeIn ?? "", eventData?.eventTimeZone ?? "")} - ${CustomWidgets.utcToTimezone(positon.timeOut ?? "", eventData?.eventTimeZone ?? "")}",
                                    textColor: whiteColor,
                                    textSize: 12,
                                  )
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 12,
                      ),
                      Obx(() {
                        return ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: opportunitiesList.length,
                          shrinkWrap: true,
                          itemBuilder: (BuildContext context, int index) {
                            OpportunitiesModel opportunity =
                                opportunitiesList[index];
                            return customViewOpportunityCard(
                                opportunity,
                                positon,
                                eventData?.eventTimeZone,
                                eventData?.sId ?? "");
                          },
                        );
                      }),
                      SizedBox(
                        height: 2.h,
                      ),
                    ],
                  );
                }),
              ],
            )),
      ),
    );
  }

  Widget customViewOpportunityCard(OpportunitiesModel opportunity,
      PositionsDetails position, String? timezone, String eventId) {
    String statusText = "Not Responded";
    Color containerColor = const Color(0xff00eec5).withOpacity(0.3);
    Color textColor = whiteColor;

    String trailingStatus;
    Color continerColor;
    Color textColors;
    if (opportunity.isApproved == true && opportunity.isGustoApproved == true) {
      trailingStatus = "HR Approved";
      continerColor = darkGreen;
      textColors = greenColor;
    } else if (opportunity.isApproved == false) {
      trailingStatus = "Profile Unverified";
      continerColor = redColor.withOpacity(0.4);
      textColors = redColor;
    } else if (opportunity.isGustoApproved == false) {
      trailingStatus = "HR Unapproved";
      continerColor = redColor.withOpacity(0.8);
      textColors = whiteColor;
    } else {
      trailingStatus = "";
      continerColor = redColor.withOpacity(0.4);
      textColors = redColor;
    }
    if (opportunity.response != null) {
      if (opportunity.response!.applied == true) {
        statusText = "Applied";
      } else if (opportunity.response!.declined == true) {
        statusText = "Declined";
        containerColor = const Color(0xffff4a4a).withOpacity(0.2);
        textColor = const Color(0xffff4a4a);
      } else if (opportunity.response!.pending == true) {
        statusText = "Not Responded";
      }
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: whiteColor, width: 0.5),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InkWell(
                      // onTapDown: (TapDownDetails details) {
                      //   final RenderBox overlay = Overlay.of(context)
                      //       .context
                      //       .findRenderObject() as RenderBox;

                      //   showMenu(
                      //       color: blackColor,
                      //       position: RelativeRect.fromRect(
                      //         details.globalPosition & const Size(20, 20),
                      //         Offset.zero & overlay.size,
                      //       ),
                      //       context: context,
                      //       items: [
                      //         PopupMenuItem(
                      //           // height:
                      //           //     200, // Increased height to accommodate new layout
                      //           child: Container(
                      //             width: 250,
                      //             padding: const EdgeInsets.all(12),
                      //             decoration: BoxDecoration(
                      //               color: blackColor,
                      //               borderRadius: BorderRadius.circular(8),
                      //               border:
                      //                   Border.all(color: pinkColor, width: 1),
                      //             ),
                      //             child: Column(
                      //               crossAxisAlignment:
                      //                   CrossAxisAlignment.start,
                      //               mainAxisSize: MainAxisSize.min,
                      //               children: [
                      //                 const CustomText(
                      //                   text: "Contact Information",
                      //                   textColor: whiteColor,
                      //                   textSize: 14,
                      //                   fontWeight: FontWeight.bold,
                      //                 ),
                      //                 Container(
                      //                   height: 1,
                      //                   color: whiteColor,
                      //                   margin: const EdgeInsets.symmetric(
                      //                       vertical: 8),
                      //                 ),
                      //                 const SizedBox(height: 8),
                      //                 RichText(
                      //                   text: TextSpan(
                      //                     children: [
                      //                       const TextSpan(
                      //                         text: "Name : ",
                      //                         style: TextStyle(
                      //                           color: pinkColor,
                      //                           fontSize: 15,
                      //                           fontWeight: FontWeight.w500,
                      //                         ),
                      //                       ),
                      //                       TextSpan(
                      //                         text:
                      //                             "${opportunity.firstName ?? ""}${opportunity.middleName != null ? ' ${opportunity.middleName}' : ''} ${opportunity.lastName ?? ""}",
                      //                         style: const TextStyle(
                      //                           color: whiteColor,
                      //                           fontSize: 15,
                      //                           fontWeight: FontWeight.w300,
                      //                         ),
                      //                       ),
                      //                     ],
                      //                   ),
                      //                 ),
                      //                 const SizedBox(height: 8),
                      //                 RichText(
                      //                   text: TextSpan(
                      //                     children: [
                      //                       const TextSpan(
                      //                         text: "HR Approved : ",
                      //                         style: TextStyle(
                      //                           color: pinkColor,
                      //                           fontSize: 15,
                      //                           fontWeight: FontWeight.w500,
                      //                         ),
                      //                       ),
                      //                       TextSpan(
                      //                         text:
                      //                             opportunity.isGustoApproved ==
                      //                                     true
                      //                                 ? "Approved"
                      //                                 : "N/A",
                      //                         style: TextStyle(
                      //                           color: whiteColor,
                      //                           fontSize: 15,
                      //                           fontWeight: FontWeight.w300,
                      //                         ),
                      //                       ),
                      //                     ],
                      //                   ),
                      //                 ),
                      //                 const SizedBox(height: 8),
                      //                 RichText(
                      //                   text: TextSpan(
                      //                     children: [
                      //                       const TextSpan(
                      //                         text: "Contractor Type : ",
                      //                         style: TextStyle(
                      //                           color: pinkColor,
                      //                           fontSize: 15,
                      //                           fontWeight: FontWeight.w500,
                      //                         ),
                      //                       ),
                      //                       TextSpan(
                      //                         text:
                      //                             opportunity.contractorType ??
                      //                                 "N/A",
                      //                         style: const TextStyle(
                      //                           color: whiteColor,
                      //                           fontSize: 15,
                      //                           fontWeight: FontWeight.w300,
                      //                         ),
                      //                       ),
                      //                     ],
                      //                   ),
                      //                 ),
                      //                 const SizedBox(height: 8),
                      //                 RichText(
                      //                   text: TextSpan(
                      //                     children: [
                      //                       const TextSpan(
                      //                         text: "Email : ",
                      //                         style: TextStyle(
                      //                           color: pinkColor,
                      //                           fontSize: 15,
                      //                           fontWeight: FontWeight.w500,
                      //                         ),
                      //                       ),
                      //                       TextSpan(
                      //                         text:
                      //                             CustomWidgets.getDisplayEmail(
                      //                                         opportunity.email)
                      //                                     .isEmpty
                      //                                 ? "⚠ Missing Information"
                      //                                 : opportunity.email!,
                      //                         style: TextStyle(
                      //                           color: CustomWidgets
                      //                                       .getDisplayEmail(
                      //                                           opportunity
                      //                                               .email!)
                      //                                   .isEmpty
                      //                               ? orangeColor
                      //                               : whiteColor,
                      //                           fontSize: 15,
                      //                           fontWeight: FontWeight.w300,
                      //                         ),
                      //                       ),
                      //                       // TextSpan(
                      //                       //   text: opportunity.email ?? "N/A",
                      //                       //   style: const TextStyle(
                      //                       //     color: whiteColor,
                      //                       //     fontSize: 15,
                      //                       //     fontWeight: FontWeight.w300,
                      //                       //   ),
                      //                       // ),
                      //                     ],
                      //                   ),
                      //                 ),
                      //                 const SizedBox(height: 8),
                      //                 RichText(
                      //                   text: TextSpan(
                      //                     children: [
                      //                       const TextSpan(
                      //                         text: "Mobile : ",
                      //                         style: TextStyle(
                      //                           color: pinkColor,
                      //                           fontSize: 15,
                      //                           fontWeight: FontWeight.w500,
                      //                         ),
                      //                       ),
                      //                       TextSpan(
                      //                         text: opportunity.mobile ==
                      //                                     null ||
                      //                                 opportunity
                      //                                     .mobile!.isEmpty
                      //                             ? "⚠ Missing Information"
                      //                             : CustomWidgets
                      //                                 .formatMobileNumber(
                      //                                     opportunity.mobile!),
                      //                         style: TextStyle(
                      //                           color: (opportunity.mobile ==
                      //                                       null ||
                      //                                   opportunity
                      //                                       .mobile!.isEmpty)
                      //                               ? orangeColor
                      //                               : whiteColor,
                      //                           fontSize: 15,
                      //                           fontWeight: FontWeight.w300,
                      //                         ),
                      //                       ),
                      //                       // TextSpan(
                      //                       //   text: opportunity.mobile != null
                      //                       //       ? CustomWidgets
                      //                       //           .formatMobileNumber(
                      //                       //               opportunity.mobile!)
                      //                       //       : "N/A",
                      //                       //   style: const TextStyle(
                      //                       //     color: whiteColor,
                      //                       //     fontSize: 15,
                      //                       //     fontWeight: FontWeight.w300,
                      //                       //   ),
                      //                       // ),
                      //                     ],
                      //                   ),
                      //                 ),
                      //                 if (opportunity.isContractorRestricted ==
                      //                         true ||
                      //                     opportunity.isContractorFlagged ==
                      //                         true)
                      //                   const SizedBox(height: 8),
                      //                 if (opportunity.isContractorRestricted ==
                      //                         true ||
                      //                     opportunity.isContractorFlagged ==
                      //                         true)
                      //                   RichText(
                      //                     text: TextSpan(
                      //                       children: [
                      //                         TextSpan(
                      //                           text: (opportunity
                      //                                       .isContractorRestricted ==
                      //                                   true)
                      //                               ? "Restricted Remark : "
                      //                               : "Flagged Remark : ",
                      //                           style: const TextStyle(
                      //                             color: pinkColor,
                      //                             fontSize: 15,
                      //                             fontWeight: FontWeight.w500,
                      //                           ),
                      //                         ),
                      //                         TextSpan(
                      //                           text: (opportunity
                      //                                           .flaggedRemark !=
                      //                                       null &&
                      //                                   opportunity
                      //                                       .flaggedRemark!
                      //                                       .isNotEmpty)
                      //                               ? opportunity.flaggedRemark
                      //                               : opportunity
                      //                                   .restrictedRemark,
                      //                           style: const TextStyle(
                      //                             color: whiteColor,
                      //                             fontSize: 15,
                      //                             fontWeight: FontWeight.w300,
                      //                           ),
                      //                         ),
                      //                       ],
                      //                     ),
                      //                   ),
                      //               ],
                      //             ),
                      //           ),
                      //         ),
                      //       ]);
                      // },
                      onTapDown: (TapDownDetails details) {
                        Color? messageIconColor = Get.find<Storage>()
                                    .restoreUserData()
                                    .userRole !=
                                "FreelanceEC"
                            ? SmsConsentHelper.getMessageIconColor(opportunity)
                            : null;
                        ContactInfoPopup.show(
                          context: context,
                          details: details,
                          firstName: opportunity.firstName,
                          lastName: opportunity.lastName,
                          middleName: opportunity.middleName,
                          preferredName: opportunity.preferredname ??
                              opportunity.preferredName,
                          email: opportunity.email,
                          mobile: opportunity.mobile,
                          contractorType: opportunity.contractorType,
                          isApproved: opportunity.isApproved,
                          isADPCompleted: opportunity.isADPCompleted,
                          isActive: opportunity.isActive,
                          isGustoApproved: opportunity.isGustoApproved,
                          isContractorFlagged: opportunity.isContractorFlagged,
                          isContractorRestricted:
                              opportunity.isContractorRestricted,
                          flaggedRemark: opportunity.flaggedRemark,
                          restrictedRemark: opportunity.restrictedRemark,
                          contractorId: opportunity.id ?? opportunity.sId,
                          contractorShowId: opportunity.profileId,
                          workBookId: opportunity.workBookId,
                          showContractorShowId: true,
                          headerActions: [
                            if (Get.find<Storage>()
                                    .restoreUserData()
                                    .userRole !=
                                "FreelanceEC")
                              InkWell(
                                onTap: () async {
                                  Navigator.of(context).pop();
                                  final submittedContractorsController =
                                      Get.put(SubmitContractors());
                                  final onboardingController =
                                      Get.put(OnboardingController());
                                  await submittedContractorsController
                                      .hitGetContractorsById(
                                          Id: opportunity.id ??
                                              opportunity.sId);
                                  EditContractorDialog.show(
                                    context: context,
                                    userModel: submittedContractorsController
                                        .getAllContractorsModel.value,
                                    submittedContractorsController:
                                        submittedContractorsController,
                                    onboardingController: onboardingController,
                                    onUpdateSuccess: () async {
                                      submittedContractorsController
                                          .hitGetAllContractorsApi();
                                      hitGetOpportunitiesApi(sessionId!, id!);

                                      // await Get.find<
                                      //         AdminApprovedEventAndPositionsController>()
                                      //     .fetchSessionPositions(
                                      //         eventIds: widget.eventId ?? '');
                                    },
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  child: const Icon(Icons.edit,
                                      color: pinkColor, size: 20),
                                ),
                              ),
                            if (messageIconColor != null)
                              InkWell(
                                onTap: () {
                                  Navigator.of(context).pop();
                                  if (CustomWidgets.getDisplayEmail(
                                          opportunity.email)
                                      .isEmpty) {
                                    SmsConsentHelper.showEmailNotDialog(
                                        context);
                                  } else {
                                    SmsConsentHelper.handleMessageIconTap(
                                      context,
                                      opportunity,
                                      messageIconColor,
                                    );
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  child: Icon(Icons.message,
                                      color: messageIconColor, size: 20),
                                ),
                              ),
                          ],
                        );
                      },
                      child: CustomText(
                        text: (opportunity.preferredName != null &&
                                opportunity.preferredName!.isNotEmpty)
                            ? opportunity.preferredName!
                            : "${opportunity.firstName ?? ""} ${opportunity.lastName ?? ""}"
                                .trim(),
                        textSize: 11,
                        textColor: whiteColor,
                        underline: true,
                      ),
                    ),
                    if (opportunity.companyName != "")
                      CustomText(
                        text: opportunity.companyName ?? "",
                        textSize: 9,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 4, horizontal: 10),
                      // margin: const EdgeInsets.only(left: 8, bottom: 8),
                      decoration: BoxDecoration(
                        color: continerColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: CustomText(
                        text: trailingStatus,
                        textSize: 8,
                        textColor: textColors,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (opportunity.isInviteContractor == true)
                      const SizedBox(height: 4),
                    if (opportunity.isInviteContractor == true)
                      const CustomText(
                        text: "Invited To Join",
                        textSize: 8,
                        textColor: whiteColor,
                      )
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {
                        // log("u ${opportunity.sId!}");
                        // log(opportunity.contractorId!);
                        if (statusText == "Declined" ||
                            statusText == "Not Responded") {
                          if (opportunity.contractorType == "w2") {
                            final timeDiff =
                                CustomWidgets.calculateTimeDifference(
                                    position.timeIn!,
                                    position.timeOut!,
                                    timezone!);

                            if (timeDiff > 16) {
                              showDialog(
                                context: Get.context!,
                                builder: (_) => AlertDialog(
                                  contentPadding: EdgeInsets.zero,
                                  insetPadding: EdgeInsets.zero,
                                  backgroundColor: Colors.black,
                                  content: Container(
                                    width: double.infinity,
                                    height: 28.h,
                                    margin: const EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      color: blackColor,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                          color: pinkColor, width: 1),
                                    ),
                                    padding: const EdgeInsets.all(15),
                                    child: Column(
                                      children: [
                                        const CustomText(
                                          text: "Alert",
                                          textColor: whiteColor,
                                        ),
                                        SizedBox(
                                          height: 2.h,
                                        ),
                                        const CustomText(
                                          text:
                                              "This opportunity can't be accepted for this contractor, because work hours are more than 16 hours",
                                          textColor: whiteColor,
                                          textAlign: TextAlign.center,
                                          textSize: 12,
                                        ),
                                        SizedBox(
                                          height: 2.5.h,
                                        ),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal:
                                                        isTab() ? 10.w : 15.w),
                                                child: CustomStrokeBtn(
                                                  onTap: () {
                                                    Get.back();
                                                  },
                                                  title: "Close",
                                                ),
                                              ),
                                            )
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            } else {
                              hitToggleOpportunity(
                                opportunity.opportunityId!,
                                opportunity.sId!,
                                opportunity.response,
                                eventId,
                                position.sId,
                              );
                            }
                          } else {
                            hitToggleOpportunity(
                              opportunity.opportunityId!,
                              opportunity.sId!,
                              opportunity.response,
                              eventId,
                              position.sId,
                            );
                          }
                        } else {
                          hitToggleOpportunity(
                            opportunity.opportunityId!,
                            opportunity.sId!,
                            opportunity.response,
                            eventId,
                            position.sId,
                          );
                        }
                        // hitToggleOpportunity(opportunity.opportunityId!,
                        //     opportunity.sId!, opportunity.response);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color:
                              containerColor, // Dynamic background color based on the status
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: CustomText(
                          text: statusText,
                          textColor:
                              textColor, // Dynamic text color based on the status
                          textSize: 8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    CustomText(
                      text:
                          "Updated at ${CustomWidgets.utcToTimezone(opportunity.updatedDate ?? "", timezone ?? "UTC")}",
                      textSize: 8,
                      textColor: whiteColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
          // ListTile(
          //   title: CustomText(
          //     text: "${opportunity.firstName} ${opportunity.lastName}",
          //     textSize: 12,
          //     textColor: whiteColor,
          //   ),
          //   subtitle: CustomText(
          //     text:
          //         "${opportunity.email ?? "email@gmail.com"} | ${opportunity.companyName ?? "company name"}",
          //     textSize: 10,
          //     textColor: whiteColor,
          //   ),
          //   trailing: Column(
          //     children: [
          //       GestureDetector(
          //         onTap: () {
          //           // log("u ${opportunity.sId!}");
          //           // log(opportunity.contractorId!);
          //           if (statusText == "Declined" ||
          //               statusText == "Not Responded") {
          //             if (opportunity.contractorType == "w2") {
          //               final timeDiff = CustomWidgets.calculateTimeDifference(
          //                   position.timeIn!, position.timeOut!, timezone!);

          //               if (timeDiff > 16) {
          //                 showDialog(
          //                   context: Get.context!,
          //                   builder: (_) => AlertDialog(
          //                     contentPadding: EdgeInsets.zero,
          //                     insetPadding: EdgeInsets.zero,
          //                     backgroundColor: Colors.black,
          //                     content: Container(
          //                       width: double.infinity,
          //                       height: 28.h,
          //                       margin: const EdgeInsets.all(15),
          //                       decoration: BoxDecoration(
          //                         color: blackColor,
          //                         borderRadius: BorderRadius.circular(6),
          //                         border:
          //                             Border.all(color: pinkColor, width: 1),
          //                       ),
          //                       padding: const EdgeInsets.all(15),
          //                       child: Column(
          //                         children: [
          //                           CustomText(
          //                             text: "Alert",
          //                             textColor: whiteColor,
          //                           ),
          //                           SizedBox(
          //                             height: 2.h,
          //                           ),
          //                           CustomText(
          //                             text:
          //                                 "This opportunity can't be accepted for this contractor, because work hours are more than 16 hours",
          //                             textColor: whiteColor,
          //                             textAlign: TextAlign.center,
          //                             textSize: 12,
          //                           ),
          //                           SizedBox(
          //                             height: 2.5.h,
          //                           ),
          //                           Row(
          //                             children: [
          //                               Expanded(
          //                                 child: Padding(
          //                                   padding: EdgeInsets.symmetric(
          //                                       horizontal:
          //                                           isTab() ? 10.w : 15.w),
          //                                   child: CustomStrokeBtn(
          //                                     onTap: () {
          //                                       Get.back();
          //                                     },
          //                                     title: "Close",
          //                                   ),
          //                                 ),
          //                               )
          //                             ],
          //                           ),
          //                         ],
          //                       ),
          //                     ),
          //                   ),
          //                 );
          //               } else {
          //                 hitToggleOpportunity(opportunity.opportunityId!,
          //                     opportunity.sId!, opportunity.response);
          //               }
          //             } else {
          //               hitToggleOpportunity(opportunity.opportunityId!,
          //                   opportunity.sId!, opportunity.response);
          //             }
          //           } else {
          //             hitToggleOpportunity(opportunity.opportunityId!,
          //                 opportunity.sId!, opportunity.response);
          //           }
          //           // hitToggleOpportunity(opportunity.opportunityId!,
          //           //     opportunity.sId!, opportunity.response);
          //         },
          //         child: Container(
          //           padding:
          //               const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          //           decoration: BoxDecoration(
          //             color:
          //                 containerColor, // Dynamic background color based on the status
          //             borderRadius: BorderRadius.circular(2),
          //           ),
          //           child: CustomText(
          //             text: statusText,
          //             textColor:
          //                 textColor, // Dynamic text color based on the status
          //             textSize: 8,
          //           ),
          //         ),
          //       ),
          //       const SizedBox(height: 4),
          //       Expanded(
          //         child: CustomText(
          //           text:
          //               "Updated at ${CustomWidgets.utcToTimezone(opportunity.updatedDate ?? "", timezone ?? "UTC")}",
          //           textSize: 8,
          //           textColor: whiteColor,
          //         ),
          //       ),
          //     ],
          //   ),
          //   contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          //   dense: true,
          //   isThreeLine: false,
          // ),
        ],
      ),
    );
  }

  void hitToggleOpportunity(
    String opportunityId,
    String contractorId,
    OpportunityResponse? response,
    String eventId, // Added eventId parameter
    String? positionId,
  ) async {
    isLoading.value = true;
    if (isLoading.value) {
      CustomWidgets.showLoader();
    }
    String newStatus = "pending";

    if (response != null) {
      if (response.applied == true) {
        newStatus = "applied";
      } else if (response.declined == true) {
        newStatus = "declined";
      } else if (response.pending == true) {
        newStatus = "pending";
      }
    }

    // log("new request $newStatus");
    final sendOpportunityController = Get.put(SendOpportunityController());

    await DioClient().patch(
      "${ApiUrls.toggleOpportunityResponse}?opportunityId=$opportunityId&contractorId=$contractorId",
      {
        "response": newStatus,
        "positionId": id,
        "sessionId": sessionId,
      },
    ).then((value) {
      isLoading.value = false;
      if (!isLoading.value) {
        Get.back(); // Close loader
      }

      if (value != null) {
        sendOpportunityController.scheduledConflictList.clear();
        sendOpportunityController.holdDownBookingList.clear();
        sendOpportunityController.warningContractor.clear();

        var responseData = value.data;
        var message = responseData['message'] ?? "";

        var isConflict = responseData['isConflict'] ?? [];
        if (isConflict == true ||
            responseData['warnings'] != null ||
            responseData['holdDownContractors'] != null ||
            responseData['scheduledConflict'] != null) {
          // var warningsRaw = responseData['warnings'] ?? [];
          HoldDownAndScheduleBooking? holdDownBookingData;
          HoldDownAndScheduleBooking? scheduledConflictData;
          OpportunityWarning? warningData;

          if (responseData['holdDownContractors'] != null &&
              responseData['holdDownContractors'] is Map<String, dynamic>) {
            holdDownBookingData = HoldDownAndScheduleBooking.fromJson(
                responseData['holdDownContractors']);
          }

          if (responseData['scheduledConflict'] != null &&
              responseData['scheduledConflict'] is Map<String, dynamic>) {
            scheduledConflictData = HoldDownAndScheduleBooking.fromJson(
                responseData['scheduledConflict']);
          }
          if (responseData['warnings'] != null &&
              responseData['warnings'] is Map<String, dynamic>) {
            warningData = OpportunityWarning.fromJson(responseData['warnings']);
          }
          // var conflicts = (conflictsRaw as List<dynamic>)
          //     .map((conflict) => OpportunityConflict.fromJson(conflict))
          //     .toList();

          // if (warningData?.contractors != null) {
          // warningContractor.addAll(warningData?.contractors ?? []);
          // }
          // var warnings = (warningsRaw as List<dynamic>)
          //     .map((warnings) => OpportunityWarning.fromJson(warnings))
          //     .toList();
          if (holdDownBookingData?.contractors != null) {
            sendOpportunityController.holdDownBookingList
                .addAll(holdDownBookingData?.contractors ?? []);
          }
          if (warningData?.contractors != null) {
            sendOpportunityController.warningContractor
                .addAll(warningData?.contractors ?? []);
          }

          if (scheduledConflictData?.contractors != null) {
            sendOpportunityController.scheduledConflictList
                .addAll(scheduledConflictData?.contractors ?? []);
          }
          // holdDownBookingList.addAll(holdDownBookingData?.contractors ?? []);
          // scheduledConflictList
          //     .addAll(scheduledConflictData?.contractors ?? []);
          // var scheduledConflictData =
          //     HoldDownAndScheduleBooking.fromJson(scheduledConflict);

          final hasWarning = warningData?.contractors?.isNotEmpty ?? false;
          final hasHoldDown =
              holdDownBookingData?.contractors?.isNotEmpty ?? false;
          final hasScheduleConflict =
              scheduledConflictData?.contractors?.isNotEmpty ?? false;
          bool isBothConfilct = hasHoldDown && hasScheduleConflict;

          if (hasWarning || hasHoldDown || hasScheduleConflict) {
            CustomAlertDialog.showOpportunitySendConflictAlert(
              eventId: eventId,
              sessionId: sessionId,
              warning: warningData,
              isFromViewOpportunity: true,
              isBothConfilct: isBothConfilct,
              onTap: () {
                Get.back();
                hitToggleOpportunityAnyway(
                  eventId: opportunityId,
                  sessionId: sessionId ?? "",
                  positionId: positionId ?? "",
                  payload: {
                    "response": newStatus,
                    "contractorId": contractorId,
                  },
                );
              },
              holdDownContractors: holdDownBookingData,
              scheduledConflict: scheduledConflictData,
              isOnlyWarning: false,
            );
          } else {
            // No conflicts or warnings
            CustomWidgets.successSnackBar(content: message);
          }
        }
        // Default refresh
        else {
          hitGetOpportunitiesApi(sessionId!, id!);
        }
      }
    }).catchError((error) {
      isLoading.value = false;
      CustomWidgets.errorSnackBar(content: "An error occurred: $error");
    });
  }

  void hitToggleOpportunityAnyway({
    required String eventId,
    required String sessionId,
    required String positionId,
    required Map<String, dynamic> payload,
  }) async {
    CustomWidgets.showLoader();

    String url =
        "${ApiUrls.toggleOpportunityResponseAnyway}?positionId=$positionId&sessionId=$sessionId&Id=$eventId";
    try {
      // Make the PUT request with the correctly formatted payload
      await DioClient().patch(url, payload).then((value) {
        Get.back();
        if (value != null && value.statusCode == 200) {
          var responseData = value.data;
          if (responseData['success'] == true) {
            var message = responseData['message'] ?? "";
            CustomWidgets.successSnackBar(content: message);
            WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
              hitGetOpportunitiesApi(sessionId, id!);
              Get.back();
            });
          } else {
            CustomWidgets.errorSnackBar(content: responseData['message']);
          }
        }
      });
    } catch (error) {
      //CustomWidgets.errorSnackBar(content: "Something went wrong");
    }
  }

  hitGetOpportunitiesApi(String sessionId, String positionId) async {
    isLoading.value = true;
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });

    await DioClient()
        .get(
            "${ApiUrls.viewOpportunitiesV3}?sessionId=$sessionId&positionId=$positionId")
        .then((value) {
      isLoading.value = false;
      CustomWidgets.hideLoader();
      if (value != null) {
        var response = ListResponse<OpportunitiesModel>.fromJson(
          value.data,
          (json) => OpportunitiesModel.fromJson(json),
        );
        if (response.success ?? false) {
          opportunitiesList.assignAll(response.data ?? []);
        } else {
          // CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}
