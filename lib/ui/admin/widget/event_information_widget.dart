import 'package:flutter/material.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/widget/admin_client_detail_widget.dart';
import 'package:showphaze/ui/admin/widget/event_billing_details.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_message_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_event_name_venue_widget.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/notes_icon_widget.dart';
import 'package:sizer/sizer.dart';
import 'package:get/get.dart';

import 'text_message_dialog.dart';
import 'text_messages_history_dialog.dart';

class EventInformationWidget extends StatelessWidget {
  final EventData? eventData;
  final bool? isClientDetails;

  EventInformationWidget({super.key, this.eventData, this.isClientDetails});
  final notesMessageController = Get.put(NotesMessageController());
  final notesController = Get.find<NotesController>();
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

  AdminApprovedEventAndPositionsController approvedEventAndPositionsController =
      Get.put(AdminApprovedEventAndPositionsController());
  @override
  Widget build(BuildContext context) {
    final userModel = Get.find<Storage>().restoreUserData();
    final event =
        approvedEventAndPositionsController.newRequestDetailModel.value;
    final clients = [...?event.secClientData, event.client];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CustomText(
              text: "Event Information",
              textColor: whiteColor,
              textSize: 15,
            ),
            Container(
              alignment: Alignment.topRight,
              padding: EdgeInsets.only(right: 2.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Text Message Button
                  if (userModel.userRole != "coordinator")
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
                  InkWell(
                    onTap: () {
                      String roomId = notesController.notesList
                              .where((note) => note.eventId == eventData?.sId)
                              .firstOrNull
                              ?.chatId ??
                          "";
                      Get.toNamed(Routes.notesOneToOneScreen, arguments: {
                        "eventId": eventData?.sId,
                        "roomId": roomId,
                        "timeZone": eventData?.eventTimeZone ?? "",
                        "controller": notesController,
                        "notesMessageController": notesMessageController,
                      });
                    },
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Image(
                            image:
                                const AssetImage("assets/images/ic_notes.png"),
                            height: isTab() ? 4.5.h : 3.5.h),
                        // @ sign at top for assigned events
                        Obx(
                          () => (notesController
                                          .getAssigneeNotesCountByEventId(
                                              eventData?.sId ?? "")
                                          .value ??
                                      0) >
                                  0
                              ? const NotesMentionWidget()
                              : const SizedBox.shrink(),
                        ),
                        // Unread count at bottom
                        Obx(
                          () => (notesController
                                          .getUnreadNotesCountByEventId(
                                              eventData?.sId ?? "")
                                          .value ??
                                      0) >
                                  0
                              ? NotesUnreadCount(
                                  unreadCount: notesController
                                          .getUnreadNotesCountByEventId(
                                              eventData?.sId ?? "")
                                          .value ??
                                      0)
                              // Positioned(
                              //     right: -5,
                              //     top: -5,
                              //     child: Container(
                              //       padding: const EdgeInsets.all(4),
                              //       decoration: const BoxDecoration(
                              //         color: pinkColor,
                              //         shape: BoxShape.circle,
                              //       ),
                              //       constraints: const BoxConstraints(
                              //         minWidth: 20,
                              //         minHeight: 20,
                              //       ),
                              //       child: Text(
                              //         (notesController
                              //                         .getUnreadNotesCountByEventId(
                              //                             eventData?.sId ?? "")
                              //                         .value ??
                              //                     0) <
                              //                 100
                              //             ? (notesController
                              //                         .getUnreadNotesCountByEventId(
                              //                             eventData?.sId ?? "")
                              //                         .value ??
                              //                     0)
                              //                 .toString()
                              //             : "99+",
                              //         style: const TextStyle(
                              //           color: Colors.white,
                              //           fontSize: 12,
                              //           fontWeight: FontWeight.bold,
                              //         ),
                              //         textAlign: TextAlign.center,
                              //       ),
                              //     ),
                              //   )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(
          height: 1.h,
        ),
        Container(
          decoration: BoxDecoration(
              border: Border.all(color: pinkColor),
              borderRadius: BorderRadius.circular(5)),
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CommonEventNameVenueWidget(
                  eventName: eventData?.eventName ?? "",
                  eventVenue: eventData?.eventVenue ?? ""),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: "Date Start: ",
                          textColor: pinkColor,
                          textSize: isTab() ? 3.8.sp : 10,
                        ),
                        CustomText(
                          text: CustomWidgets.formattedStringDates(
                              eventData?.eventStart ?? ""),
                          textColor: whiteColor,
                          textSize: isTab() ? 3.8.sp : 10,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  Expanded(
                    child: Column(
                      // mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: "Date Ends: ",
                          textColor: pinkColor,
                          textSize: isTab() ? 3.8.sp : 10,
                        ),
                        CustomText(
                          text: CustomWidgets.formattedStringDates(
                              eventData?.eventEnd ?? ""),
                          textColor: whiteColor,
                          textSize: isTab() ? 3.8.sp : 10,
                        ),
                      ],
                    ),
                  )
                ],
              ),
              SizedBox(
                height: 0.5.h,
              ),
              const CustomText(
                text: "Venue Address: ",
                textColor: pinkColor,
                textSize: 11,
              ),
              CustomText(
                text: [
                  eventData?.eventVenue,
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
              if (isClientDetails ?? false)
                Divider(
                  color: pinkColor,
                ),
              if (isClientDetails ?? false)
                // Column(
                //   crossAxisAlignment: CrossAxisAlignment.start,
                //   children: [
                //     const CustomText(
                //         text: "Client Details",
                //         textColor: whiteColor,
                //         textSize: 12),
                //     Wrap(
                //       children: [
                //         ...() {
                //           // Remove duplicates based on client ID
                //           final seenIds = <String>{};
                //           final uniqueClients = clients
                //               .where((client) =>
                //                   client != null && client.id != null)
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
                //                     final RenderBox overlay =
                //                         Overlay.of(context)
                //                             .context
                //                             .findRenderObject() as RenderBox;

                //                     showMenu(
                //                       color: blackColor,
                //                       position: RelativeRect.fromRect(
                //                         details.globalPosition &
                //                             const Size(40, 40),
                //                         Offset.zero & overlay.size,
                //                       ),
                //                       context: context,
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
                //                                     text: client?.companyName ??
                //                                         "",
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
                //                     style: TextStyle(
                //                         color: Colors.white, fontSize: 12),
                //                   ),
                //               ],
                //             );
                //           }).toList();
                //         }(),
                //       ],
                //     ),
                //     SizedBox(height: 1.h),
                //     EventBillingDetails(
                //         clientDetails:
                //             event?.client?.businessProfileId?.clientDetails ??
                //                 ClientDetails())
                //   ],
                // )
                AdminClientDetailWidget(
                  clientDetails:
                      event?.client?.businessProfileId?.clientDetails ??
                          ClientDetails(),
                  clients: clients,
                )
            ],
          ),
        ),
      ],
    );
  }
}
