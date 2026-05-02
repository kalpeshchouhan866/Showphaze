import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/base_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/notifications_services.dart';
import 'package:showphaze/ui/admin/home/new_request/controllers/new_request_controller.dart';
import 'package:showphaze/ui/admin/users/controller/admin_client_add_controller.dart';
import 'package:showphaze/ui/admin/users/controller/user_admin_controller.dart';
import 'package:showphaze/ui/admin/widget/admin_client_detail_widget.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/edit_client_compare_billing_dialog.dart';
import 'package:showphaze/ui/admin/widget/event_billing_details.dart';
import 'package:showphaze/ui/admin/widget/text_messages_history_dialog.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_message_controller.dart';
import 'package:showphaze/utils/get_state_short_name.dart';
import 'package:showphaze/widgets/client_billing_address_widget.dart';
import 'package:showphaze/widgets/client_company_detail_widget.dart';
import 'package:showphaze/widgets/client_personal_details_widget.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_event_name_venue_widget.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_search_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/notes_icon_widget.dart';
import 'package:sizer/sizer.dart';

import '../../../network/model/admin_model/admin_user.dart';
import '../../../network/model/session_info_model.dart';
import '../../../network/model/user_model.dart';
import '../../../routes/Routes.dart';
import '../../../storage/get_storage.dart';
import '../../../widgets/phone_formatter.dart';
import '../home/helper/freelance_badge.dart';

class NewRequestEventDetailTab extends StatefulWidget {
  final List<UserData>? getAllActiveCoordinatorsList;

  final NewRequestDetailModel? event;

  final EventData? eventData;

  final ContactInformationData? contactInformationData;

  final List<SessionData>? sessionData;

  final NewRequestController? newRequestController;
  final NotesController? notesController;
  final NotesMessageController? notesMessageController;
  final dynamic events;

  UserData? selectedCoordinator;
  NewRequestEventDetailTab(
      {super.key,
      this.getAllActiveCoordinatorsList,
      this.event,
      this.eventData,
      this.contactInformationData,
      this.sessionData,
      this.newRequestController,
      this.selectedCoordinator,
      this.notesController,
      this.notesMessageController,
      this.events});

  @override
  State<NewRequestEventDetailTab> createState() =>
      _NewRequestEventDetailTabState();
}

class _NewRequestEventDetailTabState extends State<NewRequestEventDetailTab>
    with TickerProviderStateMixin {
  final sessionNameController = TextEditingController();
  final sessionStartDateController = TextEditingController();
  final sessionEndDateController = TextEditingController();
  final sessionPointOfContact = TextEditingController();
  final sessionContactPhoneController = TextEditingController();
  final sessionCheckInLocation = TextEditingController();
  final address1Controller = TextEditingController();
  final address2Controller = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final zipCodeController = TextEditingController();
  final poNumberController = TextEditingController();
  late TabController tabController;

  final searchExistingClient = Get.put(SubmitUserAdmin());
  final searchClientController = TextEditingController();
  Timer? _searchDebounce;
  final FocusNode sessionNameFocusNode = FocusNode();
  final buildYourEventController = Get.put(BuildYourEventController());
  bool isClientDetailsExpanded = false;

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    widget.newRequestController?.eventId.value = widget.events.sId!;
    for (var session in widget.sessionData!) {
      log("session: ${session.sessionContactPoint}");
      buildYourEventController.addSessionPointOfContact(
          session.sessionContactPoint ?? "", session.mobile ?? "");
    }
    buildYourEventController.addSessionPointOfContact(
        "${widget.contactInformationData?.firstName ?? ""} ${widget.contactInformationData?.lastName ?? ""}",
        widget.contactInformationData?.mobile ?? "");
    // widget.newRequestController.hitGetAdminSessionsApi(hideLoader: false);

    super.initState();
  }

  @override
  void dispose() {
    buildYourEventController.sessionPointOfContactList.clear();
    _searchDebounce?.cancel();
    searchClientController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userModel = Get.find<Storage>().restoreUserData();

    final clients = [...?widget.event?.secClientData, widget.event?.client];
    return RefreshIndicator(
      backgroundColor: pinkColor,
      color: whiteColor,
      onRefresh: () async {
        await widget.newRequestController
            ?.hitGetActionRequiredDetailApi(widget.eventData?.sId ?? '');
      },
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 1.h,
            ),

            Row(
              mainAxisAlignment: (userModel.userRole != "coordinator")
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (userModel.userRole != "coordinator")
                  CustomText(
                    text: "Client: ",
                    textColor: pinkColor,
                    textSize: isTab() ? 4.sp : 8.sp,
                  ),
                if (userModel.userRole != "coordinator")
                  widget.event?.client != null &&
                          widget.event?.client?.firstName != null
                      ? Expanded(
                          child: InkWell(
                            onTapDown: (TapDownDetails details) {
                              final RenderBox overlay = Overlay.of(context)
                                  .context
                                  .findRenderObject() as RenderBox;

                              showMenu(
                                  color: blackColor,
                                  position: RelativeRect.fromRect(
                                    details.globalPosition &
                                        const Size(
                                            40, 40), // position of the tap
                                    Offset.zero &
                                        overlay.size, // area of the screen
                                  ),
                                  context: context,
                                  items: [
                                    PopupMenuItem(
                                        height: 0,
                                        child: Row(
                                          children: [
                                            const CustomText(
                                              text: "Name: ",
                                              textColor: pinkColor,
                                              textSize: 10,
                                            ),
                                            CustomText(
                                              text:
                                                  "${widget.event?.client?.firstName ?? ""} ${widget.event?.client?.lastName ?? ""}",
                                              textColor: whiteColor,
                                              fontWeight: FontWeight.w300,
                                              textSize: 10,
                                            )
                                          ],
                                        )),
                                    PopupMenuItem(
                                        height: 0,
                                        child: Row(
                                          children: [
                                            const CustomText(
                                              text: "Email: ",
                                              textColor: pinkColor,
                                              textSize: 10,
                                            ),
                                            Expanded(
                                              child: CustomText(
                                                text: widget
                                                        .event?.client?.email ??
                                                    "",
                                                textColor: whiteColor,
                                                fontWeight: FontWeight.w300,
                                                textSize: 10,
                                                maxlines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            )
                                          ],
                                        )),
                                    PopupMenuItem(
                                        height: 0,
                                        child: Row(
                                          children: [
                                            const CustomText(
                                              text: "Mobile: ",
                                              textColor: pinkColor,
                                              textSize: 10,
                                            ),
                                            CustomText(
                                              text: widget
                                                      .event?.client?.mobile ??
                                                  "",
                                              textColor: whiteColor,
                                              fontWeight: FontWeight.w300,
                                              textSize: 10,
                                            )
                                          ],
                                        )),
                                    if (widget.event?.client?.companyName !=
                                            null &&
                                        widget.event!.client!.companyName!
                                            .trim()
                                            .isNotEmpty)
                                      PopupMenuItem(
                                          height: 0,
                                          child: Row(
                                            children: [
                                              const CustomText(
                                                text: "Company: ",
                                                textColor: pinkColor,
                                                textSize: 10,
                                              ),
                                              CustomText(
                                                text: widget.event?.client
                                                        ?.companyName ??
                                                    "",
                                                textColor: whiteColor,
                                                fontWeight: FontWeight.w300,
                                                textSize: 10,
                                              )
                                            ],
                                          )),
                                  ]);
                            },
                            child: CustomText(
                              text:
                                  "${widget.event?.client?.companyName != null && widget.event!.client!.companyName.toString().trim().isNotEmpty ? widget.event?.client?.companyName : "${widget.event?.client?.firstName ?? ""} ${widget.event?.client?.lastName ?? ""}"}",
                              // textAlign: TextAlign.end,
                              maxlines: 1,
                              textColor: whiteColor,
                              underline: true,
                              // fontWeight: FontWeight.w300,
                              textSize: isTab() ? 4.sp : 8.sp,
                            ),
                          ),
                          // child: CustomText(
                          //   text:
                          //       "${widget.event?.client?.firstName} ${widget.event?.client?.lastName}",
                          //   textColor: whiteColor,
                          //   textSize: isTab() ? 4.sp : 8.sp,
                          // ),
                        )
                      : InkWell(
                          onTap: () {
                            _showDialogAssignClient(widget.eventData!.sId!);
                          },
                          child: CustomText(
                            text: "Assign Client",
                            underline: true,
                            textColor: greenColor,
                            textSize: isTab() ? 4.sp : 8.sp,
                          ),
                        ),
                // const Spacer(),
                if (userModel.userRole != "coordinator")
                  SizedBox(
                    width: 2.w,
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
                          String roomId = widget.notesController?.notesList
                                  .where((note) =>
                                      note.eventId == widget.eventData?.sId)
                                  .firstOrNull
                                  ?.chatId ??
                              "";
                          Get.toNamed(Routes.notesOneToOneScreen, arguments: {
                            "eventId": widget.eventData?.sId,
                            "roomId": roomId,
                            "timeZone": widget.eventData?.eventTimeZone,
                            "controller": widget.notesController,
                            "notesMessageController":
                                widget.notesMessageController,
                          });
                        },
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Image(
                                image: const AssetImage(
                                    "assets/images/ic_notes.png"),
                                height: isTab() ? 4.5.h : 3.5.h),
                            // @ sign at top for assigned events
                            Obx(
                              () => (widget.notesController
                                              ?.getAssigneeNotesCountByEventId(
                                                  widget.eventData?.sId ?? "")
                                              .value ??
                                          0) >
                                      0
                                  ? const NotesMentionWidget()
                                  : const SizedBox.shrink(),
                            ),
                            // Unread count at bottom
                            Obx(
                              () => (widget.notesController
                                              ?.getUnreadNotesCountByEventId(
                                                  widget.eventData?.sId ?? "")
                                              .value ??
                                          0) >
                                      0
                                  ? NotesUnreadCount(
                                      unreadCount: (widget.notesController
                                              ?.getUnreadNotesCountByEventId(
                                                  widget.eventData?.sId ?? "")
                                              .value ??
                                          0),
                                    )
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
            if (userModel.userRole != "coordinator")
              SizedBox(
                height: 1.h,
              ),
            if (userModel.userRole != "coordinator")
              CustomSearchDropdown(
                heading: "Assign Coordinator",
                items: widget.getAllActiveCoordinatorsList ?? [],
                displayText: (e) => e.fullName ?? "",
                badgeBuilder: (e) => e.userRole == "FreelanceEC"
                    ? FreelanceBadge().freelanceBadge(e)
                    : const SizedBox(),
                selectedText: (e) => e.fullName ?? "",
                selectedValue: "",
                selectedItems: widget.event?.coordinatorData ?? [],
                onDeleted: (value) {
                  setState(() {});
                  WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                    CustomWidgets.showLoader();
                  });
                  DioClient().patch(
                      "${ApiUrls.removeCoordinator}/${widget.eventData?.sId}", {
                    "coordinatorId": value.sId, // value is UserData object
                  }).then((value) {
                    Get.back();
                    if (value != null) {
                      var response =
                          SingleResponse<NewRequestDetailModel>.fromJson(
                        value.data,
                        (json) => NewRequestDetailModel.fromJson(json),
                      );
                      if (response.success ?? false) {
                        widget.newRequestController
                            ?.hitGetActionRequiredDetailApi(
                                widget.eventData?.sId ?? "");
                      } else {
                        CustomWidgets.errorSnackBar(
                            content: response.message.toString());
                      }
                    }
                  });
                },
                onChanged: (value) {
                  try {
                    widget.selectedCoordinator =
                        widget.getAllActiveCoordinatorsList?.firstWhere(
                      (element) => element.sId == value,
                      orElse: () => UserData(),
                    );

                    // Check if a valid coordinator was found
                    if (widget.selectedCoordinator?.sId == null ||
                        widget.selectedCoordinator!.sId!.isEmpty) {
                      CustomWidgets.errorSnackBar(
                          content: "Coordinator not found");
                      return;
                    }

                    log("Selected Coordinator: ${widget.selectedCoordinator?.fullName}");
                    setState(() {});
                    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                      CustomWidgets.showLoader();
                    });
                    DioClient().patch(
                        "${ApiUrls.assignCoordinator}/${widget.eventData?.sId}",
                        {
                          "assignCoordinatorId":
                              widget.selectedCoordinator?.sId,
                        }).then((value) {
                      CustomWidgets.hideLoader();

                      if (value != null) {
                        var response =
                            SingleResponse<NewRequestDetailModel>.fromJson(
                          value.data,
                          (json) => NewRequestDetailModel.fromJson(json),
                        );
                        if (response.success ?? false) {
                          widget.newRequestController
                              ?.hitGetActionRequiredDetailApi(
                                  widget.eventData?.sId ?? "");
                        } else {
                          CustomWidgets.errorSnackBar(
                              content: response.message.toString());
                        }
                      }
                    });
                  } catch (e) {
                    log("Error selecting coordinator: $e");
                    CustomWidgets.errorSnackBar(
                        content: "Failed to select coordinator");
                  }
                },
              ),
            // Obx(
            //   () => CoordinatorEstDropdownButton(
            //       selectedItems:
            //           widget.event?.coordinatorData ?? [], // Add this line
            //       heading: "Assign Coordinator",
            //       items: widget.getAllAdminCoordinatorsList!
            //           .map((e) => CoordinatorData(
            //                 fullName: e.fullName,
            //                 sId: e.sId,
            //               ))
            //           .toList(),
            //       onDeleted: (value) {
            //         setState(() {});
            //         WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
            //           CustomWidgets.showLoader();
            //         });
            //         DioClient().patch(
            //             "${ApiUrls.removeCoordinator}/${widget.eventData?.sId}",
            //             {
            //               "coordinatorId": value,
            //             }).then((value) {
            //           Get.back();
            //           if (value != null) {
            //             var response =
            //                 SingleResponse<NewRequestDetailModel>.fromJson(
            //               value.data,
            //               (json) => NewRequestDetailModel.fromJson(json),
            //             );
            //             if (response.success ?? false) {
            //               // CustomWidgets.successSnackBar(
            //               //     content: response.message.toString());
            //               widget.newRequestController
            //                   ?.hitGetActionRequiredDetailApi(
            //                       widget.eventData?.sId ?? 0);
            //             } else {
            //               CustomWidgets.errorSnackBar(
            //                   content: response.message.toString());
            //             }
            //           }
            //         });
            //       },
            //       onChanged: (value) {
            //         widget.selectedCoordinator = widget
            //             .getAllAdminCoordinatorsList
            //             ?.firstWhere((element) => element.sId == value);
            //         log("Selected Coordinator: ${widget.selectedCoordinator?.fullName}");
            //         setState(() {});
            //         WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
            //           CustomWidgets.showLoader();
            //         });
            //         DioClient().patch(
            //             "${ApiUrls.assignCoordinator}/${widget.eventData?.sId}",
            //             {
            //               "assignCoordinatorId":
            //                   widget.selectedCoordinator?.sId,
            //             }).then((value) {
            //           Get.back();
            //           if (value != null) {
            //             var response =
            //                 SingleResponse<NewRequestDetailModel>.fromJson(
            //               value.data,
            //               (json) => NewRequestDetailModel.fromJson(json),
            //             );
            //             if (response.success ?? false) {
            //               // CustomWidgets.successSnackBar(
            //               //     content: response.message.toString());
            //               widget.newRequestController
            //                   ?.hitGetActionRequiredDetailApi(
            //                       widget.eventData?.sId ?? 0);
            //             } else {
            //               CustomWidgets.errorSnackBar(
            //                   content: response.message.toString());
            //             }
            //           }
            //         });
            //       }),
            // ),
            if (userModel.userRole != "coordinator")
              SizedBox(
                height: 1.h,
              ),
            CustomText(
              text: "Event Information",
              textColor: whiteColor,
              textSize: isTab() ? 4.sp : 8.sp,
            ),
            SizedBox(
              height: 0.5.h,
            ),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                  border: Border.all(color: pinkColor),
                  borderRadius: BorderRadius.circular(5)),
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonEventNameVenueWidget(
                    eventName: widget.eventData?.eventName ?? "",
                    eventVenue: widget.eventData?.eventVenue ?? "",
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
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
                                  widget.eventData?.eventStart ?? ""),
                              textColor: whiteColor,
                              textSize: isTab() ? 3.8.sp : 10,
                            ),
                          ),
                        ],
                      )),
                      Expanded(
                          child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          CustomText(
                            text: "Date Ends: ",
                            textColor: pinkColor,
                            textSize: isTab() ? 3.8.sp : 10,
                          ),
                          Expanded(
                            child: CustomText(
                              text: CustomWidgets.formattedStringDates(
                                  widget.eventData?.eventEnd ?? ""),
                              textColor: whiteColor,
                              textSize: isTab() ? 3.8.sp : 10,
                            ),
                          ),
                        ],
                      ))
                    ],
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  const CustomText(
                    text: "Venue Address: ",
                    textColor: pinkColor,
                    textSize: 11,
                  ),
                  CustomText(
                    text: [
                      widget.eventData?.eventVenue,
                      widget.eventData?.venueAddressLine1,
                      widget.eventData?.venueAddressLine2,
                      widget.eventData?.venueCity,
                      widget.eventData?.venueState,
                      widget.eventData?.venueZipCode
                    ]
                        .where((part) =>
                            part != null &&
                            part.trim().isNotEmpty &&
                            !part.endsWith(", "))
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
                  //     Row(
                  //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //       children: [
                  //         const CustomText(
                  //             text: "Client Details",
                  //             textColor: whiteColor,
                  //             textSize: 12),
                  //         SizedBox(width: 1.w),
                  //         InkWell(
                  //           onTap: () {
                  //             setState(() {
                  //               isClientDetailsExpanded =
                  //                   !isClientDetailsExpanded;
                  //             });
                  //           },
                  //           child: Icon(
                  //             isClientDetailsExpanded
                  //                 ? Icons.keyboard_arrow_up
                  //                 : Icons.keyboard_arrow_down,
                  //             color: whiteColor,
                  //             size: 20,
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //     if (isClientDetailsExpanded) ...[
                  //       SizedBox(height: 0.5.h),
                  //       Wrap(
                  //         children: [
                  //           ...() {
                  //             // Remove duplicates based on client ID
                  //             final seenIds = <String>{};
                  //             final uniqueClients = clients
                  //                 .where((client) =>
                  //                     client != null && client.id != null)
                  //                 .where((client) {
                  //               if (seenIds.contains(client?.id)) {
                  //                 return false;
                  //               }
                  //               seenIds.add(client?.id ?? "");
                  //               return true;
                  //             }).toList();

                  //             return uniqueClients.asMap().entries.map((entry) {
                  //               final index = entry.key;
                  //               final client = entry.value;
                  //               String displayName;
                  //               if ((client?.companyName?.isNotEmpty ??
                  //                   false)) {
                  //                 displayName = client!.companyName!;
                  //               } else {
                  //                 displayName =
                  //                     "${client?.firstName ?? ""} ${client?.lastName ?? ""}"
                  //                         .trim();
                  //               }

                  //               bool isLast =
                  //                   index == (uniqueClients.length - 1);

                  //               return Row(
                  //                 mainAxisSize: MainAxisSize.min,
                  //                 children: [
                  //                   InkWell(
                  //                     onTapDown: (TapDownDetails details) {
                  //                       final RenderBox overlay =
                  //                           Overlay.of(context)
                  //                                   .context
                  //                                   .findRenderObject()
                  //                               as RenderBox;

                  //                       showMenu(
                  //                         color: blackColor,
                  //                         position: RelativeRect.fromRect(
                  //                           details.globalPosition &
                  //                               const Size(40, 40),
                  //                           Offset.zero & overlay.size,
                  //                         ),
                  //                         context: context,
                  //                         items: [
                  //                           PopupMenuItem(
                  //                               height: 0,
                  //                               child: Row(
                  //                                 children: [
                  //                                   const CustomText(
                  //                                     text: "Name: ",
                  //                                     textColor: pinkColor,
                  //                                     textSize: 10,
                  //                                   ),
                  //                                   CustomText(
                  //                                     text:
                  //                                         "${client?.firstName ?? ""} ${client?.lastName ?? ""}",
                  //                                     textColor: whiteColor,
                  //                                     fontWeight:
                  //                                         FontWeight.w300,
                  //                                     textSize: 10,
                  //                                   )
                  //                                 ],
                  //                               )),
                  //                           PopupMenuItem(
                  //                               height: 0,
                  //                               child: Row(
                  //                                 children: [
                  //                                   const CustomText(
                  //                                     text: "Email: ",
                  //                                     textColor: pinkColor,
                  //                                     textSize: 10,
                  //                                   ),
                  //                                   CustomText(
                  //                                     text: client?.email ?? "",
                  //                                     textColor: whiteColor,
                  //                                     fontWeight:
                  //                                         FontWeight.w300,
                  //                                     textSize: 10,
                  //                                   )
                  //                                 ],
                  //                               )),
                  //                           PopupMenuItem(
                  //                               height: 0,
                  //                               child: Row(
                  //                                 children: [
                  //                                   const CustomText(
                  //                                     text: "Mobile: ",
                  //                                     textColor: pinkColor,
                  //                                     textSize: 10,
                  //                                   ),
                  //                                   CustomText(
                  //                                     text: CustomWidgets
                  //                                         .formatMobileNumber(
                  //                                             client?.mobile ??
                  //                                                 ""),
                  //                                     textColor: whiteColor,
                  //                                     fontWeight:
                  //                                         FontWeight.w300,
                  //                                     textSize: 10,
                  //                                   )
                  //                                 ],
                  //                               )),
                  //                           if ((client?.companyName?.trim() ??
                  //                                   "")
                  //                               .isNotEmpty)
                  //                             PopupMenuItem(
                  //                                 height: 0,
                  //                                 child: Row(
                  //                                   children: [
                  //                                     const CustomText(
                  //                                       text: "Company: ",
                  //                                       textColor: pinkColor,
                  //                                       textSize: 10,
                  //                                     ),
                  //                                     CustomText(
                  //                                       text: client
                  //                                               ?.companyName ??
                  //                                           "",
                  //                                       textColor: whiteColor,
                  //                                       fontWeight:
                  //                                           FontWeight.w300,
                  //                                       textSize: 10,
                  //                                     )
                  //                                   ],
                  //                                 )),
                  //                         ],
                  //                       );
                  //                     },
                  //                     child: CustomText(
                  //                       underline: true,
                  //                       text: displayName,
                  //                       textColor: whiteColor,
                  //                       textSize: 12,
                  //                     ),
                  //                   ),
                  //                   if (!isLast)
                  //                     const Text(
                  //                       ', ',
                  //                       style: TextStyle(
                  //                           color: Colors.white, fontSize: 12),
                  //                     ),
                  //                 ],
                  //               );
                  //             }).toList();
                  //           }(),
                  //         ],
                  //       ),
                  //       SizedBox(height: 1.h),
                  //       EventBillingDetails(
                  //           clientDetails: widget.event?.client
                  //                   ?.businessProfileId?.clientDetails ??
                  //               ClientDetails())
                  //     ],
                  //   ],
                  // )
                  AdminClientDetailWidget(
                    clientDetails: widget
                            .event?.client?.businessProfileId?.clientDetails ??
                        ClientDetails(),
                    clients: clients,
                  )
                ],
              ),
            ),
            SizedBox(
              height: 1.h,
            ),
            const CustomText(
              text: "Contact Information",
              textColor: whiteColor,
              textSize: 15,
            ),
            SizedBox(
              height: 0.5.h,
            ),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                  border: Border.all(color: pinkColor),
                  borderRadius: BorderRadius.circular(5)),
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
                              "${widget.contactInformationData?.firstName ?? ""} ${widget.contactInformationData?.lastName ?? ""}",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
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
                              widget.contactInformationData?.mobile ?? ""),
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Row(
                    children: [
                      const CustomText(
                        text: "Email: ",
                        textColor: pinkColor,
                        textSize: 11,
                      ),
                      Expanded(
                        child: CustomText(
                          text: widget.contactInformationData?.email ?? "",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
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
                          text: widget.contactInformationData?.company ?? "",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 1.h,
            ),
            Row(
              children: [
                const CustomText(
                  text: "Sessions",
                  textColor: whiteColor,
                  textSize: 15,
                ),
                const Spacer(),
                InkWell(
                  onTap: () {
                    NewRequestDetailModel? model = widget
                        .newRequestController?.newRequestDetailModel.value;
                    if (widget
                        .newRequestController!.isSameAddressAsEvent.value) {
                      sessionCheckInLocation.text =
                          model?.eventData?.eventVenue ?? "";
                    } else {
                      sessionCheckInLocation.text = "";
                    }
                    _showAddSessionDialog(widget.eventData?.eventStart,
                        widget.eventData?.eventEnd);
                  },
                  child: Container(
                    height: 4.25.h,
                    width: 4.25.h,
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
                          tileMode: TileMode.clamp),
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
                )
              ],
            ),
            SizedBox(
              height: 0.5.h,
            ),
            ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.sessionData?.length,
                itemBuilder: (context, index) {
                  SessionData? session = widget.sessionData?[index];
                  return InkWell(
                    onTap: () {
                      Get.toNamed(
                        Routes.adminPositionScreen,
                        arguments: {
                          'startDate': session?.sessionStart,
                          'endDate': session?.sessionEnd,
                          "id": session?.sId,
                          "eventId": widget.eventData?.sId
                        },
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      margin: const EdgeInsets.only(bottom: 15),
                      decoration: BoxDecoration(
                          border: Border.all(color: pinkColor),
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: CustomText(
                                  maxlines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  text: session?.sessionName ?? "",
                                  textColor: whiteColor,
                                  textSize: 13,
                                ),
                              ),
                              SizedBox(
                                width: 2.w,
                              ),
                              Image(
                                image: const AssetImage(
                                    "assets/images/ic_star.png"),
                                height: 2.h,
                              ),
                              SizedBox(
                                width: 2.w,
                              ),
                              CustomText(
                                text:
                                    "${session?.positionsCount ?? "0"} Positions - ${session?.shiftCount ?? "0"} Shifts", //widget.newRequestController?.sessionPositions[session?.sId]?.length
                                textColor: pinkColor,
                                fontWeight: FontWeight.w300,
                                textSize: 12,
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 1.h,
                          ),
                          CustomText(
                            text:
                                "Start from ${CustomWidgets.formattedStringDateYy(session?.sessionStart ?? '')} - Ends at ${CustomWidgets.formattedStringDateYy(session?.sessionEnd ?? '')}",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 10,
                          ),
                          // if (userModel.userRole != "coordinator")
                          SizedBox(
                            height: 1.5.h,
                          ),
                          // if (userModel.userRole != "coordinator")
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      _showEditDialog(
                                          session!,
                                          session.sessionStart,
                                          session.sessionEnd);
                                    },
                                    child: Image(
                                      image: const AssetImage(
                                          "assets/images/ic_edit_admin.png"),
                                      height: 4.25.h,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 4.w,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      _showDialog(session, index);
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
                                text:
                                    "View Details", //estimateController.totalEstimate.toStringAsFixed(2)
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
                }),
            if (userModel.userRole != "coordinator")
              CustomButton(
                onTap: () async {
                  if (widget.event?.client == null ||
                      widget.event?.client?.firstName == null) {
                    showDialog(
                      context: Get.context!,
                      builder: (_) => AlertDialog(
                        contentPadding: EdgeInsets.zero,
                        insetPadding: EdgeInsets.zero,
                        backgroundColor: Colors.black,
                        content: Container(
                          width: double.infinity,
                          // height: 20.h,
                          margin: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                              color: blackColor,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: pinkColor, width: 1)),
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CustomText(
                                text: "Assign a client",
                                textColor: whiteColor,
                              ),
                              SizedBox(
                                height: 2.h,
                              ),
                              const CustomText(
                                text: "Please assign a client first",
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
                                    child: CustomStrokeBtn(
                                      onTap: () {
                                        Get.back();
                                      },
                                      title: "Cancel",
                                    ),
                                  ),
                                  SizedBox(
                                    width: 4.w,
                                  ),
                                  Expanded(
                                    child: CustomButton(
                                      onTap: () {
                                        _showDialogAssignClient(
                                            widget.eventData!.sId!);
                                      },
                                      color: pinkColor,
                                      title: "Assign",
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                    return;
                  } else {
                    // Check if configurations already exist
                    final hasExistingConfigs = widget
                            .newRequestController!
                            .submittedConfiguredEstimateModel
                            .value
                            .configurations
                            ?.isNotEmpty ??
                        false;
                    if (widget.event?.client?.isApproved == false) {
                      CustomAlertDialog.showAlertDialog(
                          onTap: () {
                            Get.back();

                            hitApproveMultiClient([
                              {"id": widget.event?.client?.id ?? ""}
                            ]).then((value) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                widget.newRequestController
                                    ?.hitGetActionRequiredDetailApi(
                                        widget.eventData?.sId ?? "0");
                                Get.back();
                              });
                            });
                          },
                          title: "Alert!",
                          btnText: "Verify Profile",
                          subTitle:
                              "The profile assigned to this event is not yet verified. Please review the details below and verify them before generating the estimate.",
                          additionalWidgets: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  height: 1.h,
                                ),
                                const Center(
                                  child: CustomText(
                                    text: "Client Details:",
                                    textSize: 12,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    border:
                                        Border.all(color: pinkColor, width: 1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      if (widget.event?.client?.companyName !=
                                              null &&
                                          widget.event!.client!.companyName!
                                              .isNotEmpty)
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const CustomText(
                                              text: "Company: ",
                                              textSize: 10,
                                              textColor: pinkColor,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            Expanded(
                                              child: CustomText(
                                                text: widget.event?.client
                                                        ?.companyName ??
                                                    "",
                                                textSize: 10,
                                                textColor: whiteColor,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const CustomText(
                                            text: "Name: ",
                                            textSize: 10,
                                            textColor: pinkColor,
                                          ),
                                          Expanded(
                                            child: CustomText(
                                              text:
                                                  "${(widget.event?.client?.firstName ?? "")} ${(widget.event?.client?.lastName) ?? ""}",
                                              textSize: 10,
                                              textColor: whiteColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const CustomText(
                                            text: "Email: ",
                                            textSize: 10,
                                            textColor: pinkColor,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          Expanded(
                                            child: CustomText(
                                              text: (widget
                                                      .event?.client?.email ??
                                                  ""),
                                              textSize: 10,
                                              textColor: whiteColor,
                                            ),
                                          ),
                                        ],
                                      ),

                                      // Padding(
                                      //   padding: const EdgeInsets.symmetric(
                                      //       horizontal: 4.0),
                                      //   child: Image.asset(
                                      //     'assets/images/ic_star.png',
                                      //     width: 12,
                                      //   ),
                                      // ),

                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const CustomText(
                                            text: "Phone: ",
                                            textSize: 10,
                                            textColor: pinkColor,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          Expanded(
                                            child: CustomText(
                                              text: PhoneNumberFormatter
                                                  .formattedPhoneNumber(widget
                                                          .event
                                                          ?.client
                                                          ?.mobile ??
                                                      ""),
                                              textSize: 10,
                                              textColor: whiteColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                      // const SizedBox(
                                      //     height: 10,
                                      //     child: VerticalDivider()),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          ]);

                      return;
                    }

                    if (hasExistingConfigs) {
                      // Navigate directly if configurations exist
                      Get.toNamed(
                        Routes.estimateDetailScreen,
                        arguments: {
                          "isFromGenEvent": true,
                          "data": widget.eventData,
                          'index': 1,
                          "configurations": widget.newRequestController!
                              .submittedConfiguredEstimateModel,
                        },
                      );
                      return;
                    }

                    // Get all sessions with their PO numbers
                    final sessions = widget.sessionData;
                    final poGroups = <String, List<String>>{};
                    final allSessionIds = <String>[];

                    // Group sessions by PO number and collect all session IDs
                    for (final session in sessions ?? []) {
                      final poNumber = session.poNumber;
                      final sessionId = session.sId;
                      if (sessionId == null) continue;

                      allSessionIds.add(sessionId);

                      if (poNumber != null && poNumber.isNotEmpty) {
                        poGroups.putIfAbsent(poNumber, () => []).add(sessionId);
                      }
                    }
                    // Find the most common PO Number for autofill
                    String? autoFillPONumber;
                    final poCount = <String, int>{};
                    for (final session in sessions ?? []) {
                      final poNumber = session.poNumber;
                      if (poNumber != null && poNumber.isNotEmpty) {
                        poCount[poNumber] = (poCount[poNumber] ?? 0) + 1;
                      }
                    }
                    if (poCount.isNotEmpty) {
                      autoFillPONumber = poCount.entries
                          .reduce((a, b) => a.value >= b.value ? a : b)
                          .key;
                    }

                    try {
                      // Create master estimate first
                      await widget.newRequestController?.createEstimate(
                        eventId: widget.eventData!.sId!,
                        estimateName: "Event Estimate",
                        sessionIds: allSessionIds,
                        isMasterConfig:
                            true, // Indicate this is a master config
                        poNumber: autoFillPONumber, // <-- Autofill here
                      );

                      // Create estimates for each PO group
                      for (final entry in poGroups.entries) {
                        await widget.newRequestController?.createEstimate(
                          eventId: widget.eventData!.sId!,
                          estimateName: entry.key, // PO number as estimate name
                          sessionIds: entry.value,
                          isMasterConfig:
                              false, // Indicate this is not a master config
                          poNumber: entry.key, // <-- Autofill here as well
                        );
                      }

                      // Refresh estimates list
                      await widget.newRequestController
                          ?.hitGetSubmittedConfiguredEstimateApi(
                              widget.eventData!.sId!);

                      // Navigate to estimate detail
                      Get.toNamed(
                        Routes.estimateDetailScreen,
                        arguments: {
                          "isFromGenEvent": true,
                          "data": widget.eventData,
                          'index': 1,
                          "configurations": widget.newRequestController!
                              .submittedConfiguredEstimateModel,
                        },
                      );
                    } catch (e) {
                      CustomWidgets.errorSnackBar(
                          content:
                              "Failed to create estimates: ${e.toString()}");
                    }
                  }
                },
                color: pinkColor,
                title: "Generate Estimate",
              ),
            const SizedBox(
              height: 12,
            )
          ],
        ),
      ),
    );
  }

  TextEditingController sessionNameEditController = TextEditingController();
  TextEditingController sessionStartDateEditController =
      TextEditingController();
  TextEditingController sessionEndDateEditController = TextEditingController();
  TextEditingController sessionPointOfContactEditController =
      TextEditingController();
  TextEditingController sessionContactPhoneEditController =
      TextEditingController();
  TextEditingController sessionCheckInLocationEditController =
      TextEditingController();
  final address1EditController = TextEditingController();
  final address2EditController = TextEditingController();
  final cityEditController = TextEditingController();
  final stateEditController = TextEditingController();
  final zipCodeEditController = TextEditingController();

  void _showEditDialog(SessionData model, startDate, endDates) {
    sessionNameEditController.text = model.sessionName ?? "";
    sessionStartDateEditController.text =
        CustomWidgets.formattedStringDateYy(model.sessionStart ?? "");
    sessionEndDateEditController.text =
        CustomWidgets.formattedStringDateYy(model.sessionEnd ?? "");
    sessionPointOfContactEditController.text = model.sessionContactPoint ?? "";

    sessionContactPhoneEditController.text = model.mobile ?? "";
    sessionCheckInLocationEditController.text = model.meetingLocation ?? "";
    address1EditController.text = model.venueAddressLine1 ?? "";
    address2EditController.text = model.venueAddressLine2 ?? "";
    cityEditController.text = model.venueCity ?? "";
    stateEditController.text = model.venueState ?? "";
    zipCodeEditController.text = model.venueZipCode ?? "";
    poNumberController.text = model.poNumber ?? "";
    widget.newRequestController?.isSameAddressAsEvent.value =
        model.sameLocAsEvent ?? false;
    showDialog(
      context: Get.context!,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        void focusListener() {
          if (context.mounted) {
            setState(() {});
          }
        }

        sessionNameFocusNode.addListener(focusListener);

        return Dialog(
          // contentPadding: EdgeInsets.zero,
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          child: Container(
            width: double.infinity,
            // height: 66.h,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                color: blackColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor, width: 1)),
            padding: const EdgeInsets.all(15),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: CustomText(
                      text: "Edit Session",
                      textColor: whiteColor,
                      textSize: 15,
                    ),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: sessionNameEditController,
                    hintText: "Type here",
                    heading: "Session name",
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: InkWell(
                        onTap: () {
                          _selectDateEditSession(
                              context, true, startDate, endDates);
                        },
                        child: CustomTextField(
                            enabled: false,
                            controller: sessionStartDateEditController,
                            heading: "Session Start",
                            hintText: "Select Date",
                            suffixIcon: "assets/images/ic_calender.png"),
                      )),
                      SizedBox(
                        width: 3.w,
                      ),
                      Expanded(
                          child: InkWell(
                        onTap: () {
                          _selectDateEditSession(
                              context, false, startDate, endDates);
                        },
                        child: CustomTextField(
                            enabled: false,
                            controller: sessionEndDateEditController,
                            heading: "Session End",
                            hintText: "Select Date",
                            suffixIcon: "assets/images/ic_calender.png"),
                      )),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    controller: poNumberController,
                    heading: "PO Number",
                    hintText: "Type here...",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    maxLength: 10,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    focusNode: sessionNameFocusNode,
                    controller: sessionPointOfContactEditController,
                    heading: "Session Point Of Contact",
                    hintText: "Type here",
                    textInputAction: TextInputAction.next,
                  ),
                  if (sessionNameFocusNode.hasFocus)
                    Container(
                      // height: 20.h,
                      decoration: BoxDecoration(
                        color: blackColor,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: pinkColor),
                      ),
                      child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: buildYourEventController
                              .sessionPointOfContactList.length,
                          itemBuilder: (context, index) {
                            final name = buildYourEventController
                                .sessionPointOfContactList[index]['name'];
                            return GestureDetector(
                              onTap: () {
                                sessionPointOfContactEditController.text = name;
                                sessionContactPhoneEditController.text =
                                    buildYourEventController
                                            .sessionPointOfContactList[index]
                                        ['phone'];
                                sessionNameFocusNode.unfocus();
                              },
                              child: ListTile(
                                title: CustomText(
                                  text: name,
                                  textSize: 11,
                                  textColor: whiteColor,
                                ),
                              ),
                            );
                          }),
                    ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    controller: sessionContactPhoneEditController,
                    heading: "Contact Phone",
                    hintText: "Type here",
                    textInputAction: TextInputAction.next,
                    maxLength: 12,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      PhoneNumberFormatter(),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    controller: sessionCheckInLocationEditController,
                    heading: "Meeting Location",
                    hintText: "Type here",
                    textInputAction: TextInputAction.next,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Obx(
                    () => (!widget
                            .newRequestController!.isSameAddressAsEvent.value)
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Address Line 1",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w300,
                                  fontSize: 12.sp,
                                ),
                              ),
                              SizedBox(height: .5.h),
                              GooglePlaceAutoCompleteTextField(
                                boxDecoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: whiteColor),
                                ),
                                isCrossBtnShown: false,
                                textEditingController: address1EditController,
                                googleAPIKey: ApiUrls.googleBaseUrl,
                                inputDecoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "Type here...",
                                  hintStyle: TextStyle(
                                    color: Colors.grey,
                                    fontSize: isTab() ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                containerHorizontalPadding: 15,
                                textStyle: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTab() ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                ),

                                debounceTime: 800,
                                // default 600 ms,
                                isLatLngRequired: true,
                                getPlaceDetailWithLatLng:
                                    (Prediction prediction) async {
                                  log("placeDetails$prediction");
                                  widget.newRequestController?.lat.value =
                                      prediction.lat ?? "";
                                  widget.newRequestController?.long.value =
                                      prediction.lng ?? "";
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(widget
                                              .newRequestController!.lat.value),
                                          double.parse(widget
                                              .newRequestController!
                                              .long
                                              .value));

                                  if (p.isNotEmpty) {
                                    Placemark place = p[0];
                                    cityEditController.text = place.locality ??
                                        place.administrativeArea ??
                                        "";
                                    if (place.country == 'Saudi Arabia') {
                                      cityEditController.text = 'Riyadh';
                                    }
                                    // stateEditController.text =
                                    //     place.administrativeArea ?? "";
                                    String? shortState =
                                        await getStateShortName(
                                            prediction.placeId!);

                                    stateEditController.text = shortState ??
                                        place.administrativeArea ??
                                        "";
                                    zipCodeEditController.text =
                                        place.postalCode ?? "";
                                  }
                                },
                                // itemClick: (Prediction prediction) async {
                                //   address1EditController.text =
                                //       prediction.description ?? "";
                                //   address1EditController.selection =
                                //       TextSelection.fromPosition(TextPosition(
                                //           offset: (prediction.description ?? "")
                                //               .length));
                                // },
                                itemClick: (Prediction prediction) async {
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(widget
                                              .newRequestController!.lat.value),
                                          double.parse(widget
                                              .newRequestController!
                                              .long
                                              .value));
                                  Placemark place = p[0];
                                  final fullAddress =
                                      prediction.description ?? "";
                                  final parts = fullAddress.split(',');

                                  // Set Address Line 1 to the first part of the address.
                                  address1EditController.text =
                                      parts.isNotEmpty ? parts[0].trim() : "";

                                  // If there are additional parts, combine them for Address Line 2.
                                  if (parts.length > 1) {
                                    List<String> addressParts = parts
                                        .sublist(1)
                                        .map((p) => p.trim())
                                        .toList();

                                    List<String> excludeKeywords = [
                                      "County",
                                      "City",
                                      "State",
                                      "Province",
                                      "${place.country}"
                                    ];

                                    addressParts.removeWhere((part) =>
                                        excludeKeywords.any((keyword) =>
                                            part.contains(keyword)));

                                    address2EditController.text =
                                        addressParts.join(', ').trim();
                                  } else {
                                    address2EditController.text = "";
                                  }

                                  // Optionally, update the selection of the text in Address Line 1.
                                  address1EditController.selection =
                                      TextSelection.fromPosition(
                                    TextPosition(
                                        offset:
                                            address1EditController.text.length),
                                  );
                                },
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller: address2EditController,
                                heading: "Address Line 2",
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller: cityEditController,
                                heading: "City",
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                heading: "State ",
                                controller: stateEditController,
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                width: 1.5.h,
                              ),
                              CustomTextField(
                                heading: "Zip Code",
                                controller: zipCodeEditController,
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.done,
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                  SizedBox(
                    width: 1.5.h,
                  ),
                  Row(
                    children: [
                      Obx(
                        () => Checkbox(
                          visualDensity: VisualDensity.compact,
                          semanticLabel: "Same as event address",
                          checkColor: blackColor,
                          side: const BorderSide(color: whiteColor),
                          value: widget
                              .newRequestController?.isSameAddressAsEvent.value,
                          onChanged: (value) {
                            setState(() {
                              widget.newRequestController?.isSameAddressAsEvent
                                  .value = value ?? true;
                            });
                          },
                          activeColor: whiteColor,
                        ),
                      ),
                      SizedBox(
                        width: 0.01.w,
                      ),
                      const Expanded(
                        child: CustomText(
                          text: "Use same address as added in event details",
                          textColor: whiteColor,
                          textSize: 11,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  SizedBox(
                    height: 5.h,
                    child: Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            onTap: () {
                              hitUpdateSessionApi(model);
                            },
                            color: pinkColor,
                            title: 'Edit',
                          ),
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        Expanded(
                            child: CustomStrokeBtn(
                          onTap: () {
                            Get.back();
                          },
                          title: 'Cancel',
                        ))
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  hitUpdateSessionApi(dynamic model) async {
    if (sessionNameEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter session name");
      return;
    }
    if (sessionStartDateEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (sessionEndDateEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select end date");
      return;
    }
    if (sessionPointOfContactEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session point of contact");
      return;
    }
    if (sessionContactPhoneEditController.text.trim().isNotEmpty) {
      if (sessionContactPhoneEditController.text
              .replaceAll("-", "")
              .trim()
              .length <
          10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid contact phone");
        return false;
      }
    }
    if (sessionCheckInLocationEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter meeting location");
      return;
    }
    if (widget.newRequestController?.isSameAddressAsEvent.value == false) {
      if (address1EditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue address 1");
        return;
      }
      if (cityEditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue city");
        return;
      }
      if (stateEditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue state");
        return;
      }
      if (zipCodeEditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue zip code");
        return;
      }
    }

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy')
            .parse(sessionStartDateEditController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
        .parse(sessionEndDateEditController.text.trim()));

    var modeldata =
        widget.newRequestController?.newRequestDetailModel.value.eventData;

    var map = {
      "sessionName": sessionNameEditController.text.trim(),
      "sessionStart": startDate.replaceAll("/", "-"),
      "sessionEnd": endDate.replaceAll("/", "-"),
      "sameLocAsEvent": widget.newRequestController?.isSameAddressAsEvent.value,
      "sessionContactPoint": sessionPointOfContactEditController.text.trim(),
      "mobile":
          sessionContactPhoneEditController.text.trim().replaceAll("-", ""),
      "meetingLocation": sessionCheckInLocationEditController.text.trim(),
      "venue": widget.newRequestController?.newRequestDetailModel.value
              .eventData?.eventVenue ??
          "",
      "venueAddressLine1":
          widget.newRequestController!.isSameAddressAsEvent.value
              ? modeldata?.venueAddressLine1
              : address1EditController.text.trim(),
      "venueAddressLine2":
          widget.newRequestController!.isSameAddressAsEvent.value
              ? modeldata?.venueAddressLine2
              : address2EditController.text.trim(),
      "venueCity": widget.newRequestController!.isSameAddressAsEvent.value
          ? modeldata?.venueCity
          : cityEditController.text.trim(),
      "venueState": widget.newRequestController!.isSameAddressAsEvent.value
          ? modeldata?.venueState
          : stateEditController.text.trim(),
      "venueZipCode": widget.newRequestController!.isSameAddressAsEvent.value
          ? modeldata?.venueZipCode
          : zipCodeEditController.text.trim(),
    };
    if (poNumberController.text.trim().isNotEmpty) {
      map["poNumber"] = poNumberController.text.trim();
    }

    CustomWidgets.showLoader();
    await DioClient()
        .put("${ApiUrls.updateSessionData}/${model.sId ?? ""}", map)
        .then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          Map previousValues = {};
          Map updatedValues = {};
          if (model.sessionName != sessionNameEditController.text.trim()) {
            previousValues["sessionName"] = model.sessionName;
            updatedValues["sessionName"] =
                sessionNameEditController.text.trim();
          }
          if (model.sessionStart != startDate) {
            previousValues["sessionStart"] = model.sessionStart;
            updatedValues["sessionStart"] = startDate;
          }
          if (model.sessionEnd != endDate) {
            previousValues["sessionEnd"] = model.sessionEnd;
            updatedValues["sessionEnd"] = endDate;
          }
          if (model.sessionContactPoint !=
              sessionPointOfContactEditController.text.trim()) {
            previousValues["sessionContactPoint"] = model.sessionContactPoint;
            updatedValues["sessionContactPoint"] =
                sessionPointOfContactEditController.text.trim();
          }
          if (model.mobile != sessionContactPhoneEditController.text.trim()) {
            previousValues["mobile"] = model.mobile;
            updatedValues["mobile"] =
                sessionContactPhoneEditController.text.trim();
          }
          if (model.meetingLocation !=
              sessionCheckInLocationEditController.text.trim()) {
            previousValues["meetingLocation"] = model.meetingLocation;
            updatedValues["meetingLocation"] =
                sessionCheckInLocationEditController.text.trim();
          }
          log("previousValues: $previousValues");
          log("updatedValues: $updatedValues");
          if (previousValues.isNotEmpty && updatedValues.isNotEmpty) {
            await DioClient()
                .put("${ApiUrls.addLog}/${response.data?.eventId ?? ""}", {
              "actionById": userModel.id,
              "description": "${response.data?.sessionName} session is edited",
              "previousValues": previousValues,
              "updatedValues": updatedValues,
            });
          }
          Get.back();
          widget.newRequestController
              ?.hitGetActionRequiredDetailApi(widget.eventData?.sId ?? "0");
          widget.newRequestController?.newRequestDetailModel.refresh();
          // widget.newRequestController.hitGetAdminSessionsApi();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final AdminClientAddController controller =
      Get.put(AdminClientAddController());
  // final companyController = TextEditingController();
  // final companyAddressController = TextEditingController();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  String selectedProfileType = "Representative Profile";
  bool selectExistingCompany = false;
  bool useSameAddressForCOI = true;
  final coiAddressController = TextEditingController();
  final billingFullNameController = TextEditingController();
  final billingEmailController = TextEditingController();
  final billingPhoneController = TextEditingController();
  bool isCOIAddressEnable = true;
  bool isBillingAddressEnable = true;
  List<Map<String, String>> estimateProfiles = [];
  List<Map<String, String>> depositInvoiceProfiles = [];
  List<Map<String, String>> invoiceProfiles = [];
  void _showTextMessagesHistoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return TextMessagesHistoryDialog(
          eventId: widget.eventData?.sId ?? "",
          eventName: widget.eventData?.eventName ?? "",
        );
      },
    );
  }

  void _showDialogAssignClient(String eventId) {
    String? selectedClientId;
    UserData? selectedClient;
    bool? isApproved;
    final newRequestController = Get.put(NewRequestController());
    bool sentEmailToClientOnAssign = false;

    final NewRequestDetailModel event =
        newRequestController.newRequestDetailModel.value;
    firstNameController.text = event.contactInformationData?.firstName ?? "";
    lastNameController.text = event.contactInformationData?.lastName ?? "";
    emailController.text = event.contactInformationData?.email ?? "";
    phoneController.text = CustomWidgets.formatMobileNumber(
        event.contactInformationData?.mobile ?? "");
    controller.companyController.value.text =
        event.contactInformationData?.company ?? "";
    controller.companyAddressController.value.text =
        event.contactInformationData?.clientDetails?.companyAddress ?? "";
    coiAddressController.text =
        event.contactInformationData?.clientDetails?.cOIAddress ?? "";
    controller.newClientEstimateProfiles.value =
        event.contactInformationData?.clientDetails?.emails?.estimateEmails
                ?.map<Map<String, String>>((e) => {
                      "email": e.estimateEmail ?? "",
                      "phone": e.estimateMobile ?? "",
                      "name": e.name ?? "",
                    })
                .toList() ??
            [];
    controller.newClientDepositInvoiceProfiles.value = event
            .contactInformationData?.clientDetails?.emails?.depositInvoiceEmails
            ?.map<Map<String, String>>((e) => {
                  "email": e.depositInvoiceEmail ?? "",
                  "name": e.name ?? "",
                  "phone": e.depositInvoiceMobile ?? "",
                })
            .toList() ??
        [];
    controller.newClientInvoiceProfiles.value =
        event.contactInformationData?.clientDetails?.emails?.invoiceEmails
                ?.map<Map<String, String>>((e) => {
                      "email": e.invoiceEmail ?? "",
                      "name": e.name ?? "",
                      "phone": e.invoiceMobile ?? "",
                    })
                .toList() ??
            [];

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: StatefulBuilder(builder: (context, setState) {
          return SizedBox(
            width: MediaQuery.of(context).size.width,
            // height: MediaQuery.of(context).size.height * 0.7,
            child: Container(
              margin: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor, width: 1),
              ),
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  const CustomText(
                    text: "Assign Client",
                    textColor: Colors.white,
                  ),
                  SizedBox(height: 2.5.h),
                  Container(
                    height: 5.5.h,
                    decoration: BoxDecoration(
                      border: Border.all(color: pinkColor, width: 2),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: TabBar(
                      controller: tabController,
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelStyle: TextStyle(
                        fontSize: isTab() ? 8.sp : 10.sp,
                        fontWeight: FontWeight.w500,
                        fontFamily: "Kanit",
                      ),
                      dividerColor: Colors.transparent,
                      indicator: const BoxDecoration(
                        color: pinkColor,
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.white,
                      onTap: (value) {
                        if (value == 1) {
                          Get.put(AdminClientAddController())
                              .selectedCompany
                              .value = BusinessProfile();
                          firstNameController.text =
                              event.contactInformationData?.firstName ?? "";
                          lastNameController.text =
                              event.contactInformationData?.lastName ?? "";
                          emailController.text =
                              event.contactInformationData?.email ?? "";
                          phoneController.text =
                              CustomWidgets.formatMobileNumber(
                                  event.contactInformationData?.mobile ?? "");
                          controller.companyController.value.text =
                              event.contactInformationData?.company ?? "";
                          controller.companyAddressController.value.text = event
                                  .contactInformationData
                                  ?.clientDetails
                                  ?.companyAddress ??
                              "";
                          coiAddressController.text = event
                                  .contactInformationData
                                  ?.clientDetails
                                  ?.cOIAddress ??
                              "";
                          controller.newClientEstimateProfiles.value = event
                                  .contactInformationData
                                  ?.clientDetails
                                  ?.emails
                                  ?.estimateEmails
                                  ?.map<Map<String, String>>((e) => {
                                        "email": e.estimateEmail ?? "",
                                        "phone": e.estimateMobile ?? "",
                                        "name": e.name ?? "",
                                      })
                                  .toList() ??
                              [];
                          controller
                              .newClientDepositInvoiceProfiles.value = event
                                  .contactInformationData
                                  ?.clientDetails
                                  ?.emails
                                  ?.depositInvoiceEmails
                                  ?.map<Map<String, String>>((e) => {
                                        "email": e.depositInvoiceEmail ?? "",
                                        "name": e.name ?? "",
                                        "phone": e.depositInvoiceMobile ?? "",
                                      })
                                  .toList() ??
                              [];
                          controller.newClientInvoiceProfiles.value = event
                                  .contactInformationData
                                  ?.clientDetails
                                  ?.emails
                                  ?.invoiceEmails
                                  ?.map<Map<String, String>>((e) => {
                                        "email": e.invoiceEmail ?? "",
                                        "name": e.name ?? "",
                                        "phone": e.invoiceMobile ?? "",
                                      })
                                  .toList() ??
                              [];
                        }
                      },
                      tabs: const [
                        Tab(text: 'Existing Client'),
                        Tab(text: 'Add New Client'),
                      ],
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Expanded(
                    child: TabBarView(
                      physics: const NeverScrollableScrollPhysics(),
                      controller: tabController,
                      children: [
                        // Existing Client tab
                        Column(
                          children: [
                            CustomTextField(
                              controller: searchClientController,
                              hintText: "Search here",
                              prefixIcon: "assets/images/ic_search.png",
                              onChanged: (value) {
                                // Cancel previous timer
                                if (_searchDebounce?.isActive ?? false) {
                                  _searchDebounce!.cancel();
                                }

                                // Start new timer
                                _searchDebounce = Timer(
                                    const Duration(milliseconds: 500), () {
                                  if ((value ?? "").isNotEmpty) {
                                    searchExistingClient
                                        .getAllAdminClientListSearchEnable
                                        .value = true;
                                    searchExistingClient.hitGetAllClientApi(
                                        search: value ?? "");
                                  } else {
                                    searchExistingClient
                                        .getAllAdminClientListSearchEnable
                                        .value = false;
                                  }
                                });
                                return null;
                              },
                            ),
                            SizedBox(height: 1.h),
                            // Show loader below the list when searching
                            if (searchExistingClient.isSearchLoading.value)
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: CircularProgressIndicator(
                                  color: pinkColor,
                                  strokeWidth: 2,
                                ),
                              ),
                            Expanded(child: Obx(() {
                              List<UserData> getAllAdminClientData =
                                  searchExistingClient
                                          .getAllAdminClientListSearchEnable
                                          .value
                                      ? searchExistingClient
                                          .getAllAdminClientSearchList
                                      : searchExistingClient
                                          .getAllAdminClientList;

                              return Column(
                                children: [
                                  Expanded(
                                    child: ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: getAllAdminClientData.length,
                                      itemBuilder: (context, index) {
                                        UserData model =
                                            getAllAdminClientData[index];

                                        // Determine if this tile is selected
                                        bool isSelected =
                                            model.sId == selectedClientId;

                                        return InkWell(
                                          onTap: () {
                                            setState(() {
                                              selectedClientId = model.sId!;
                                              selectedClient = model;
                                              isApproved =
                                                  model.isApproved ?? false;
                                              (context as Element)
                                                  .markNeedsBuild();
                                            });
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 15),
                                            margin: const EdgeInsets.only(
                                                bottom: 10),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? pinkColor // Highlight selected tile
                                                  : index.isEven
                                                      ? whiteColor.withAlpha(30)
                                                      : Colors.transparent,
                                              border: Border.all(
                                                  color:
                                                      whiteColor.withAlpha(30),
                                                  width: 1.5),
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      CustomText(
                                                        text: model.firstName ==
                                                                    null ||
                                                                model.firstName ==
                                                                    ""
                                                            ? "${model.businessProfileId?.companyName}"
                                                            : "${model.firstName ?? "N/A"} ${model.lastName ?? "N/A"}",
                                                        textColor: whiteColor,
                                                        fontWeight:
                                                            FontWeight.w300,
                                                        textSize: 9,
                                                      ),
                                                      CustomText(
                                                        text: model
                                                                .businessProfileId
                                                                ?.companyName ??
                                                            "N/A",
                                                        textColor: greenColor,
                                                        fontWeight:
                                                            FontWeight.w300,
                                                        textSize: 9,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      CustomText(
                                                        text: model.email ??
                                                            "N/A",
                                                        textAlign:
                                                            TextAlign.center,
                                                        textColor: whiteColor,
                                                        fontWeight:
                                                            FontWeight.w300,
                                                        textSize: 9,
                                                        maxlines: 1,
                                                      ),
                                                      CustomText(
                                                        text: CustomWidgets
                                                            .formatMobileNumber(
                                                                model.mobile ??
                                                                    ""),
                                                        textAlign:
                                                            TextAlign.center,
                                                        textColor: whiteColor,
                                                        fontWeight:
                                                            FontWeight.w300,
                                                        textSize: 9,
                                                        maxlines: 1,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(width: 2.w),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.end,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          const CustomText(
                                                            text: "Status:",
                                                            textAlign:
                                                                TextAlign.end,
                                                            textColor:
                                                                whiteColor,
                                                            fontWeight:
                                                                FontWeight.w300,
                                                            textSize: 9,
                                                          ),
                                                          SizedBox(width: 1.w),
                                                          RichText(
                                                            text: TextSpan(
                                                              style:
                                                                  const TextStyle(
                                                                color:
                                                                    whiteColor,
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w300,
                                                              ),
                                                              children: [
                                                                TextSpan(
                                                                  text: model.isActive ??
                                                                          false
                                                                      ? "Active"
                                                                      : "Inactive",
                                                                  style:
                                                                      const TextStyle(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                  ),
                                                                ),
                                                              ],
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
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              );
                            })),
                            SizedBox(height: 1.h),

                            Row(
                              children: [
                                Checkbox(
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                  value: sentEmailToClientOnAssign,
                                  activeColor: pinkColor,
                                  side: const BorderSide(color: whiteColor),
                                  onChanged: (bool? value) {
                                    setState(() {
                                      sentEmailToClientOnAssign =
                                          value ?? false;
                                    });
                                  },
                                ),
                                const Expanded(
                                  child: CustomText(
                                    text:
                                        "Send an email to client informing account creation",
                                    textColor: whiteColor,
                                    textSize: 10,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 1.h),
                            SizedBox(
                              height: 5.h,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: CustomStrokeBtn(
                                      onTap: () {
                                        Get.back();
                                      },
                                      title: 'Close',
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  Expanded(
                                    child: CustomButton(
                                      onTap: () async {
                                        if (selectedClientId != null) {
                                          final selectedClientDetails =
                                              selectedClient?.businessProfileId
                                                  ?.clientDetails;
                                          final eventClientDetails = widget
                                              .contactInformationData
                                              ?.clientDetails;

                                          // Check if billing details are different
                                          final areBillingDetailsDifferent =
                                              _areClientDetailsDifferent(
                                                  selectedClientDetails,
                                                  eventClientDetails);

                                          // Function to handle approval and assignment
                                          void handleApprovalAndAssignment() {
                                            if (isApproved == false) {
                                              CustomAlertDialog.showAlertDialog(
                                                  onTap: () async {
                                                    Get.back();

                                                    hitApproveMultiClient([
                                                      {
                                                        "id":
                                                            selectedClientId ??
                                                                ""
                                                      }
                                                    ]);
                                                    CustomWidgets.showLoader();
                                                    DioClient().patch(
                                                        "${ApiUrls.assignClient}/${widget.eventData?.sId}",
                                                        {
                                                          "userId":
                                                              selectedClientId,
                                                          "sentEmailToClientOnAssign":
                                                              sentEmailToClientOnAssign,
                                                        }).then((value) {
                                                      CustomWidgets
                                                          .hideLoader();
                                                      Get.back();
                                                      Future.delayed(
                                                          const Duration(
                                                              milliseconds:
                                                                  400));
                                                      if (value != null) {
                                                        var response =
                                                            SingleResponse<
                                                                NewRequestDetailModel>.fromJson(
                                                          value.data,
                                                          (json) =>
                                                              NewRequestDetailModel
                                                                  .fromJson(
                                                                      json),
                                                        );
                                                        if (response.success ??
                                                            false) {
                                                          CustomWidgets
                                                              .successSnackBar(
                                                                  content: response
                                                                      .message
                                                                      .toString());
                                                          WidgetsBinding
                                                              .instance
                                                              .addPostFrameCallback(
                                                                  (_) {
                                                            widget
                                                                .newRequestController
                                                                ?.hitGetActionRequiredDetailApi(widget
                                                                        .eventData
                                                                        ?.sId ??
                                                                    "0");
                                                            Get.back();
                                                          });
                                                        } else {
                                                          CustomWidgets.errorSnackBar(
                                                              content: response
                                                                  .message
                                                                  .toString());
                                                        }
                                                      }
                                                    });
                                                    Get.back();
                                                  },
                                                  title: "Alert!",
                                                  btnText: "Verify and Assign",
                                                  subTitle:
                                                      "The Profile you are trying to assign is not verified. Do you want to verify and assign?",
                                                  additionalWidgets: [
                                                    Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        SizedBox(
                                                          height: 1.h,
                                                        ),
                                                        const Center(
                                                          child: CustomText(
                                                            text:
                                                                "Client Details:",
                                                            textSize: 12,
                                                            textColor:
                                                                whiteColor,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                        Container(
                                                          margin:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 6),
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(8),
                                                          decoration:
                                                              BoxDecoration(
                                                            border: Border.all(
                                                                color:
                                                                    pinkColor,
                                                                width: 1),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        12),
                                                          ),
                                                          child: Column(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              if (selectedClient
                                                                          ?.companyName !=
                                                                      null &&
                                                                  selectedClient!
                                                                      .companyName!
                                                                      .isNotEmpty)
                                                                Row(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    const CustomText(
                                                                      text:
                                                                          "Company: ",
                                                                      textSize:
                                                                          10,
                                                                      textColor:
                                                                          pinkColor,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                    ),
                                                                    Expanded(
                                                                      child:
                                                                          CustomText(
                                                                        text: selectedClient?.companyName ??
                                                                            "",
                                                                        textSize:
                                                                            10,
                                                                        textColor:
                                                                            whiteColor,
                                                                        fontWeight:
                                                                            FontWeight.w500,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  const CustomText(
                                                                    text:
                                                                        "Name: ",
                                                                    textSize:
                                                                        10,
                                                                    textColor:
                                                                        pinkColor,
                                                                  ),
                                                                  Expanded(
                                                                    child:
                                                                        CustomText(
                                                                      text:
                                                                          "${(selectedClient?.firstName ?? "")} ${(selectedClient?.lastName) ?? ""}",
                                                                      textSize:
                                                                          10,
                                                                      textColor:
                                                                          whiteColor,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  const CustomText(
                                                                    text:
                                                                        "Email: ",
                                                                    textSize:
                                                                        10,
                                                                    textColor:
                                                                        pinkColor,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                  ),
                                                                  Expanded(
                                                                    child:
                                                                        CustomText(
                                                                      text: (selectedClient
                                                                              ?.email ??
                                                                          ""),
                                                                      textSize:
                                                                          10,
                                                                      textColor:
                                                                          whiteColor,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),

                                                              // Padding(
                                                              //   padding: const EdgeInsets.symmetric(
                                                              //       horizontal: 4.0),
                                                              //   child: Image.asset(
                                                              //     'assets/images/ic_star.png',
                                                              //     width: 12,
                                                              //   ),
                                                              // ),

                                                              Row(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  const CustomText(
                                                                    text:
                                                                        "Phone: ",
                                                                    textSize:
                                                                        10,
                                                                    textColor:
                                                                        pinkColor,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                  ),
                                                                  Expanded(
                                                                    child:
                                                                        CustomText(
                                                                      text: PhoneNumberFormatter.formattedPhoneNumber(
                                                                          selectedClient?.mobile ??
                                                                              ""),
                                                                      textSize:
                                                                          10,
                                                                      textColor:
                                                                          whiteColor,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              // const SizedBox(
                                                              //     height: 10,
                                                              //     child: VerticalDivider()),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  ]);

                                              return;
                                            }
                                            CustomWidgets.showLoader();
                                            DioClient().patch(
                                                "${ApiUrls.assignClient}/${widget.eventData?.sId}",
                                                {
                                                  "userId": selectedClientId,
                                                  "sentEmailToClientOnAssign":
                                                      sentEmailToClientOnAssign,
                                                }).then((value) {
                                              CustomWidgets.hideLoader();

                                              Get.back();
                                              Future.delayed(const Duration(
                                                  milliseconds: 400));
                                              if (value != null) {
                                                var response = SingleResponse<
                                                    NewRequestDetailModel>.fromJson(
                                                  value.data,
                                                  (json) =>
                                                      NewRequestDetailModel
                                                          .fromJson(json),
                                                );
                                                if (response.success ?? false) {
                                                  CustomWidgets.successSnackBar(
                                                      content: response.message
                                                          .toString());
                                                  WidgetsBinding.instance
                                                      .addPostFrameCallback(
                                                          (_) {
                                                    widget.newRequestController
                                                        ?.hitGetActionRequiredDetailApi(
                                                            widget.eventData
                                                                    ?.sId ??
                                                                "0");
                                                    Get.back();
                                                  });
                                                } else {
                                                  CustomWidgets.errorSnackBar(
                                                      content: response.message
                                                          .toString());
                                                }
                                              }
                                            });
                                          }

                                          // Show billing details alert only if they are different
                                          if (areBillingDetailsDifferent) {
                                            CustomAlertDialog.showAlertDialog(
                                              onTap: () {
                                                Get.back();
                                                handleApprovalAndAssignment();
                                              },
                                              title: "Alert",
                                              subTitle: "",
                                              btnText: "Assign",
                                              additionalWidgets: [
                                                SizedBox(height: 2.h),
                                                Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 10),
                                                  child: RichText(
                                                    textAlign: TextAlign.center,
                                                    text: TextSpan(
                                                      style: const TextStyle(
                                                        color: whiteColor,
                                                        fontSize: 15,
                                                        fontFamily: "Kanit",
                                                      ),
                                                      children: [
                                                        const TextSpan(
                                                          text:
                                                              "We've noticed the billing details of selected client and provided with contact information is different. If you wish to update billing details of selected client, click ",
                                                        ),
                                                        WidgetSpan(
                                                          child:
                                                              GestureDetector(
                                                            onTap: () {
                                                              Get.back();
                                                              showEditClientCompareBillingDialog(
                                                                  selectedClient,
                                                                  handleApprovalAndAssignment);
                                                            },
                                                            child: const Text(
                                                              "here",
                                                              style: TextStyle(
                                                                color:
                                                                    pinkColor,
                                                                fontSize: 17,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                fontFamily:
                                                                    "Kanit",
                                                                decoration:
                                                                    TextDecoration
                                                                        .underline,
                                                                decorationColor:
                                                                    whiteColor,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        const TextSpan(
                                                          text:
                                                              ". Or you can continue with assigning client.",
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            );
                                          } else {
                                            // If billing details are the same, proceed directly
                                            handleApprovalAndAssignment();
                                          }
                                        }
                                      },
                                      color: selectedClientId != null
                                          ? pinkColor
                                          : greenColor,
                                      title: 'Assign',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        // Add New Client tab
                        Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    ClientPersonalDetailsWidget(
                                      firstNameController: firstNameController,
                                      lastNameController: lastNameController,
                                      phoneController: phoneController,
                                      emailController: emailController,
                                      selectedProfileType: selectedProfileType,
                                      onProfileTypeChanged:
                                          (String newProfileType) {
                                        setState(() {
                                          selectedProfileType = newProfileType;
                                        });
                                      },
                                    ),
                                    SizedBox(
                                      height: 1.5.h,
                                    ),
                                    Obx(
                                      () => ClientCompanyDetailWidget(
                                        companyController:
                                            controller.companyController.value,
                                        companyAddressController: controller
                                            .companyAddressController.value,
                                        selectedProfileType:
                                            selectedProfileType,
                                        selectExistingCompany:
                                            selectExistingCompany,
                                        useSameAddressForCOI:
                                            useSameAddressForCOI,
                                        coiAddressController:
                                            coiAddressController,
                                        // isClientDetailsDifferent:
                                        // _areClientDetailsDifferent(
                                        //     selectedClientDetails,
                                        //     eventClientDetails),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 1.5.h,
                                    ),
                                    Obx(
                                      () => ClientBillingAddressWidget(
                                          estimateProfiles: controller
                                              .newClientEstimateProfiles
                                              .toList(),
                                          depositInvoiceProfiles: controller
                                              .newClientDepositInvoiceProfiles
                                              .toList(),
                                          invoiceProfiles: controller
                                              .newClientInvoiceProfiles
                                              .toList(),
                                          coiAddressController:
                                              coiAddressController,
                                          billingFullNameController:
                                              billingFullNameController,
                                          billingEmailController:
                                              billingEmailController,
                                          billingPhoneController:
                                              billingPhoneController),
                                    ),
                                    // Row(
                                    //   children: [
                                    //     Expanded(
                                    //       child: CustomTextField(
                                    //         maxLines: 1,
                                    //         controller: firstNameController,
                                    //         heading: "First Name",
                                    //         hintText: "First Name",
                                    //         textInputAction: TextInputAction.next,
                                    //       ),
                                    //     ),
                                    //     const SizedBox(width: 8),
                                    //     Expanded(
                                    //       child: CustomTextField(
                                    //         maxLines: 1,
                                    //         controller: lastNameController,
                                    //         heading: "Last Name",
                                    //         hintText: "Last Name",
                                    //         textInputAction: TextInputAction.next,
                                    //       ),
                                    //     ),
                                    //   ],
                                    // ),
                                    // SizedBox(height: 0.5.h),
                                    // CustomTextField(
                                    //   controller: phoneController,
                                    //   heading: "Phone Number",
                                    //   hintText: "Phone Number",
                                    //   textInputAction: TextInputAction.next,
                                    //   maxLength: 12,
                                    //   inputFormatters: [
                                    //     FilteringTextInputFormatter.digitsOnly,
                                    //     PhoneNumberFormatter(),
                                    //   ],
                                    // ),
                                    // SizedBox(height: 0.5.h),
                                    // CustomTextField(
                                    //   controller: emailController,
                                    //   heading: "Email",
                                    //   hintText: "Email",
                                    //   textInputAction: TextInputAction.next,
                                    // ),
                                    // SizedBox(height: 0.5.h),
                                    // CustomTextField(
                                    //   controller: companyController,
                                    //   heading: "Company Name",
                                    //   hintText: "Company Name",
                                    //   textInputAction: TextInputAction.next,
                                    // ),
                                    SizedBox(
                                      height: 1.h,
                                    )
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 1.h),
                            Row(
                              children: [
                                Checkbox(
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                  value: sentEmailToClientOnAssign,
                                  activeColor: pinkColor,
                                  side: const BorderSide(color: whiteColor),
                                  onChanged: (bool? value) {
                                    setState(() {
                                      sentEmailToClientOnAssign =
                                          value ?? false;
                                    });
                                  },
                                ),
                                const Expanded(
                                  child: CustomText(
                                    text:
                                        "Send an email to client informing account creation",
                                    textColor: whiteColor,
                                    textSize: 10,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 5.h,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: CustomStrokeBtn(
                                      onTap: () {
                                        Get.back();
                                      },
                                      title: 'Close',
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  Expanded(
                                    child: CustomButton(
                                      onTap: () async {
                                        if (firstNameController.text
                                                .trim()
                                                .isEmpty &&
                                            controller
                                                .companyController.value.text
                                                .trim()
                                                .isEmpty) {
                                          CustomWidgets.errorSnackBar(
                                              content:
                                                  "Please enter first name");
                                          return;
                                        }
                                        if (lastNameController.text
                                                .trim()
                                                .isEmpty &&
                                            controller
                                                .companyController.value.text
                                                .trim()
                                                .isEmpty) {
                                          CustomWidgets.errorSnackBar(
                                              content:
                                                  "Please enter last name");
                                          return;
                                        }
                                        if (controller
                                                .companyController.value.text
                                                .trim()
                                                .isEmpty &&
                                            (firstNameController.text
                                                    .trim()
                                                    .isEmpty ||
                                                lastNameController.text
                                                    .trim()
                                                    .isEmpty)) {
                                          CustomWidgets.errorSnackBar(
                                              content:
                                                  "Please enter company name");
                                          return;
                                        }
                                        if (emailController.text
                                            .trim()
                                            .isEmpty) {
                                          CustomWidgets.errorSnackBar(
                                              content: "Please enter email");
                                          return;
                                        }
                                        if (!CustomWidgets.validateEmail(
                                            emailController.text.trim())) {
                                          CustomWidgets.errorSnackBar(
                                              content:
                                                  "Please enter valid email");
                                          return;
                                        }
                                        if (phoneController.text
                                            .trim()
                                            .isEmpty) {
                                          CustomWidgets.errorSnackBar(
                                              content:
                                                  "Please enter phone number");
                                          return;
                                        }
                                        if (phoneController.text
                                                .replaceAll("-", "")
                                                .trim()
                                                .length <
                                            10) {
                                          CustomWidgets.errorSnackBar(
                                              content:
                                                  "Please enter valid phone number");
                                          return;
                                        }
                                        // String deviceToken =
                                        //     await NotificationServices()
                                        //         .getDeviceToken();
                                        UserModel userModel =
                                            Get.find<Storage>()
                                                .restoreUserData();

                                        // Build emails object for billing information with formatted phone numbers
                                        Map<String, dynamic>
                                            buildEmailsObject() {
                                          return {
                                            "estimateEmails": controller
                                                .newClientEstimateProfiles
                                                .map((profile) {
                                              return {
                                                "name": profile['name'],
                                                "estimateEmail":
                                                    CustomWidgets.sanitizeEmail(
                                                        profile['email'] ?? ''),
                                                "estimateMobile":
                                                    profile['phone']
                                                        ?.replaceAll("-", "")
                                                        .trim(), // Strip dashes
                                              };
                                            }).toList(),
                                            "invoiceEmails": controller
                                                .newClientInvoiceProfiles
                                                .map((profile) {
                                              return {
                                                "name": profile['name'],
                                                "invoiceEmail":
                                                    CustomWidgets.sanitizeEmail(
                                                        profile['email'] ?? ''),
                                                "invoiceMobile":
                                                    profile['phone']
                                                        ?.replaceAll("-", "")
                                                        .trim(), // Strip dashes
                                              };
                                            }).toList(),
                                            "depositInvoiceEmails": controller
                                                .newClientDepositInvoiceProfiles
                                                .map((profile) {
                                              return {
                                                "name": profile['name'],
                                                "depositInvoiceEmail":
                                                    CustomWidgets.sanitizeEmail(
                                                        profile['email'] ?? ''),
                                                "depositInvoiceMobile":
                                                    profile['phone']
                                                        ?.replaceAll("-", "")
                                                        .trim(), // Strip dashes
                                              };
                                            }).toList(),
                                          };
                                        }

                                        // Build clientDetails emails object with unformatted phone numbers
                                        Map<String, dynamic>
                                            buildClientDetailsEmailsObject() {
                                          return {
                                            "estimateEmails": controller
                                                .newClientEstimateProfiles
                                                .map((profile) {
                                              return {
                                                "name": profile['name'],
                                                "estimateEmail":
                                                    CustomWidgets.sanitizeEmail(
                                                        profile['email'] ?? ''),
                                                "estimateMobile": profile[
                                                        'phone']
                                                    ?.replaceAll('-', '')
                                                    .trim(), // Remove dashes
                                              };
                                            }).toList(),
                                            "invoiceEmails": controller
                                                .newClientInvoiceProfiles
                                                .map((profile) {
                                              return {
                                                "name": profile['name'],
                                                "invoiceEmail":
                                                    CustomWidgets.sanitizeEmail(
                                                        profile['email'] ?? ''),
                                                "invoiceMobile": profile[
                                                        'phone']
                                                    ?.replaceAll('-', '')
                                                    .trim(), // Remove dashes
                                              };
                                            }).toList(),
                                            "depositInvoiceEmails": controller
                                                .newClientDepositInvoiceProfiles
                                                .map((profile) {
                                              return {
                                                "name": profile['name'],
                                                "depositInvoiceEmail":
                                                    CustomWidgets.sanitizeEmail(
                                                        profile['email'] ?? ''),
                                                "depositInvoiceMobile": profile[
                                                        'phone']
                                                    ?.replaceAll('-', '')
                                                    .trim(), // Remove dashes
                                              };
                                            }).toList(),
                                          };
                                        }

                                        // Determine COI address
                                        String coiAddress = useSameAddressForCOI
                                            ? ""
                                            : coiAddressController.text.trim();

                                        var map = {
                                          "firstName":
                                              firstNameController.text.trim(),
                                          "lastName":
                                              lastNameController.text.trim(),
                                          "mobile": phoneController.text
                                              .trim()
                                              .replaceAll('-', '')
                                              .trim(),
                                          "email": CustomWidgets.sanitizeEmail(
                                              emailController.text),
                                          "isBusinessProfile":
                                              selectedProfileType ==
                                                  "Primary Contact",
                                          "companyName": controller
                                              .companyController.value.text
                                              .trim(),
                                          "isSameAddress": useSameAddressForCOI,
                                          "companyAddress": controller
                                              .companyAddressController
                                              .value
                                              .text
                                              .trim(),
                                          "COIAddress": coiAddress,
                                          "emails": buildEmailsObject(),
                                          "forceAdd": false,
                                          "clientDetails": {
                                            "emails":
                                                buildClientDetailsEmailsObject(),
                                            "companyAddress": controller
                                                .companyAddressController
                                                .value
                                                .text
                                                .trim(),
                                            "COIAddress": coiAddress,
                                          },
                                          "createdBy": userModel.id,
                                        };

                                        // Add existingBusinessProfileId if selecting existing company
                                        if (selectExistingCompany &&
                                            controller.selectedCompany.value
                                                    .sId !=
                                                null) {
                                          map["existingBusinessProfileId"] =
                                              controller
                                                  .selectedCompany.value.sId;
                                        }
                                        CustomWidgets.showLoader();
                                        await DioClient()
                                            .post(ApiUrls.addClient, map)
                                            .then((value) async {
                                          Get.back();
                                          if (value != null) {
                                            var response = SingleResponse<
                                                UserData>.fromJson(
                                              value.data,
                                              (json) => UserData.fromJson(json),
                                            );
                                            if (response.success ?? false) {
                                              firstNameController.text = "";
                                              lastNameController.text = "";
                                              emailController.text = "";
                                              phoneController.text = "";
                                              controller.companyController.value
                                                  .text = "";
                                              final clientId =
                                                  response.data?.sId;
                                              final isApproved =
                                                  response.data?.isApproved ??
                                                      false;

                                              // If client is not approved, show approval dialog
                                              if (!isApproved) {
                                                CustomAlertDialog
                                                    .showAlertDialog(
                                                  onTap: () async {
                                                    await hitApproveMultiClient([
                                                      {"id": clientId ?? ""}
                                                    ]);
                                                    Get.back();
                                                    // Optionally, assign client after approval
                                                    DioClient().patch(
                                                      "${ApiUrls.assignClient}/${widget.eventData?.sId}",
                                                      {
                                                        "userId": clientId,
                                                        "sentEmailToClientOnAssign":
                                                            sentEmailToClientOnAssign,
                                                      },
                                                    ).then((value) {
                                                      Get.back();
                                                      if (value != null) {
                                                        var response =
                                                            SingleResponse<
                                                                NewRequestDetailModel>.fromJson(
                                                          value.data,
                                                          (json) =>
                                                              NewRequestDetailModel
                                                                  .fromJson(
                                                                      json),
                                                        );
                                                        if (response.success ??
                                                            false) {
                                                          CustomWidgets
                                                              .successSnackBar(
                                                                  content: response
                                                                      .message
                                                                      .toString());
                                                          widget
                                                              .newRequestController
                                                              ?.hitGetActionRequiredDetailApi(
                                                                  widget.eventData
                                                                          ?.sId ??
                                                                      "0");
                                                        } else {
                                                          CustomWidgets.errorSnackBar(
                                                              content: response
                                                                  .message
                                                                  .toString());
                                                        }
                                                      }
                                                    });
                                                  },
                                                  title: "Alert!",
                                                  btnText: "Approve",
                                                  subTitle:
                                                      "The Client you are trying to assign is not approved. Do you want to approve them before assigning?",
                                                );
                                                return;
                                              }

                                              // If already approved, assign client directly
                                              DioClient().patch(
                                                "${ApiUrls.assignClient}/${widget.eventData?.sId}",
                                                {
                                                  "userId": clientId,
                                                  "sentEmailToClientOnAssign":
                                                      sentEmailToClientOnAssign,
                                                },
                                              ).then((value) {
                                                Get.back();
                                                Get.back();
                                                if (value != null) {
                                                  var response = SingleResponse<
                                                      NewRequestDetailModel>.fromJson(
                                                    value.data,
                                                    (json) =>
                                                        NewRequestDetailModel
                                                            .fromJson(json),
                                                  );
                                                  if (response.success ??
                                                      false) {
                                                    CustomWidgets
                                                        .successSnackBar(
                                                            content: response
                                                                .message
                                                                .toString());
                                                    widget.newRequestController
                                                        ?.hitGetActionRequiredDetailApi(
                                                            widget.eventData
                                                                    ?.sId ??
                                                                "");
                                                  } else {
                                                    CustomWidgets.errorSnackBar(
                                                        content: response
                                                            .message
                                                            .toString());
                                                  }
                                                }
                                              });
                                            }
                                          }
                                        });
                                      },
                                      color: pinkColor,
                                      title: 'Add Client',
                                    ),
                                  ),
                                ],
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
          );
        }),
      ),
    ).then((e) {
      searchExistingClient.getAllAdminClientSearchList.clear();
      searchExistingClient.getAllAdminClientList.clear();
      searchClientController.clear();
    });
  }

  void _showDialog(dynamic model, int index) {
    CustomAlertDialog.showDelayedDeleteDialog(
      color: redColor,
      title: "Delete",
      subTitle: "Are you sure you want to delete this position?",
      onTap: () {
        widget.newRequestController!.eventId.value = widget.eventData!.sId!;
        showPasswordDialog(model, index);
      },
    );
  }

  void showPasswordDialog(model, int index) {
    final passwordController = TextEditingController();
    var isPasswordOn = false.obs;
    var isLoading = false.obs;

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: SingleChildScrollView(
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1),
            ),
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CustomText(
                  text: "Please enter the password to confirm",
                  textColor: whiteColor,
                  textAlign: TextAlign.center,
                  textSize: 12,
                ),
                SizedBox(height: 2.5.h),
                Obx(() {
                  return CustomTextField(
                    controller: passwordController,
                    heading: "Password",
                    hintText: "Enter password here",
                    password: !isPasswordOn.value,
                    maxLines: 1,
                    textInputAction: TextInputAction.done,
                    surfixIconColor: whiteColor,
                    onTapSurfix: () {
                      isPasswordOn.value = !isPasswordOn.value;
                    },
                    suffixIcon: isPasswordOn.value
                        ? "assets/images/ic_password_off.png"
                        : "assets/images/ic_password_on.png",
                    prefixIcon: "assets/images/ic_password.png",
                  );
                }),
                SizedBox(height: 2.5.h),
                CustomButton(
                  onTap: () async {
                    Get.back();
                    isLoading.value = true;
                    if (isLoading.value) {
                      CustomWidgets.showLoader();
                    }
                    await DioClient().patch(
                      "${ApiUrls.deleteSession}/${model.sId ?? ""}",
                      {"confirmationPassword": passwordController.text},
                    ).then((value) async {
                      isLoading.value = false;
                      // Get.back();
                      CustomWidgets.hideLoader();

                      if (value != null && value.statusCode == 200) {
                        // Add Delete Log
                        UserModel userModel =
                            Get.find<Storage>().restoreUserData();
                        await DioClient().put(
                            "${ApiUrls.addLog}/${widget.newRequestController?.eventId.value}",
                            {
                              "actionById": userModel.id,
                              "sessionId": model.sId,
                              "description":
                                  "${model.sessionName} session is deleted",
                            });

                        // Remove the session from the list and update the UI
                        setState(() {
                          widget.sessionData?.removeAt(index);
                        });

                        // Optionally, refetch session data if needed
                        widget.newRequestController
                            ?.hitGetActionRequiredDetailApi(
                                widget.eventData?.sId ?? "");
                      }
                    });
                  },
                  color: pinkColor,
                  title: "Submit",
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  DateTime selectedDateEditSession = DateTime.now();
  Future<void> _selectDateEditSession(
      BuildContext context, bool fromDate, startDate, endDates) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(widget.eventData?.eventStart.toString()),
        lastDate: parseDateTime(widget.eventData?.eventEnd.toString()));
    if (picked != null && picked != selectedDateEditSession) {
      setState(() {
        selectedDateEditSession = picked;
        if (fromDate) {
          sessionStartDateEditController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDateEditSession.toIso8601String());
        } else {
          sessionEndDateEditController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDateEditSession.toIso8601String());
        }
      });
    }
  }

  void _showAddSessionDialog(startDate, endDates) {
    poNumberController.clear();

    showDialog(
      context: Get.context!,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        void focusListener() {
          if (context.mounted) {
            setState(() {});
          }
        }

        sessionNameFocusNode.addListener(focusListener);

        return Dialog(
          // contentPadding: EdgeInsets.zero,
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          child: Container(
            width: double.infinity,
            // height: 68.h,
            margin: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                color: blackColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pinkColor, width: 1)),
            padding: const EdgeInsets.all(15),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 0.5.h,
                  ),
                  const CustomText(
                    text: "Sessions",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 14,
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  CustomTextField(
                    controller: sessionNameController,
                    heading: "Session name",
                    hintText: "Type here...",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            _selectDateSession(
                                context, true, startDate, endDates);
                          },
                          child: CustomTextField(
                            heading: "Session Start  ",
                            controller: sessionStartDateController,
                            hintText: "Type here...",
                            suffixIcon: 'assets/images/ic_calender.png',
                            textInputType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            enabled: false,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 1.5.h,
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            _selectDateSession(
                                context, false, startDate, endDates);
                          },
                          child: CustomTextField(
                            heading: "Session End ",
                            controller: sessionEndDateController,
                            hintText: "Type here...",
                            suffixIcon: 'assets/images/ic_calender.png',
                            textInputType: TextInputType.text,
                            textInputAction: TextInputAction.next,
                            enabled: false,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: poNumberController,
                    heading: "PO Number",
                    hintText: "Type here...",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    maxLength: 10,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    focusNode: sessionNameFocusNode,
                    controller: sessionPointOfContact,
                    heading: "Session Point Of Contact",
                    hintText: "Type here...",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    maxLines: 1,
                  ),
                  if (sessionNameFocusNode.hasFocus)
                    Container(
                      // height: 20.h,
                      decoration: BoxDecoration(
                        color: blackColor,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: pinkColor),
                      ),
                      child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: buildYourEventController
                              .sessionPointOfContactList.length,
                          itemBuilder: (context, index) {
                            final name = buildYourEventController
                                .sessionPointOfContactList[index]['name'];
                            return GestureDetector(
                              onTap: () {
                                sessionPointOfContact.text = name;
                                sessionContactPhoneController.text =
                                    buildYourEventController
                                            .sessionPointOfContactList[index]
                                        ['phone'];
                                sessionNameFocusNode.unfocus();
                              },
                              child: ListTile(
                                title: CustomText(
                                  text: name,
                                  textSize: 11,
                                  textColor: whiteColor,
                                ),
                              ),
                            );
                          }),
                    ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: sessionContactPhoneController,
                    heading: "Contact Phone",
                    hintText: "Optional",
                    textInputType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    maxLength: 12,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      PhoneNumberFormatter(),
                    ],
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller: sessionCheckInLocation,
                    heading: "Meeting Location",
                    hintText: "Type here...",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Obx(
                    () => (!widget
                            .newRequestController!.isSameAddressAsEvent.value)
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 1.h,
                              ),
                              Text(
                                "Address Line 1",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w300,
                                  fontSize: 12.sp,
                                ),
                              ),
                              SizedBox(height: .5.h),
                              GooglePlaceAutoCompleteTextField(
                                boxDecoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: whiteColor),
                                ),
                                isCrossBtnShown: false,
                                textEditingController: address1Controller,
                                googleAPIKey: ApiUrls.googleBaseUrl,
                                inputDecoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "Type here...",
                                  hintStyle: TextStyle(
                                    color: Colors.grey,
                                    fontSize: isTab() ? 8.sp : 12.sp,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                containerHorizontalPadding: 15,
                                textStyle: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTab() ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w400,
                                ),

                                debounceTime: 800,
                                // default 600 ms,
                                isLatLngRequired: true,
                                getPlaceDetailWithLatLng:
                                    (Prediction prediction) async {
                                  log("placeDetails$prediction");
                                  widget.newRequestController?.lat.value =
                                      prediction.lat ?? "";
                                  widget.newRequestController?.long.value =
                                      prediction.lng ?? "";
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(widget
                                              .newRequestController!.lat.value),
                                          double.parse(widget
                                              .newRequestController!
                                              .long
                                              .value));

                                  if (p.isNotEmpty) {
                                    Placemark place = p[0];
                                    widget.newRequestController?.place.value =
                                        place;
                                    cityController.text = place.locality ??
                                        place.administrativeArea ??
                                        "";
                                    if (place.country == 'Saudi Arabia') {
                                      cityController.text = 'Riyadh';
                                    }
                                    String? shortState =
                                        await getStateShortName(
                                            prediction.placeId!);

                                    stateController.text = shortState ??
                                        place.administrativeArea ??
                                        "";
                                    zipCodeController.text =
                                        place.postalCode ?? "";
                                  }
                                },
                                // itemClick: (Prediction prediction) async {
                                //   address1Controller.text =
                                //       prediction.description ?? "";
                                //   address1Controller.selection =
                                //       TextSelection.fromPosition(TextPosition(
                                //           offset: (prediction.description ?? "")
                                //               .length));
                                // },
                                itemClick: (Prediction prediction) async {
                                  Placemark place =
                                      widget.newRequestController!.place.value;
                                  final fullAddress =
                                      prediction.description ?? "";
                                  final parts = fullAddress.split(',');

                                  // Set Address Line 1 to the first part of the address.
                                  address1Controller.text =
                                      parts.isNotEmpty ? parts[0].trim() : "";

                                  // If there are additional parts, combine them for Address Line 2.
                                  if (parts.length > 1) {
                                    List<String> addressParts = parts
                                        .sublist(1)
                                        .map((p) => p.trim())
                                        .toList();

                                    List<String> excludeKeywords = [
                                      "County",
                                      "City",
                                      "State",
                                      "Province",
                                      "${place.country}"
                                    ];

                                    addressParts.removeWhere((part) =>
                                        excludeKeywords.any((keyword) =>
                                            part.contains(keyword)));

                                    address2Controller.text =
                                        addressParts.join(', ').trim();
                                  } else {
                                    address2Controller.text = "";
                                  }

                                  // Optionally, update the selection of the text in Address Line 1.
                                  address1Controller.selection =
                                      TextSelection.fromPosition(
                                    TextPosition(
                                        offset: address1Controller.text.length),
                                  );
                                },
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller: address2Controller,
                                heading: "Address Line 2",
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller: cityController,
                                heading: "City",
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      heading: "State ",
                                      controller: stateController,
                                      hintText: "Type here...",
                                      textInputType: TextInputType.text,
                                      textInputAction: TextInputAction.next,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 1.5.h,
                                  ),
                                  Expanded(
                                    child: CustomTextField(
                                      heading: "Zip Code",
                                      controller: zipCodeController,
                                      hintText: "Type here...",
                                      textInputType: TextInputType.text,
                                      textInputAction: TextInputAction.done,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Row(
                    children: [
                      Obx(
                        () => Checkbox(
                          visualDensity: VisualDensity.compact,
                          semanticLabel: "Same as event address",
                          checkColor: blackColor,
                          side: const BorderSide(color: whiteColor),
                          value: widget
                              .newRequestController?.isSameAddressAsEvent.value,
                          onChanged: (value) {
                            setState(() {
                              widget.newRequestController?.isSameAddressAsEvent
                                  .value = value ?? true;
                              NewRequestDetailModel? model = widget
                                  .newRequestController
                                  ?.newRequestDetailModel
                                  .value;
                              if (widget.newRequestController!
                                  .isSameAddressAsEvent.value) {
                                sessionCheckInLocation.text =
                                    model?.eventData?.eventVenue ?? "";
                              } else {
                                sessionCheckInLocation.text = "";
                              }
                            });
                          },
                          activeColor: whiteColor,
                        ),
                      ),
                      SizedBox(
                        width: 0.01.w,
                      ),
                      const Expanded(
                        child: CustomText(
                          text: "Use same address as added in event details",
                          textColor: whiteColor,
                          textSize: 11,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: CustomButton(
                              onTap: () {
                                hitCreateSessionApi();
                              },
                              color: pinkColor,
                              title: "Add Session")),
                      SizedBox(
                        width: 4.w,
                      ),
                      Expanded(
                          child: CustomStrokeBtn(
                              onTap: () {
                                Get.back();
                                widget.newRequestController
                                    ?.isSameAddressAsEvent(false);
                              },
                              title: "Cancel"))
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  DateTime selectedDateSession = DateTime.now();
  DateTime selectedDateSessionEnd = DateTime.now();
  Future<void> _selectDateSession(
      BuildContext context, bool fromDate, startDate, endDates) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(startDate.toString()),
        lastDate: parseDateTime(endDates.toString()));
    if (picked != null) {
      setState(() {
        if (fromDate) {
          selectedDateSession = picked;
          sessionStartDateController.text = CustomWidgets.formattedStringDateYy(
              selectedDateSession.toIso8601String());
        } else {
          selectedDateSessionEnd = picked;
          sessionEndDateController.text = CustomWidgets.formattedStringDateYy(
              selectedDateSessionEnd.toIso8601String());
        }
      });
    }
  }

  hitApproveMultiClient(List<Map<String, String>> clientIds) async {
    var map = {"ids": clientIds};
    await DioClient()
        .put(ApiUrls.approveMultipleClient, map)
        .then((value) async {
      if (value != null) {
        var response = SingleResponse<BaseResponse>.fromJson(
          value.data,
          (json) => BaseResponse.fromJson(json),
        );
        if (response.success ?? false) {
          CustomWidgets.successSnackBar(
              content: "Client Profile verified Successfully.");
          Future.delayed(const Duration(milliseconds: 500));
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitCreateSessionApi() async {
    if (sessionNameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter session name");
      return;
    }
    if (sessionStartDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (sessionEndDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select end date");
      return;
    }
    if (sessionPointOfContact.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session point of contact");
      return;
    }
    if (sessionContactPhoneController.text.trim().isNotEmpty) {
      if (sessionContactPhoneController.text.replaceAll("-", "").trim().length <
          10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid contact phone");
        return false;
      }
    }
    if (sessionCheckInLocation.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter meeting location");
      return;
    }
    if (widget.newRequestController!.isSameAddressAsEvent.value == false) {
      if (address1Controller.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue address 1");
        return;
      }
      if (cityController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue city");
        return;
      }
      if (stateController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue state");
        return;
      }
      if (zipCodeController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue zip code");
        return;
      }
    }

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy')
            .parse(sessionStartDateController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy').parse(sessionEndDateController.text.trim()));
    NewRequestDetailModel? model =
        widget.newRequestController?.newRequestDetailModel.value;
    if (widget.newRequestController!.isSameAddressAsEvent.value) {
      sessionCheckInLocation.text = model?.eventData?.eventVenue ?? "";
    }

    var map = {
      "sessionName": sessionNameController.text.trim(),
      "sessionStart": startDate,
      "sessionEnd": endDate,
      "sessionContactPoint": sessionPointOfContact.text.trim(),
      "mobile": sessionContactPhoneController.text.trim().replaceAll("-", ""),
      "meetingLocation": sessionCheckInLocation.text.trim(),
      "eventId": widget.eventData?.sId,
      "sameLocAsEvent": widget.newRequestController!.isSameAddressAsEvent.value,
      "venue": widget.newRequestController!.isSameAddressAsEvent.value
          ? model?.eventData?.eventVenue ?? model?.eventData?.venue ?? ""
          : sessionCheckInLocation.text,
      "venueAddressLine1":
          widget.newRequestController!.isSameAddressAsEvent.value
              ? model?.eventData?.venueAddressLine1
              : address1Controller.text ?? "",
      "venueAddressLine2":
          widget.newRequestController!.isSameAddressAsEvent.value
              ? model?.eventData?.venueAddressLine2
              : address2Controller.text ?? "",
      "venueCity": widget.newRequestController!.isSameAddressAsEvent.value
          ? model?.eventData?.venueCity
          : cityController.text ?? "",
      "venueState": widget.newRequestController!.isSameAddressAsEvent.value
          ? model?.eventData?.venueState
          : stateController.text ?? "",
      "venueZipCode": widget.newRequestController!.isSameAddressAsEvent.value
          ? model?.eventData?.venueZipCode
          : zipCodeController.text ?? ""
    };
    if (poNumberController.text.trim().isNotEmpty) {
      map["poNumber"] = poNumberController.text.trim();
    }

    CustomWidgets.showLoader();
    await DioClient().post(ApiUrls.addSession, map).then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          await DioClient().put("${ApiUrls.addLog}/${widget.eventData?.sId}", {
            "actionById": userModel.id,
            "sessionId": response.data?.sId,
            "description": "${response.data?.sessionName} session is added",
          });
          sessionNameController.text = "";
          startDate = "";
          endDate = "";
          sessionPointOfContact.text = "";
          sessionContactPhoneController.text = "";
          sessionCheckInLocation.text = "";
          sessionStartDateController.text = "";
          sessionEndDateController.text = "";
          Get.back();
          widget.newRequestController?.eventId.value = widget.eventData!.sId!;
          widget.newRequestController
              ?.hitGetActionRequiredDetailApi(widget.eventData?.sId ?? "");
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  parseDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return null; // Return null if the input is null or empty
    }

    try {
      return DateTime.parse(dateTimeString);
    } catch (e) {
      // Handle parsing errors, e.g., log the error or return null
      log('Error parsing date: $e');
      return null;
    }
  }

  /// Helper method to compare two ClientDetails objects
  /// Returns true if they are different, false if they are the same
  bool _areClientDetailsDifferent(
      ClientDetails? selectedClientDetails, ClientDetails? eventClientDetails) {
    // If both are null, they are the same
    if (selectedClientDetails == null && eventClientDetails == null) {
      return false;
    }

    // If one is null and the other is not, they are different
    if (selectedClientDetails == null || eventClientDetails == null) {
      return true;
    }

    // Convert both to JSON strings and compare
    final selectedJson = jsonEncode(selectedClientDetails.toJson());
    final eventJson = jsonEncode(eventClientDetails.toJson());

    return selectedJson != eventJson;
  }
}
