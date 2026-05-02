import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/admin/home/estimate/controller/estimateController.dart';
import 'package:showphaze/ui/admin/home/estimate/widgets/dialouge.dart';
import 'package:showphaze/ui/admin/widget/admin_client_detail_widget.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/event_billing_details.dart';
import 'package:showphaze/ui/admin/widget/text_messages_history_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_event_name_venue_widget.dart';
import 'package:showphaze/widgets/custom_search_dropdown.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/notes_icon_widget.dart';
import 'package:sizer/sizer.dart';
import 'dart:developer' as developer;

import '../../../widget/custom_alert_dialog.dart';

class EventDetailPage extends StatelessWidget {
  final dynamic eventData;
  final TabController tabController;
  final dynamic notesController;
  final dynamic notesMessageController;
  final dynamic sessionNameFocusNode;
  final dynamic showEditDialog;
  final dynamic showPasswordDialog;

  EventDetailPage(
      {Key? key,
      required this.eventData,
      required this.tabController,
      required this.notesController,
      required this.notesMessageController,
      required this.sessionNameFocusNode,
      required this.showEditDialog,
      required this.showPasswordDialog})
      : super(key: key);

  final estimateController = Get.put(Estimatecontroller());

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      backgroundColor: pinkColor,
      color: whiteColor,
      onRefresh: () async {
        await estimateController
            .hitGetActionRequiredDetailApi(eventData.sId ?? 0);
        estimateController.sessionsList.clear();
        if (estimateController.sessionsList.isEmpty) {
          estimateController.hitGetSessionsApi(
              eventIds: eventData.sId, hideLoader: false);
        }
      },
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 1.h),
            _buildEstimateRevisedBanner(),
            // _buildCoordinatorDropdown(),
            SizedBox(height: 1.h),
            _buildEventInformationSection(context),
            SizedBox(height: 1.h),
            _buildSessionsSection(context),
          ],
        ),
      ),
    );
  }

  void _showTextMessagesHistoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return TextMessagesHistoryDialog(
          eventId: eventData?.sId ?? "",
          eventName: eventData?.eventName ?? "",
        );
      },
    );
  }

  Widget _buildEstimateRevisedBanner() {
    return Obx(() {
      return (estimateController.isEventEditedAfterEstimate.value == true)
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.all(4),
              margin: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                color: pinkColor,
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(5),
              ),
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text:
                          'The estimate for this event has been revised. Send the revised estimate to the client for approval.  ',
                      style: TextStyle(
                        color: whiteColor,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: InkWell(
                        onTap: () async {
                          CustomAlertDialog.showAlertDialog(
                              onTap: () {
                                Get.back();
                              },
                              title: "Alert",
                              subTitle:
                                  "This feature is currently available on the web app and will be coming to the mobile app soon.",
                              btnText: "Ok");
                          // tabController.animateTo(1);
                        },
                        child: const CustomText(
                          text: "Send",
                          textColor: darkBlueColor,
                          fontWeight: FontWeight.w700,
                          textSize: 12,
                          underline: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : const SizedBox.shrink();
    });
  }

  Widget _buildCoordinatorDropdown() {
    return Obx(
      () => CustomSearchDropdown(
        heading: "Assign Coordinator",
        scrollController: estimateController.allCoordinatorScroll,
        items: estimateController.coordinatorDropdownList
            .map((e) => CoordinatorData(
                  fullName: e.fullName,
                  sId: e.sId,
                ))
            .toList(),
        displayText: (dynamic e) => e.fullName ?? "",
        selectedText: (dynamic e) => e.fullName ?? "",
        selectedValue: "",
        selectedItems:
            estimateController.newRequestDetailModel.value.coordinatorData ??
                [],
        onSearchNotFound: (query) async {
          if (query.isEmpty) {
            estimateController.clearCoordinatorSearchList();
          }
          await estimateController.hitGetAllCoordinatorsApi(search: query);
          // Return the new search list for the dropdown to use
          return estimateController.getAllAdminCoordinatorsSearchList;
        },
        onDeleted: (value) {
          // setState(() {});
          WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
            CustomWidgets.showLoader();
          });
          DioClient().patch(
              "${ApiUrls.removeCoordinator}/${estimateController.newRequestDetailModel.value.eventData!.sId}",
              {
                "coordinatorId": value,
              }).then((value) {
            Get.back();
            if (value != null) {
              var response = SingleResponse<NewRequestDetailModel>.fromJson(
                value.data,
                (json) => NewRequestDetailModel.fromJson(json),
              );
              if (response.success ?? false) {
                // CustomWidgets.successSnackBar(
                //     content: response.message.toString());
                estimateController.hitGetActionRequiredDetailApi(
                    estimateController.estimate.value.sId ?? 0);
              } else {
                CustomWidgets.errorSnackBar(
                    content: response.message.toString());
              }
            }
          });
        },
        onChanged: (value) {
          estimateController.selectedCoordinator.value = estimateController
              .getAllAdminCoordinatorsList
              .firstWhere((element) => element.sId == value);
          developer.log(
              "Selected Coordinator: ${estimateController.selectedCoordinator.value.firstName}");
          // setState(() {});
          WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
            CustomWidgets.showLoader();
          });
          DioClient().patch(
              "${ApiUrls.assignCoordinator}/${estimateController.newRequestDetailModel.value.eventData!.sId}",
              {
                "assignCoordinatorId":
                    estimateController.selectedCoordinator.value.sId,
              }).then((value) {
            CustomWidgets.hideLoader();

            if (value != null) {
              var response = SingleResponse<NewRequestDetailModel>.fromJson(
                value.data,
                (json) => NewRequestDetailModel.fromJson(json),
              );
              if (response.success ?? false) {
                // CustomWidgets.successSnackBar(
                //     content: response.message.toString());
                estimateController.hitGetActionRequiredDetailApi(
                    estimateController.estimate.value.sId ?? 0);
              } else {
                CustomWidgets.errorSnackBar(
                    content: response.message.toString());
              }
            }
          });
        },
      ),
    );
  }

  Widget _buildEventInformationSection(BuildContext context) {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CustomText(
                text: "Event Information",
                textColor: whiteColor,
                textSize: 15,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Text Message Button
                  InkWell(
                    onTap: () {
                      _showTextMessagesHistoryDialog(context);
                    },
                    child: const Icon(
                      Icons.message_outlined,
                      color: whiteColor,
                      size: 30,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  _buildNotesIcon(),
                ],
              ),
            ],
          ),
          SizedBox(height: 0.5.h),
          _buildEventDetailsContainer(),
          SizedBox(height: 1.h),
          const CustomText(
            text: "Contact Information",
            textColor: whiteColor,
            textSize: 15,
          ),
          SizedBox(height: 0.5.h),
          _buildContactDetailsContainer(),
        ],
      );
    });
  }

  Widget _buildNotesIcon() {
    return Container(
      alignment: Alignment.topRight,
      padding: EdgeInsets.only(right: 2.w),
      child: InkWell(
        onTap: () {
          final filteredNotes = notesController.notesList
              .where((note) => note.eventId == eventData?.sId)
              .toList();
          String roomId = filteredNotes.isNotEmpty
              ? (filteredNotes.first.chatId ?? "")
              : "";
          Get.toNamed(Routes.notesOneToOneScreen, arguments: {
            "eventId": eventData?.sId,
            "roomId": roomId,
            "timeZone": estimateController.estimate.value.eventTimeZone,
            "controller": notesController,
            "notesMessageController": notesMessageController,
          });
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Image(
              image: const AssetImage("assets/images/ic_notes.png"),
              height: isTab() ? 4.5.h : 3.5.h,
            ),
            _buildAssigneeNotesCount(),
            _buildUnreadNotesCount(),
          ],
        ),
      ),
    );
  }

  Widget _buildAssigneeNotesCount() {
    return Obx(
      () => (notesController
                      .getAssigneeNotesCountByEventId(eventData?.sId ?? "")
                      .value ??
                  0) >
              0
          ? const NotesMentionWidget()
          : const SizedBox.shrink(),
    );
  }

  Widget _buildUnreadNotesCount() {
    return Obx(
      () => (notesController
                      .getUnreadNotesCountByEventId(eventData?.sId ?? "")
                      .value ??
                  0) >
              0
          ? Positioned(
              right: -5,
              top: -5,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: pinkColor,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 20,
                  minHeight: 20,
                ),
                child: Text(
                  (notesController
                                  .getUnreadNotesCountByEventId(
                                      eventData?.sId ?? "")
                                  .value ??
                              0) <
                          100
                      ? (notesController
                                  .getUnreadNotesCountByEventId(
                                      eventData?.sId ?? "")
                                  .value ??
                              0)
                          .toString()
                      : "99+",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildEventDetailsContainer() {
    final clients = [
      ...?estimateController.newRequestDetailModel.value.secClientData,
      estimateController.newRequestDetailModel.value.client
    ];
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor),
        borderRadius: BorderRadius.circular(5),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonEventNameVenueWidget(
            eventName: estimateController.estimate.value.eventName ?? "",
            eventVenue: estimateController.estimate.value.eventVenue ?? "",
          ),
          SizedBox(height: 0.5.h),
          Row(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: "Date Start: ",
                      textColor: pinkColor,
                      textSize: isTab() ? 3.8.sp : 10,
                    ),
                    Expanded(
                      child: CustomText(
                        text: CustomWidgets.formattedStringDates(
                            estimateController.estimate.value.eventStart ?? ""),
                        textColor: whiteColor,
                        textSize: isTab() ? 3.8.sp : 10,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: "Date Ends: ",
                      textColor: pinkColor,
                      textSize: isTab() ? 3.8.sp : 10,
                    ),
                    Expanded(
                      child: CustomText(
                        text: CustomWidgets.formattedStringDates(
                            estimateController.estimate.value.eventEnd ?? ""),
                        textColor: whiteColor,
                        textSize: isTab() ? 3.8.sp : 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 0.5.h),
          const CustomText(
            text: "Venue Address: ",
            textColor: pinkColor,
            textSize: 11,
          ),
          CustomText(
            text: [
              eventData?.venue,
              eventData?.venueAddressLine1,
              eventData?.venueAddressLine2,
              eventData?.venueCity,
              eventData?.venueState,
              eventData?.venueZipCode
            ]
                .where((part) => part != null && part.trim().isNotEmpty)
                .join(', '),
            textColor: whiteColor,
            textSize: 12,
          ),
          SizedBox(
            height: 0.5.h,
          ),
          Divider(
            color: pinkColor,
          ),
          // Column(
          //   crossAxisAlignment: CrossAxisAlignment.start,
          //   children: [
          //     const CustomText(
          //         text: "Client Details", textColor: whiteColor, textSize: 12),
          //     Wrap(
          //       children: [
          //         ...() {
          //           // Remove duplicates based on client ID
          //           final seenIds = <String>{};
          //           final uniqueClients = clients
          //               .where((client) => client != null && client.id != null)
          //               .where((client) {
          //             if (seenIds.contains(client?.id)) {
          //               return false;
          //             }
          //             seenIds.add(client?.id ?? "");
          //             return true;
          //           }).toList();

          //           return uniqueClients.asMap().entries.map((entry) {
          //             final index = entry.key;
          //             final client = entry.value;
          //             String displayName;
          //             if ((client?.companyName?.isNotEmpty ?? false)) {
          //               displayName = client!.companyName!;
          //             } else {
          //               displayName =
          //                   "${client?.firstName ?? ""} ${client?.lastName ?? ""}"
          //                       .trim();
          //             }

          //             bool isLast = index == (uniqueClients.length - 1);

          //             return Row(
          //               mainAxisSize: MainAxisSize.min,
          //               children: [
          //                 InkWell(
          //                   onTapDown: (TapDownDetails details) {
          //                     final RenderBox overlay = Overlay.of(Get.context!)
          //                         .context
          //                         .findRenderObject() as RenderBox;

          //                     showMenu(
          //                       color: blackColor,
          //                       position: RelativeRect.fromRect(
          //                         details.globalPosition & const Size(40, 40),
          //                         Offset.zero & overlay.size,
          //                       ),
          //                       context: Get.context!,
          //                       items: [
          //                         PopupMenuItem(
          //                             height: 0,
          //                             child: Row(
          //                               children: [
          //                                 const CustomText(
          //                                   text: "Name: ",
          //                                   textColor: pinkColor,
          //                                   textSize: 10,
          //                                 ),
          //                                 CustomText(
          //                                   text:
          //                                       "${client?.firstName ?? ""} ${client?.lastName ?? ""}",
          //                                   textColor: whiteColor,
          //                                   fontWeight: FontWeight.w300,
          //                                   textSize: 10,
          //                                 )
          //                               ],
          //                             )),
          //                         PopupMenuItem(
          //                             height: 0,
          //                             child: Row(
          //                               children: [
          //                                 const CustomText(
          //                                   text: "Email: ",
          //                                   textColor: pinkColor,
          //                                   textSize: 10,
          //                                 ),
          //                                 CustomText(
          //                                   text: client?.email ?? "",
          //                                   textColor: whiteColor,
          //                                   fontWeight: FontWeight.w300,
          //                                   textSize: 10,
          //                                 )
          //                               ],
          //                             )),
          //                         PopupMenuItem(
          //                             height: 0,
          //                             child: Row(
          //                               children: [
          //                                 const CustomText(
          //                                   text: "Mobile: ",
          //                                   textColor: pinkColor,
          //                                   textSize: 10,
          //                                 ),
          //                                 CustomText(
          //                                   text: CustomWidgets
          //                                       .formatMobileNumber(
          //                                           client?.mobile ?? ""),
          //                                   textColor: whiteColor,
          //                                   fontWeight: FontWeight.w300,
          //                                   textSize: 10,
          //                                 )
          //                               ],
          //                             )),
          //                         if ((client?.companyName?.trim() ?? "")
          //                             .isNotEmpty)
          //                           PopupMenuItem(
          //                               height: 0,
          //                               child: Row(
          //                                 children: [
          //                                   const CustomText(
          //                                     text: "Company: ",
          //                                     textColor: pinkColor,
          //                                     textSize: 10,
          //                                   ),
          //                                   CustomText(
          //                                     text: client?.companyName ?? "",
          //                                     textColor: whiteColor,
          //                                     fontWeight: FontWeight.w300,
          //                                     textSize: 10,
          //                                   )
          //                                 ],
          //                               )),
          //                       ],
          //                     );
          //                   },
          //                   child: CustomText(
          //                     underline: true,
          //                     text: displayName,
          //                     textColor: whiteColor,
          //                     textSize: 12,
          //                   ),
          //                 ),
          //                 if (!isLast)
          //                   const Text(
          //                     ', ',
          //                     style:
          //                         TextStyle(color: Colors.white, fontSize: 12),
          //                   ),
          //               ],
          //             );
          //           }).toList();
          //         }(),
          //       ],
          //     ),
          //     SizedBox(height: 1.h),
          //     EventBillingDetails(
          //         clientDetails: estimateController.newRequestDetailModel.value
          //                 .client?.businessProfileId?.clientDetails ??
          //             ClientDetails())
          //   ],
          // )
          AdminClientDetailWidget(
            clientDetails: estimateController.newRequestDetailModel.value.client
                    ?.businessProfileId?.clientDetails ??
                ClientDetails(),
            clients: clients,
          ),
        ],
      ),
    );
  }

  Widget _buildContactDetailsContainer() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor),
        borderRadius: BorderRadius.circular(5),
      ),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CustomText(
                text: "Full Name: ",
                textColor: pinkColor,
                textSize: 11,
              ),
              Expanded(
                child: CustomText(
                  text:
                      "${estimateController.contactInfo.firstName ?? ""} ${estimateController.contactInfo.lastName ?? ""}",
                  textColor: whiteColor,
                  textSize: 12,
                ),
              ),
            ],
          ),
          SizedBox(height: 0.5.h),
          Row(
            children: [
              const CustomText(
                text: "Phone: ",
                textColor: pinkColor,
                textSize: 11,
              ),
              Expanded(
                child: CustomText(
                  text: CustomWidgets.formatMobileNumber(
                      estimateController.contactInfo.mobile ?? ""),
                  textColor: whiteColor,
                  textSize: 12,
                ),
              ),
            ],
          ),
          SizedBox(height: 0.5.h),
          Row(
            children: [
              const CustomText(
                text: "Email: ",
                textColor: pinkColor,
                textSize: 11,
              ),
              Expanded(
                child: CustomText(
                  text: estimateController.contactInfo.email ?? "",
                  textColor: whiteColor,
                  textSize: 12,
                ),
              ),
            ],
          ),
          SizedBox(height: 0.5.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CustomText(
                text: "Company Name: ",
                textColor: pinkColor,
                textSize: 12,
              ),
              Expanded(
                child: CustomText(
                  text: estimateController.contactInfo.company ?? "",
                  textColor: whiteColor,
                  textSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSessionsSection(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const CustomText(
              text: "Sessions",
              textColor: whiteColor,
              textSize: 15,
            ),
            const Spacer(),
            _buildAddSessionButton(),
          ],
        ),
        SizedBox(height: 0.5.h),
        Obx(
          () => ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: estimateController.sessionsList.length,
            itemBuilder: (context, index) {
              var sessionInfo = estimateController.sessionsList[index];
              return _buildSessionItem(context, sessionInfo, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAddSessionButton() {
    return InkWell(
      onTap: () {
        NewRequestDetailModel model =
            estimateController.newRequestDetailModel.value;
        if (estimateController.isSameAddressAsEvent.value) {
          estimateController.sessionCheckInLocation.text =
              model.eventData?.eventVenue ?? "";
        } else {
          estimateController.sessionCheckInLocation.text = "";
        }
        EstimateBoxes().showAddSessionDialog(
            estimateController.estimate.value.eventStart,
            estimateController.estimate.value.eventEnd,
            sessionNameFocusNode);
      },
      child: Container(
        height: 5.h,
        width: 5.h,
        margin: const EdgeInsets.only(bottom: 5),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFF00FF),
              Color(0xFF8F00FF),
            ],
            begin: FractionalOffset(0.0, 0.0),
            end: FractionalOffset(1.0, 0.0),
            stops: [0.0, 1.0],
            tileMode: TileMode.clamp,
          ),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: whiteColor),
        ),
        child: const Center(
          child: Icon(
            Icons.add,
            color: whiteColor,
            size: 25,
          ),
        ),
      ),
    );
  }

  Widget _buildSessionItem(
      BuildContext context, dynamic sessionInfo, int index) {
    return InkWell(
      onTap: () {
        Get.toNamed(
          Routes.estimatePositionsAdminScreen,
          arguments: {
            'startDate': sessionInfo.sessionStart,
            'endDate': sessionInfo.sessionEnd,
            "id": sessionInfo.sId,
            "isFromEventTab": true,
            "isFromEstimateTab": false,
            "eventId": estimateController.estimate.value.sId
          },
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        margin: const EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(
          border: Border.all(color: pinkColor),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: CustomText(
                    text: sessionInfo.sessionName ?? "Meeting Room 1",
                    textColor: whiteColor,
                    textSize: 13,
                  ),
                ),
                SizedBox(width: 2.w),
                Image(
                  image: const AssetImage("assets/images/ic_star.png"),
                  height: 2.h,
                ),
                SizedBox(width: 2.w),
                // "${buildYourEventController.sessionInfoModel.value.positionsCount} Positions - ${buildYourEventController.sessionInfoModel.value.shiftCount} Shifts",
                CustomText(
                  text:
                      "${sessionInfo.positionsCount} Positions - ${sessionInfo.shiftCount} Shifts",
                  textColor: pinkColor,
                  fontWeight: FontWeight.w300,
                  textSize: 12,
                ),
              ],
            ),
            SizedBox(height: 1.h),
            CustomText(
              text:
                  "Start from ${CustomWidgets.formattedStringDateYy(sessionInfo.sessionStart ?? '')} - Ends at ${CustomWidgets.formattedStringDateYy(sessionInfo.sessionEnd ?? '')}" ??
                      "",
              textColor: whiteColor,
              fontWeight: FontWeight.w300,
              textSize: 10,
            ),
            SizedBox(height: 1.5.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        showEditDialog(sessionInfo, sessionInfo.sessionStart,
                            sessionInfo.sessionEnd);
                      },
                      child: Image(
                        image:
                            const AssetImage("assets/images/ic_edit_admin.png"),
                        height: 4.25.h,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    InkWell(
                      onTap: () {
                        showPasswordDialog(sessionInfo, index);
                      },
                      child: Image(
                        image: const AssetImage(
                            "assets/images/ic_delete_admin.png"),
                        height: 4.2.h,
                      ),
                    ),
                  ],
                ),
                const CustomText(
                  text: "View Details",
                  textColor: greenColor,
                  fontWeight: FontWeight.w700,
                  underline: true,
                  textSize: 10,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
