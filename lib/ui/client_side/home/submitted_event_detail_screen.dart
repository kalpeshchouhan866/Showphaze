import 'dart:developer';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/content_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/network/model/session_positions_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/client_side/home/controller/client_config_controller.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_message_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/utils/get_state_short_name.dart';
import 'package:showphaze/widgets/common_event_name_venue_widget.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/notes_icon_widget.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';
import '../../../../widgets/colors.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/custom_storke_btn.dart';
import '../../../../widgets/custom_text_field.dart';
import '../../../network/model/admin_model/admin_user.dart';
import '../../../network/model/event_logs_model.dart';
import 'package:dio/dio.dart' as Dio;
import 'package:showphaze/widgets/custom_background_container.dart';

import '../../admin/widget/admin_client_detail_widget.dart';
import '../../admin/widget/custom_alert_dialog.dart';
import '../genearte_po/po_generate_screen.dart';

class SubmittedEventDetailScreen extends StatefulWidget {
  const SubmittedEventDetailScreen({super.key});

  @override
  State<SubmittedEventDetailScreen> createState() =>
      _SubmittedEventDetailScreenState();
}

class _SubmittedEventDetailScreenState extends State<SubmittedEventDetailScreen>
    with TickerProviderStateMixin {
  late TabController tabController, tabController1;
  final submittedEventsController = Get.put(SubmittedEventsController());
  final clientConfigController = Get.put(ClientConfigController());

  final onboardingController = Get.put(OnboardingController());

  final notesController = Get.find<NotesController>();
  final notesMessageController = Get.put(NotesMessageController());

  final sessionNameController = TextEditingController();
  final sessionStartDateController = TextEditingController();
  final sessionEndDateController = TextEditingController();
  final sessionPointOfContact = TextEditingController();
  final poNumberController = TextEditingController();
  final sessionContactPhoneController = TextEditingController();
  final sessionCheckInLocation = TextEditingController();
  final address1Controller = TextEditingController();
  final address2Controller = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final zipCodeController = TextEditingController();

  final sessionNameEditController = TextEditingController();
  final sessionStartDateEditController = TextEditingController();
  final sessionEndDateEditController = TextEditingController();
  final sessionPointOfContactEditController = TextEditingController();
  final sessionContactPhoneEditController = TextEditingController();
  final sessionCheckInLocationEditController = TextEditingController();
  final address1EditController = TextEditingController();
  final address2EditController = TextEditingController();
  final cityEditController = TextEditingController();
  final stateEditController = TextEditingController();
  final zipCodeEditController = TextEditingController();
  final FocusNode sessionNameFocusNode = FocusNode();
  final buildYourEventController = Get.put(BuildYourEventController());
  String roomId = "";

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });

    tabController1 = TabController(length: 2, vsync: this);
    tabController1.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });

    hitApiList();
    super.initState();
  }

  hitApiList() async {
    await clientConfigController.hitGetSessionsApi(
        eventIds: submittedEventsController.eventId.value);

    Future.wait<void>([
      submittedEventsController.hitGetNewRequestDetailApi(),
      // submittedEventsController.hitGetSessionsApi(),

      // submittedEventsController.hitGetEventLogsApi();
      // notesController.hitGetAssignedUsersOfEventApi(
      //     eventId: submittedEventsController.eventId.value ?? ""),
      // notesController.getOneOnOneRooms(
      //   eventId: submittedEventsController.eventId.value ?? "",
      // ),
      // submittedEventsController.hitGetActionRequiredEventLogsApi(),
    ]).then((value) {
      if (mounted) {
        // notesMessageController.joinNotesRoom(
        //     [roomId], submittedEventsController.eventId.value ?? "");
        setState(() {});
      }
    }).catchError((error) {
      log("Error $error");
    });
  }

  @override
  void dispose() {
    buildYourEventController.sessionPointOfContactList.clear();
    onboardingController.updateUserProfile();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: CustomBackgroundContainer(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 2.h,
              ),
              Obx(() {
                NewRequestDetailModel model =
                    submittedEventsController.newRequestDetailModel.value;
                return submittedEventsController.isLoading.value
                    ? CustomWidgets.showScreenLoader()
                    : Expanded(
                        child: Column(
                          children: [
                            Container(
                              height: 5.5.h,
                              decoration: BoxDecoration(
                                  border:
                                      Border.all(color: pinkColor, width: 2),
                                  borderRadius: BorderRadius.circular(5)),
                              child: TabBar(
                                  indicatorSize: TabBarIndicatorSize.tab,
                                  labelStyle: TextStyle(
                                      fontSize: isTab() ? 8.sp : 12.sp,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: "Kanit"),
                                  dividerColor: Colors.transparent,
                                  indicator: const BoxDecoration(
                                    color: pinkColor,
                                  ),
                                  labelColor: whiteColor,
                                  unselectedLabelColor: whiteColor,
                                  controller: tabController,
                                  tabs: const [
                                    Tab(
                                      text: 'Event Information',
                                    ),
                                    Tab(
                                      text: 'Resources',
                                    ),
                                    // Tab(
                                    //   text: 'Event logs',
                                    // ),
                                  ]),
                            ),
                            SizedBox(
                              height: 2.h,
                            ),
                            Expanded(
                                child: TabBarView(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    controller: tabController,
                                    children: [
                                  RefreshIndicator(
                                    backgroundColor: pinkColor,
                                    color: whiteColor,
                                    onRefresh: () async {
                                      submittedEventsController
                                          .hitGetNewRequestDetailApi();
                                      submittedEventsController
                                          .hitGetSessionsApi();
                                    },
                                    child: SingleChildScrollView(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const CustomText(
                                                text: "Event Information",
                                                textColor: whiteColor,
                                                textSize: 15,
                                              ),
                                              // Container(
                                              //   alignment: Alignment.topRight,
                                              //   padding:
                                              //       EdgeInsets.only(right: 2.w),
                                              //   child: InkWell(
                                              //     onTap: () {
                                              //       String roomId = notesController
                                              //               .notesList
                                              //               .where((note) =>
                                              //                   note.eventId ==
                                              //                   submittedEventsController
                                              //                       .eventId
                                              //                       .value)
                                              //               .firstOrNull
                                              //               ?.chatId ??
                                              //           "";
                                              //       Get.toNamed(
                                              //           Routes
                                              //               .notesOneToOneScreen,
                                              //           arguments: {
                                              //             "eventId":
                                              //                 submittedEventsController
                                              //                     .eventId
                                              //                     .value,
                                              //             "roomId": roomId,
                                              //             "timeZone": model
                                              //                     .eventData
                                              //                     ?.eventTimeZone ??
                                              //                 "",
                                              //             "controller":
                                              //                 notesController,
                                              //             "notesMessageController":
                                              //                 notesMessageController,
                                              //           });
                                              //     },
                                              //     child: Image(
                                              //         image: const AssetImage(
                                              //             "assets/images/ic_notes.png"),
                                              //         height: isTab()
                                              //             ? 4.5.h
                                              //             : 3.5.h),
                                              //   ),
                                              // ),
                                              Container(
                                                alignment: Alignment.topRight,
                                                padding:
                                                    EdgeInsets.only(right: 2.w),
                                                child: InkWell(
                                                  onTap: () {
                                                    String roomId = notesController
                                                            .notesList
                                                            .where((note) =>
                                                                note.eventId ==
                                                                submittedEventsController
                                                                    .eventId
                                                                    .value)
                                                            .firstOrNull
                                                            ?.chatId ??
                                                        "";
                                                    Get.toNamed(
                                                        Routes
                                                            .notesOneToOneScreen,
                                                        arguments: {
                                                          "eventId":
                                                              submittedEventsController
                                                                  .eventId
                                                                  .value,
                                                          "roomId": roomId,
                                                          "timeZone": model
                                                                  .eventData
                                                                  ?.eventTimeZone ??
                                                              "",
                                                          "controller":
                                                              notesController,
                                                          "notesMessageController":
                                                              notesMessageController,
                                                        });
                                                  },
                                                  child: Stack(
                                                    clipBehavior: Clip.none,
                                                    children: [
                                                      Image(
                                                          image: const AssetImage(
                                                              "assets/images/ic_notes.png"),
                                                          height: isTab()
                                                              ? 4.5.h
                                                              : 3.5.h),
                                                      // @ sign at top for assigned events
                                                      Obx(
                                                        () => (notesController
                                                                        ?.getAssigneeNotesCountByEventId(
                                                                            submittedEventsController.eventId.value ??
                                                                                "")
                                                                        .value ??
                                                                    0) >
                                                                0
                                                            ? const NotesMentionWidget()
                                                            : const SizedBox
                                                                .shrink(),
                                                      ),
                                                      // Unread count at bottom
                                                      Obx(
                                                        () => (notesController
                                                                        ?.getUnreadNotesCountByEventId(submittedEventsController
                                                                            .eventId
                                                                            .value)
                                                                        .value ??
                                                                    0) >
                                                                0
                                                            ? Positioned(
                                                                right: -5,
                                                                top: -5,
                                                                child:
                                                                    Container(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          4),
                                                                  decoration:
                                                                      const BoxDecoration(
                                                                    color:
                                                                        pinkColor,
                                                                    shape: BoxShape
                                                                        .circle,
                                                                  ),
                                                                  constraints:
                                                                      const BoxConstraints(
                                                                    minWidth:
                                                                        20,
                                                                    minHeight:
                                                                        20,
                                                                  ),
                                                                  child: Text(
                                                                    (notesController?.getUnreadNotesCountByEventId(submittedEventsController.eventId.value).value ??
                                                                                0) <
                                                                            100
                                                                        ? (notesController?.getUnreadNotesCountByEventId(submittedEventsController.eventId.value).value ??
                                                                                0)
                                                                            .toString()
                                                                        : "99+",
                                                                    style:
                                                                        const TextStyle(
                                                                      color: Colors
                                                                          .white,
                                                                      fontSize:
                                                                          12,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold,
                                                                    ),
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                  ),
                                                                ),
                                                              )
                                                            : const SizedBox
                                                                .shrink(),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: 1.h,
                                          ),
                                          Container(
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: pinkColor),
                                                borderRadius:
                                                    BorderRadius.circular(5)),
                                            padding: const EdgeInsets.all(15),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                CommonEventNameVenueWidget(
                                                    eventName: model.eventData
                                                            ?.eventName ??
                                                        "",
                                                    eventVenue: model.eventData
                                                            ?.eventVenue ??
                                                        ""),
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
                                                    model.eventData?.eventVenue,
                                                    model.eventData
                                                        ?.venueAddressLine1,
                                                    model.eventData
                                                        ?.venueAddressLine2,
                                                    model.eventData?.venueCity,
                                                    model.eventData?.venueState,
                                                    model
                                                        .eventData?.venueZipCode
                                                  ]
                                                      .where((part) =>
                                                          part != null &&
                                                          part
                                                              .trim()
                                                              .isNotEmpty)
                                                      .join(', '),
                                                  textColor: whiteColor,
                                                  textSize: 12,
                                                ),
                                                SizedBox(
                                                  height: 0.5.h,
                                                ),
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
                                                          text: "Start: ",
                                                          textColor: pinkColor,
                                                          textSize: 11,
                                                        ),
                                                        Expanded(
                                                          child: CustomText(
                                                            text: CustomWidgets
                                                                .formattedStringDateTimeWithFormatIOS(
                                                              model.eventData
                                                                      ?.eventStart ??
                                                                  "",
                                                              "E MM/dd/yyyy",
                                                            ),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 12,
                                                          ),
                                                        ),
                                                      ],
                                                    )),
                                                    Expanded(
                                                        child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment.end,
                                                      children: [
                                                        const Expanded(
                                                          child: CustomText(
                                                            text: "Ends: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 11,
                                                          ),
                                                        ),
                                                        CustomText(
                                                          text: CustomWidgets
                                                              .formattedStringDateTimeWithFormatIOS(
                                                            model.eventData
                                                                    ?.eventEnd ??
                                                                "",
                                                            "E MM/dd/yyyy",
                                                          ),
                                                          textColor: whiteColor,
                                                          textSize: 12,
                                                        ),
                                                        // Row(
                                                        //   children: [
                                                        //     InkWell(
                                                        //       onTap: () {
                                                        //         _showEditDialog();
                                                        //       },
                                                        //       child: Image(
                                                        //         image: AssetImage(
                                                        //             "assets/images/ic_edit_admin.png"),
                                                        //         height: 4.25.h,
                                                        //       ),
                                                        //     ),
                                                        //     SizedBox(
                                                        //       width: 4.w,
                                                        //     ),
                                                        //     InkWell(
                                                        //       onTap: () {
                                                        //         _showDialog();
                                                        //       },
                                                        //       child: Image(
                                                        //         image: AssetImage(
                                                        //             "assets/images/ic_delete_admin.png"),
                                                        //         height: 4.2.h,
                                                        //       ),
                                                        //     ),
                                                        //   ],
                                                        // ),
                                                      ],
                                                    ))
                                                  ],
                                                ),
                                                Divider(
                                                  color: pinkColor,
                                                  height: 2.h,
                                                ),
                                                if (model.contactInformationData
                                                            ?.clientDetails !=
                                                        null ||
                                                    model.client != null ||
                                                    (model.secClientData
                                                            ?.isNotEmpty ??
                                                        false))
                                                  AdminClientDetailWidget(
                                                    clientDetails: model
                                                            .client
                                                            ?.businessProfileId
                                                            ?.clientDetails ??
                                                        ClientDetails(),
                                                    clients: [
                                                      if (model.client != null)
                                                        model.client,
                                                      ...(model.secClientData ??
                                                          []),
                                                    ],
                                                  ),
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
                                          // Obx(() {
                                          //   return submittedEventsController
                                          //               .sessionIndex.value ==
                                          //           1
                                          //       ? Column(
                                          //           children: [
                                          //             Container(
                                          //               width: double.infinity,
                                          //               padding: const EdgeInsets.all(15),
                                          //               decoration: BoxDecoration(
                                          //                   border: Border.all(
                                          //                       color: const Color(
                                          //                           0xffD175B6)),
                                          //                   borderRadius:
                                          //                       BorderRadius.circular(5)),
                                          //               child: Column(
                                          //                 crossAxisAlignment:
                                          //                     CrossAxisAlignment.start,
                                          //                 children: [
                                          //                   SizedBox(
                                          //                     height: 0.5.h,
                                          //                   ),
                                          //                   Stack(
                                          //                     children: [
                                          //                       Center(
                                          //                         child: CustomText(
                                          //                           text: "Sessions",
                                          //                           fontWeight:
                                          //                               FontWeight.w400,
                                          //                           textAlign:
                                          //                               TextAlign.center,
                                          //                           textColor: whiteColor,
                                          //                           textSize: 14,
                                          //                         ),
                                          //                       ),
                                          //                       InkWell(
                                          //                         onTap: () {
                                          //                           submittedEventsController
                                          //                               .sessionIndex
                                          //                               .value = 0;
                                          //                         },
                                          //                         child: Image(
                                          //                           image: const AssetImage(
                                          //                               "assets/images/ic_back.png"),
                                          //                           height: 4.h,
                                          //                         ),
                                          //                       ),
                                          //                     ],
                                          //                   ),
                                          //                   SizedBox(
                                          //                     height: 1.5.h,
                                          //                   ),
                                          //                   ListView.builder(
                                          //                       shrinkWrap: true,
                                          //                       physics:
                                          //                           const NeverScrollableScrollPhysics(),
                                          //                       itemCount: 3,
                                          //                       itemBuilder:
                                          //                           (context, index) {
                                          //                         return Container(
                                          //                           width:
                                          //                               double.infinity,
                                          //                           padding:
                                          //                               const EdgeInsets
                                          //                                   .all(15),
                                          //                           margin:
                                          //                               const EdgeInsets
                                          //                                   .only(
                                          //                                   bottom: 15),
                                          //                           decoration: BoxDecoration(
                                          //                               border: Border.all(
                                          //                                   color:
                                          //                                       pinkColor),
                                          //                               borderRadius:
                                          //                                   BorderRadius
                                          //                                       .circular(
                                          //                                           5)),
                                          //                           child: Column(
                                          //                             crossAxisAlignment:
                                          //                                 CrossAxisAlignment
                                          //                                     .start,
                                          //                             children: [
                                          //                               Row(
                                          //                                 children: [
                                          //                                   CustomText(
                                          //                                     text:
                                          //                                         "Meeting Room 1",
                                          //                                     textColor:
                                          //                                         whiteColor,
                                          //                                     textSize:
                                          //                                         13,
                                          //                                   ),
                                          //                                   SizedBox(
                                          //                                     width: 2.w,
                                          //                                   ),
                                          //                                   Image(
                                          //                                     image: const AssetImage(
                                          //                                         "assets/images/ic_star.png"),
                                          //                                     height: 2.h,
                                          //                                   ),
                                          //                                   SizedBox(
                                          //                                     width: 2.w,
                                          //                                   ),
                                          //                                   CustomText(
                                          //                                     text:
                                          //                                         "12 Positions",
                                          //                                     textColor:
                                          //                                         pinkColor,
                                          //                                     fontWeight:
                                          //                                         FontWeight
                                          //                                             .w300,
                                          //                                     textSize:
                                          //                                         12,
                                          //                                   ),
                                          //                                 ],
                                          //                               ),
                                          //                               SizedBox(
                                          //                                 height: 1.h,
                                          //                               ),
                                          //                               CustomText(
                                          //                                 text:
                                          //                                     "Start from 12 Jan, 2023 - Ends at 15 Jan, 2023",
                                          //                                 textColor:
                                          //                                     whiteColor,
                                          //                                 fontWeight:
                                          //                                     FontWeight
                                          //                                         .w300,
                                          //                                 textSize: 10,
                                          //                               ),
                                          //                               SizedBox(
                                          //                                 height: 1.5.h,
                                          //                               ),
                                          //                               Row(
                                          //                                 children: [
                                          //                                   Image(
                                          //                                     image: const AssetImage(
                                          //                                         "assets/images/ic_edit_admin.png"),
                                          //                                     height:
                                          //                                         4.25.h,
                                          //                                   ),
                                          //                                   SizedBox(
                                          //                                     width: 4.w,
                                          //                                   ),
                                          //                                   Image(
                                          //                                     image: const AssetImage(
                                          //                                         "assets/images/ic_delete_admin.png"),
                                          //                                     height:
                                          //                                         4.2.h,
                                          //                                   ),
                                          //                                 ],
                                          //                               ),
                                          //                             ],
                                          //                           ),
                                          //                         );
                                          //                       }),
                                          //                   SizedBox(
                                          //                     height: 1.5.h,
                                          //                   ),
                                          //                   Center(
                                          //                     child: SizedBox(
                                          //                       width: 50.w,
                                          //                       child: CustomButton(
                                          //                         onTap: () {
                                          //                           submittedEventsController
                                          //                               .sessionIndex
                                          //                               .value = 2;
                                          //                         },
                                          //                         color: pinkColor,
                                          //                         title:
                                          //                             'Add New Session',
                                          //                         textColor: whiteColor,
                                          //                       ),
                                          //                     ),
                                          //                   ),
                                          //                 ],
                                          //               ),
                                          //             ),
                                          //             SizedBox(
                                          //               height: 4.h,
                                          //             ),
                                          //           ],
                                          //         )
                                          //       : submittedEventsController
                                          //                   .sessionIndex.value ==
                                          //               3
                                          //           ? Column(
                                          //               children: [
                                          //                 Container(
                                          //                   width: double.infinity,
                                          //                   padding:
                                          //                       const EdgeInsets.all(15),
                                          //                   decoration: BoxDecoration(
                                          //                       border: Border.all(
                                          //                           color: const Color(
                                          //                               0xffD175B6)),
                                          //                       borderRadius:
                                          //                           BorderRadius.circular(
                                          //                               5)),
                                          //                   child: Column(
                                          //                     crossAxisAlignment:
                                          //                         CrossAxisAlignment
                                          //                             .start,
                                          //                     children: [
                                          //                       SizedBox(
                                          //                         height: 0.5.h,
                                          //                       ),
                                          //                       Stack(
                                          //                         children: [
                                          //                           Row(
                                          //                             mainAxisAlignment:
                                          //                                 MainAxisAlignment
                                          //                                     .center,
                                          //                             children: [
                                          //                               Center(
                                          //                                 child:
                                          //                                     CustomText(
                                          //                                   text:
                                          //                                       "Sessions Name",
                                          //                                   fontWeight:
                                          //                                       FontWeight
                                          //                                           .w400,
                                          //                                   textAlign:
                                          //                                       TextAlign
                                          //                                           .center,
                                          //                                   textColor:
                                          //                                       whiteColor,
                                          //                                   textSize: 14,
                                          //                                 ),
                                          //                               ),
                                          //                             ],
                                          //                           ),
                                          //                           InkWell(
                                          //                             onTap: () {
                                          //                               submittedEventsController
                                          //                                   .sessionIndex
                                          //                                   .value = 2;
                                          //                             },
                                          //                             child: Image(
                                          //                               image: const AssetImage(
                                          //                                   "assets/images/ic_back.png"),
                                          //                               height: 4.h,
                                          //                             ),
                                          //                           ),
                                          //                         ],
                                          //                       ),
                                          //                       SizedBox(
                                          //                         height: 1.5.h,
                                          //                       ),
                                          //                       CustomText(
                                          //                         text: "Positions",
                                          //                         fontWeight:
                                          //                             FontWeight.w400,
                                          //                         textAlign:
                                          //                             TextAlign.center,
                                          //                         textColor: whiteColor,
                                          //                         textSize: 14,
                                          //                       ),
                                          //                       SizedBox(
                                          //                         height: 0.5.h,
                                          //                       ),
                                          //                       ListView.builder(
                                          //                           physics:
                                          //                               const NeverScrollableScrollPhysics(),
                                          //                           shrinkWrap: true,
                                          //                           itemCount: 3,
                                          //                           itemBuilder:
                                          //                               (context, index) {
                                          //                             return Container(
                                          //                               width: double
                                          //                                   .infinity,
                                          //                               padding:
                                          //                                   const EdgeInsets
                                          //                                       .all(10),
                                          //                               margin:
                                          //                                   const EdgeInsets
                                          //                                       .only(
                                          //                                       bottom:
                                          //                                           8),
                                          //                               decoration: BoxDecoration(
                                          //                                   border: Border
                                          //                                       .all(
                                          //                                           color:
                                          //                                               whiteColor),
                                          //                                   borderRadius:
                                          //                                       BorderRadius
                                          //                                           .circular(
                                          //                                               5)),
                                          //                               child: Column(
                                          //                                 children: [
                                          //                                   Row(
                                          //                                     children: [
                                          //                                       Expanded(
                                          //                                           child:
                                          //                                               Column(
                                          //                                         crossAxisAlignment:
                                          //                                             CrossAxisAlignment.start,
                                          //                                         children: [
                                          //                                           CustomText(
                                          //                                             text:
                                          //                                                 "Position Name",
                                          //                                             textColor:
                                          //                                                 whiteColor,
                                          //                                             textSize:
                                          //                                                 10,
                                          //                                           ),
                                          //                                           CustomText(
                                          //                                             text:
                                          //                                                 "Jan 14, 2024 12:00 pm - 2:30 pm",
                                          //                                             textColor:
                                          //                                                 whiteColor,
                                          //                                             textSize:
                                          //                                                 8,
                                          //                                           )
                                          //                                         ],
                                          //                                       )),
                                          //                                       Expanded(
                                          //                                           child:
                                          //                                               Row(
                                          //                                         mainAxisAlignment:
                                          //                                             MainAxisAlignment.end,
                                          //                                         children: [
                                          //                                           Column(
                                          //                                             children: [
                                          //                                               Row(
                                          //                                                 children: [
                                          //                                                   CustomText(
                                          //                                                     text: "Info: ",
                                          //                                                     textColor: whiteColor.withAlpha(90),
                                          //                                                     textSize: 8,
                                          //                                                   ),
                                          //                                                   CustomText(
                                          //                                                     text: "LP default",
                                          //                                                     textColor: whiteColor,
                                          //                                                     textSize: 8,
                                          //                                                   )
                                          //                                                 ],
                                          //                                               ),
                                          //                                               Row(
                                          //                                                 children: [
                                          //                                                   CustomText(
                                          //                                                     text: "Quantity: ",
                                          //                                                     textColor: whiteColor.withAlpha(90),
                                          //                                                     textSize: 8,
                                          //                                                   ),
                                          //                                                   CustomText(
                                          //                                                     text: "20 Seats",
                                          //                                                     textColor: whiteColor,
                                          //                                                     textSize: 8,
                                          //                                                   )
                                          //                                                 ],
                                          //                                               ),
                                          //                                             ],
                                          //                                           ),
                                          //                                           SizedBox(
                                          //                                             width:
                                          //                                                 2.w,
                                          //                                           ),
                                          //                                           Image(
                                          //                                             image:
                                          //                                                 const AssetImage('assets/images/ic_arrow_down.png'),
                                          //                                             height:
                                          //                                                 3.h,
                                          //                                           )
                                          //                                         ],
                                          //                                       )),
                                          //                                     ],
                                          //                                   ),
                                          //                                   index != 0
                                          //                                       ? Container()
                                          //                                       : Column(
                                          //                                           children: [
                                          //                                             Divider(
                                          //                                               color: pinkColor,
                                          //                                               height: 2.h,
                                          //                                             ),
                                          //                                             Row(
                                          //                                               children: [
                                          //                                                 Expanded(
                                          //                                                   child: Row(
                                          //                                                     children: [
                                          //                                                       CustomText(
                                          //                                                         text: "Date Start: ",
                                          //                                                         textColor: pinkColor,
                                          //                                                         textSize: 10,
                                          //                                                         fontWeight: FontWeight.w400,
                                          //                                                       ),
                                          //                                                       CustomText(
                                          //                                                         text: "Jan 14, 2024",
                                          //                                                         textColor: whiteColor,
                                          //                                                         textSize: 10,
                                          //                                                         fontWeight: FontWeight.w400,
                                          //                                                       ),
                                          //                                                     ],
                                          //                                                   ),
                                          //                                                 ),
                                          //                                                 Expanded(
                                          //                                                   child: Row(
                                          //                                                     mainAxisAlignment: MainAxisAlignment.end,
                                          //                                                     children: [
                                          //                                                       Image(
                                          //                                                         image: const AssetImage("assets/images/ic_edit_admin.png"),
                                          //                                                         height: 3.h,
                                          //                                                       ),
                                          //                                                       SizedBox(
                                          //                                                         width: 2.w,
                                          //                                                       ),
                                          //                                                       Image(
                                          //                                                         image: const AssetImage("assets/images/ic_delete_admin.png"),
                                          //                                                         height: 3.h,
                                          //                                                       ),
                                          //                                                     ],
                                          //                                                   ),
                                          //                                                 ),
                                          //                                               ],
                                          //                                             ),
                                          //                                             Divider(
                                          //                                               color: pinkColor,
                                          //                                               height: 2.h,
                                          //                                             ),
                                          //                                             Row(
                                          //                                               children: [
                                          //                                                 Expanded(
                                          //                                                   child: Row(
                                          //                                                     children: [
                                          //                                                       CustomText(
                                          //                                                         text: "Time In: ",
                                          //                                                         textColor: pinkColor,
                                          //                                                         textSize: 10,
                                          //                                                         fontWeight: FontWeight.w400,
                                          //                                                       ),
                                          //                                                       CustomText(
                                          //                                                         text: "12:00 PM",
                                          //                                                         textColor: whiteColor,
                                          //                                                         textSize: 10,
                                          //                                                         fontWeight: FontWeight.w400,
                                          //                                                       ),
                                          //                                                     ],
                                          //                                                   ),
                                          //                                                 ),
                                          //                                                 Expanded(
                                          //                                                   child: Row(
                                          //                                                     children: [
                                          //                                                       CustomText(
                                          //                                                         text: "Time Out: ",
                                          //                                                         textColor: pinkColor,
                                          //                                                         textSize: 10,
                                          //                                                         fontWeight: FontWeight.w400,
                                          //                                                       ),
                                          //                                                       CustomText(
                                          //                                                         text: "12:00 PM",
                                          //                                                         textColor: whiteColor,
                                          //                                                         textSize: 10,
                                          //                                                         fontWeight: FontWeight.w400,
                                          //                                                       ),
                                          //                                                     ],
                                          //                                                   ),
                                          //                                                 ),
                                          //                                               ],
                                          //                                             ),
                                          //                                             Divider(
                                          //                                               color: pinkColor,
                                          //                                               height: 2.h,
                                          //                                             ),
                                          //                                             Row(
                                          //                                               children: [
                                          //                                                 Expanded(
                                          //                                                   child: Row(
                                          //                                                     children: [
                                          //                                                       CustomText(
                                          //                                                         text: "Complexity: ",
                                          //                                                         textColor: pinkColor,
                                          //                                                         textSize: 10,
                                          //                                                         fontWeight: FontWeight.w400,
                                          //                                                       ),
                                          //                                                       CustomText(
                                          //                                                         text: "Medium",
                                          //                                                         textColor: whiteColor,
                                          //                                                         textSize: 10,
                                          //                                                         fontWeight: FontWeight.w400,
                                          //                                                       ),
                                          //                                                     ],
                                          //                                                   ),
                                          //                                                 ),
                                          //                                                 Expanded(
                                          //                                                   child: Row(
                                          //                                                     children: [
                                          //                                                       CustomText(
                                          //                                                         text: "Attire: ",
                                          //                                                         textColor: pinkColor,
                                          //                                                         textSize: 10,
                                          //                                                         fontWeight: FontWeight.w400,
                                          //                                                       ),
                                          //                                                       CustomText(
                                          //                                                         text: "Black",
                                          //                                                         textColor: whiteColor,
                                          //                                                         textSize: 10,
                                          //                                                         fontWeight: FontWeight.w400,
                                          //                                                       ),
                                          //                                                     ],
                                          //                                                   ),
                                          //                                                 ),
                                          //                                               ],
                                          //                                             ),
                                          //                                             Divider(
                                          //                                               color: pinkColor,
                                          //                                               height: 2.h,
                                          //                                             ),
                                          //                                             Row(
                                          //                                               children: [
                                          //                                                 CustomText(
                                          //                                                   text: "Info: ",
                                          //                                                   textColor: pinkColor,
                                          //                                                   textSize: 10,
                                          //                                                   fontWeight: FontWeight.w400,
                                          //                                                 ),
                                          //                                                 CustomText(
                                          //                                                   text: "Launch Provided",
                                          //                                                   textColor: whiteColor,
                                          //                                                   textSize: 10,
                                          //                                                   fontWeight: FontWeight.w400,
                                          //                                                 ),
                                          //                                               ],
                                          //                                             ),
                                          //                                             Divider(
                                          //                                               color: pinkColor,
                                          //                                               height: 2.h,
                                          //                                             ),
                                          //                                             Row(
                                          //                                               crossAxisAlignment: CrossAxisAlignment.start,
                                          //                                               children: [
                                          //                                                 CustomText(
                                          //                                                   text: "Comment: ",
                                          //                                                   textColor: pinkColor,
                                          //                                                   textSize: 10,
                                          //                                                   fontWeight: FontWeight.w400,
                                          //                                                 ),
                                          //                                                 Expanded(
                                          //                                                   child: CustomText(
                                          //                                                     text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus sed libero sit amet urna hendrerit sollicitudin.",
                                          //                                                     textColor: whiteColor,
                                          //                                                     textSize: 10,
                                          //                                                     fontWeight: FontWeight.w400,
                                          //                                                   ),
                                          //                                                 ),
                                          //                                               ],
                                          //                                             ),
                                          //                                           ],
                                          //                                         )
                                          //                                 ],
                                          //                               ),
                                          //                             );
                                          //                           })
                                          //                     ],
                                          //                   ),
                                          //                 ),
                                          //                 SizedBox(
                                          //                   height: 3.h,
                                          //                 ),
                                          //               ],
                                          //             )
                                          //           : Container();
                                          // }),
                                          InkWell(
                                            onTap: () {},
                                            child: Container(
                                                width: double.infinity,
                                                decoration: BoxDecoration(
                                                    border: Border.all(
                                                        color: pinkColor),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            5)),
                                                padding:
                                                    const EdgeInsets.all(15),
                                                child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          const CustomText(
                                                            text: "First Name:",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 11,
                                                          ),
                                                          SizedBox(
                                                            width: 1.w,
                                                          ),
                                                          Expanded(
                                                            child: CustomText(
                                                              text: model
                                                                      .contactInformationData
                                                                      ?.firstName ??
                                                                  "",
                                                              textColor:
                                                                  whiteColor,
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
                                                            text: "Last Name:",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 11,
                                                          ),
                                                          SizedBox(
                                                            width: 1.w,
                                                          ),
                                                          Expanded(
                                                            child: CustomText(
                                                              text: model
                                                                      .contactInformationData
                                                                      ?.lastName ??
                                                                  "",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 12,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      SizedBox(
                                                        height: 1.h,
                                                      ),
                                                      Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Expanded(
                                                              child: Row(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              const CustomText(
                                                                text: "Phone: ",
                                                                textColor:
                                                                    pinkColor,
                                                                textSize: 11,
                                                              ),
                                                              CustomText(
                                                                text: model
                                                                        .contactInformationData
                                                                        ?.mobile ??
                                                                    "",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 12,
                                                              ),
                                                            ],
                                                          )),
                                                          Expanded(
                                                              child: Row(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .start,
                                                            children: [
                                                              const CustomText(
                                                                text: "Email: ",
                                                                textColor:
                                                                    pinkColor,
                                                                textSize: 11,
                                                              ),
                                                              Expanded(
                                                                child:
                                                                    CustomText(
                                                                  text: model
                                                                          .contactInformationData
                                                                          ?.email ??
                                                                      "",
                                                                  textColor:
                                                                      whiteColor,
                                                                  textSize: 12,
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
                                                        text: "Company Name: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                      ),
                                                      CustomText(
                                                        text: model
                                                                .contactInformationData
                                                                ?.company ??
                                                            "",
                                                        textColor: whiteColor,
                                                        textSize: 12,
                                                      ),
                                                    ])),
                                          ),
                                          SizedBox(
                                            height: 2.h,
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
                                                  submittedEventsController
                                                      .isSameAddressAsEvent(
                                                          true);
                                                  _showAddSessionDialog(
                                                      model.eventData
                                                          ?.eventStart,
                                                      model
                                                          .eventData?.eventEnd);
                                                },
                                                child: Container(
                                                  height: 5.h,
                                                  width: 5.h,
                                                  margin: const EdgeInsets.only(
                                                      bottom: 5),
                                                  decoration: BoxDecoration(
                                                    gradient:
                                                        const LinearGradient(
                                                            colors: [
                                                              Color(0xFFFF00FF),
                                                              Color(0xFF8F00FF),
                                                            ],
                                                            begin:
                                                                FractionalOffset(
                                                                    0.0, 0.0),
                                                            end:
                                                                FractionalOffset(
                                                                    1.0, 0.0),
                                                            stops: [0.0, 1.0],
                                                            tileMode:
                                                                TileMode.clamp),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            5),
                                                    border: Border.all(
                                                        color: whiteColor),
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
                                            height: 1.h,
                                          ),
                                          ListView.builder(
                                              shrinkWrap: true,
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              itemCount: clientConfigController
                                                  .sessionsList.length,
                                              itemBuilder: (context, index) {
                                                SessionPositionsNewModel?
                                                    sessionModel =
                                                    clientConfigController
                                                        .sessionsList[index];

                                                return InkWell(
                                                  onTap: () {
                                                    submittedEventsController
                                                            .sessionId.value =
                                                        sessionModel.sId ?? "";
                                                    Get.toNamed(
                                                      Routes
                                                          .clientSessionInfoScreen,
                                                      arguments: {
                                                        'startDate':
                                                            sessionModel
                                                                .sessionStart,
                                                        'endDate': sessionModel
                                                            .sessionEnd,
                                                        "number": 2,
                                                        "sessionId":
                                                            sessionModel.sId,
                                                        "eventId":
                                                            sessionModel.eventId
                                                      }, // Sending DateTime range
                                                    );
                                                  },
                                                  child: /*Obx(() {*/
                                                      //bool isSelected = submittedEventsController.currentSessionIndex.value == index;
                                                      /*return*/ Container(
                                                    width: double.infinity,
                                                    padding:
                                                        const EdgeInsets.all(
                                                            15),
                                                    margin:
                                                        const EdgeInsets.only(
                                                            bottom: 15),
                                                    decoration: BoxDecoration(
                                                        color: /*isSelected ? pinkColor :*/
                                                            Colors.transparent,
                                                        border: Border.all(
                                                            color: pinkColor),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5)),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Expanded(
                                                              child: CustomText(
                                                                text: sessionModel
                                                                        .sessionName ??
                                                                    "",
                                                                textColor:
                                                                    whiteColor,
                                                                // overflow:
                                                                //     TextOverflow
                                                                //         .ellipsis,
                                                                textSize: 13,
                                                              ),
                                                            ),
                                                            Row(
                                                              children: [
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
                                                                      "${sessionModel.totalPositionsCountWithoutBackup} Positions - ${sessionModel.shiftCountWithoutBackup} Shifts",
                                                                  textColor: /*isSelected ? whiteColor :*/
                                                                      pinkColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w300,
                                                                  textSize: 12,
                                                                )
                                                              ],
                                                            ),
                                                          ],
                                                        ),
                                                        SizedBox(
                                                          height: 1.h,
                                                        ),
                                                        CustomText(
                                                          text:
                                                              "Start from ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                                            sessionModel
                                                                    .sessionStart ??
                                                                "",
                                                            "E MM/dd/yyyy",
                                                          )} - Ends at ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                                            sessionModel
                                                                    .sessionEnd ??
                                                                "",
                                                            "E MM/dd/yyyy",
                                                          )}",
                                                          textColor: whiteColor,
                                                          fontWeight:
                                                              FontWeight.w300,
                                                          textSize: 10,
                                                        ),
                                                        SizedBox(
                                                          height: 1.5.h,
                                                        ),
                                                        Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Row(
                                                              children: [
                                                                InkWell(
                                                                  onTap: () {
                                                                    _showEditDialog(
                                                                        sessionModel,
                                                                        model
                                                                            .eventData
                                                                            ?.eventStart,
                                                                        model
                                                                            .eventData
                                                                            ?.eventEnd);
                                                                  },
                                                                  child: Image(
                                                                    image: const AssetImage(
                                                                        "assets/images/ic_edit_admin.png"),
                                                                    height:
                                                                        4.25.h,
                                                                  ),
                                                                ),
                                                                SizedBox(
                                                                  width: 4.w,
                                                                ),
                                                                InkWell(
                                                                  onTap: () {
                                                                    _showDialog(
                                                                        sessionModel,
                                                                        index);
                                                                  },
                                                                  child: Image(
                                                                    image: const AssetImage(
                                                                        "assets/images/ic_delete_admin.png"),
                                                                    height:
                                                                        4.2.h,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            const CustomText(
                                                              text:
                                                                  "View Details", //estimateController.totalEstimate.toStringAsFixed(2)
                                                              textColor:
                                                                  greenColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              underline: true,
                                                              textSize: 10,
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  /* }),*/
                                                );
                                              }),
                                          CustomButton(
                                            onTap: () {
                                              // Navigate to PO Generation Screen
                                              Get.to(() =>
                                                  const PoGenerationScreen());
                                            },
                                            color: pinkColor,
                                            title: "Generate PO",
                                          ),
                                          SizedBox(
                                            height: 2.h,
                                          ),
                                          /* submittedEventsController.specificPosition.isNotEmpty ? Row(
                                            children: [
                                              CustomText(
                                                text: "Positions",
                                                textColor: whiteColor,
                                                textSize: 15,
                                              ),
                                              const Spacer(),
                                              InkWell(
                                                onTap: () {
                                                  _addPositionDialog();
                                                },
                                                child: Container(
                                                  height: 5.h,
                                                  width: 5.h,
                                                  margin: const EdgeInsets.only(
                                                      bottom: 5),
                                                  decoration: BoxDecoration(
                                                    gradient:
                                                    const LinearGradient(
                                                        colors: [
                                                          Color(0xFFFF00FF),
                                                          Color(0xFF8F00FF),
                                                        ],
                                                        begin:
                                                        FractionalOffset(
                                                            0.0, 0.0),
                                                        end: FractionalOffset(
                                                            1.0, 0.0),
                                                        stops: [0.0, 1.0],
                                                        tileMode:
                                                        TileMode.clamp),
                                                    borderRadius:
                                                    BorderRadius.circular(5),
                                                    border: Border.all(
                                                        color: whiteColor),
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
                                          ) : const SizedBox.shrink(),
                                          SizedBox(
                                            height: 1.h,
                                          ),
                                          Obx(() {
                                    
                                            final session = submittedEventsController.specificPosition;
                                    
                                            if (session.isEmpty) {
                                              return Container(
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                    BorderRadius.circular(10),
                                                    border:
                                                    Border.all(color: pinkColor)),
                                                padding: const EdgeInsets.symmetric(
                                                    vertical: 5),
                                                child: const Center(child: Text('No Positions Found',style: TextStyle(
                                            color:
                                            Colors.white))));
                                            }
                                            return SingleChildScrollView(
                                              scrollDirection: Axis.horizontal,
                                              child: Container(
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                    BorderRadius.circular(10),
                                                    border:
                                                    Border.all(color: pinkColor)),
                                                padding: const EdgeInsets.symmetric(
                                                    vertical: 5),
                                                child: DataTable(
                                                  columns: const [
                                                    DataColumn(
                                                        label: Text('Position',
                                                            style: TextStyle(
                                                                color:
                                                                Colors.white))),
                                                    DataColumn(
                                                        label: Text('Date',
                                                            style: TextStyle(
                                                                color:
                                                                Colors.white))),
                                                    DataColumn(
                                                        label: Text('Time',
                                                            style: TextStyle(
                                                                color:
                                                                Colors.white))),
                                                    DataColumn(
                                                        label: Text('Info',
                                                            style: TextStyle(
                                                                color:
                                                                Colors.white))),
                                                    DataColumn(
                                                        label: Text('Quantity',
                                                            style: TextStyle(
                                                                color:
                                                                Colors.white))),
                                                    DataColumn(
                                                        label: Text('Action',
                                                            style: TextStyle(
                                                                color:
                                                                Colors.white))),
                                                  ],
                                                  rows:
                                                  submittedEventsController.specificPosition.asMap().entries.map((entry) {
                                                    final int index = entry.key;
                                                    final model = entry.value;
                                                    return DataRow(
                                                      cells: [
                                                        DataCell(Text(
                                                            model.startDate ??
                                                                "",
                                                            style: const TextStyle(
                                                                color: Colors
                                                                    .white))),
                                                        DataCell(Text(
                                                            model.timeIn !=
                                                                null
                                                                ? CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                                                model.timeIn ??
                                                                    "",
                                                                "hh:mm a")
                                                                : "-",
                                                            style: const TextStyle(color: whiteColor))),
                                                        DataCell(Text(
                                                            model.timeOut !=
                                                                null
                                                                ? CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                                                model.timeOut ??
                                                                    "",
                                                                "hh:mm a")
                                                                : "-",
                                                            style: const TextStyle(
                                                                color: Colors
                                                                    .white))),
                                                        DataCell(Text(
                                                            model.positionName ??
                                                                '-',
                                                            style: const TextStyle(
                                                                color: Colors
                                                                    .white))),
                                                        DataCell(Text(
                                                            "${model.quantity ?? 0}",
                                                            textAlign: TextAlign.center,
                                                            style: const TextStyle(
                                                                color: Colors
                                                                    .white)),),
                                                        DataCell(Row(
                                                          children: [
                                                            InkWell(
                                                              onTap: () {
                                                                _showUpdatePositionDialog(model, index);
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
                                                                _showDeletePositionDialog(model, index);
                                                              },
                                                              child: Image(
                                                                image: const AssetImage(
                                                                    "assets/images/ic_delete_admin.png"),
                                                                height: 4.2.h,
                                                              ),
                                                            ),
                                                          ],
                                                        )),
                                                      ],
                                                    );
                                                  })
                                                      .toList(),
                                                  headingRowColor:
                                                  MaterialStateProperty.all(
                                                      Colors.black),
                                                  dataRowColor:
                                                  MaterialStateProperty.all(
                                                      Colors.black),
                                                  headingRowHeight: 50.0,
                                                  dataRowHeight: 50.0,
                                                  border: TableBorder(
                                                      horizontalInside:
                                                      const BorderSide(
                                                          color: pinkColor),
                                                      borderRadius:
                                                      BorderRadius.circular(10)),
                                                  columnSpacing: 24.0,
                                                ),
                                              ),
                                            );
                                          }),
                                          SizedBox(
                                            height: 1.h,
                                          ),*/
                                        ],
                                      ),
                                    ),
                                  ),
                                  ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minHeight:
                                            MediaQuery.of(context).size.height,
                                      ),
                                      child: IntrinsicHeight(
                                          child: Column(children: [
                                        Container(
                                          height: 5.5.h,
                                          decoration: BoxDecoration(
                                              border: Border.all(
                                                  color: pinkColor, width: 2),
                                              borderRadius:
                                                  BorderRadius.circular(5)),
                                          child: TabBar(
                                              indicatorSize:
                                                  TabBarIndicatorSize.tab,
                                              labelStyle: TextStyle(
                                                  fontSize:
                                                      isTab() ? 8.sp : 10.sp,
                                                  fontWeight: FontWeight.w500,
                                                  fontFamily: "Kanit"),
                                              dividerColor: Colors.transparent,
                                              indicator: const BoxDecoration(
                                                color: pinkColor,
                                              ),
                                              labelColor: whiteColor,
                                              unselectedLabelColor: whiteColor,
                                              controller: tabController1,
                                              onTap: (index) {
                                                if (index == 0) {
                                                  submittedEventsController
                                                      .hitGetScheduleApi();
                                                } else {
                                                  submittedEventsController
                                                      .hitGetContentApi();
                                                }
                                              },
                                              tabs: const [
                                                Tab(
                                                  text: 'Schedule/Run of Show',
                                                ),
                                                Tab(
                                                  text: 'Content',
                                                ),
                                              ]),
                                        ),
                                        SizedBox(
                                          height: 2.h,
                                        ),
                                        Expanded(
                                            child: TabBarView(
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          controller: tabController1,
                                          children: [
                                            Column(
                                              children: [
                                                Expanded(
                                                  child: RefreshIndicator(
                                                      backgroundColor:
                                                          pinkColor,
                                                      color: whiteColor,
                                                      child: commonList(),
                                                      onRefresh: () async {
                                                        await submittedEventsController
                                                            .hitGetScheduleApi();
                                                      }),
                                                ),
                                                Align(
                                                  alignment:
                                                      Alignment.bottomCenter,
                                                  child: CustomButton(
                                                    onTap: () async {
                                                      FilePickerResult? result =
                                                          await FilePicker
                                                              .platform
                                                              .pickFiles(
                                                        type: FileType.custom,
                                                        allowMultiple: true,
                                                        allowedExtensions: [
                                                          "xlsx",
                                                          "pdf",
                                                          "xls",
                                                          "doc",
                                                          "docx",
                                                          "txt",
                                                          "word",
                                                          "mp4",
                                                          "avi",
                                                          "mov",
                                                          "mp3",
                                                          "wav",
                                                          "aac",
                                                          "flac",
                                                          "png",
                                                        ],
                                                      );

                                                      if (result != null) {
                                                        if (result
                                                                .files.length >
                                                            5) {
                                                          CustomWidgets
                                                              .errorSnackBar(
                                                                  content:
                                                                      "You can upload a maximum of 5 files at a time");
                                                          return;
                                                        }
                                                        Dio.FormData formData =
                                                            Dio.FormData();
                                                        for (var file
                                                            in result.files) {
                                                          String fileType = file
                                                              .path!
                                                              .split('.')
                                                              .last;

                                                          if (fileType !=
                                                                  "xlsx" &&
                                                              fileType !=
                                                                  "pdf" &&
                                                              fileType !=
                                                                  "xls" &&
                                                              fileType !=
                                                                  "doc" &&
                                                              fileType !=
                                                                  "docx" &&
                                                              fileType !=
                                                                  "txt" &&
                                                              fileType !=
                                                                  "mp4" &&
                                                              fileType !=
                                                                  "mkv" &&
                                                              fileType !=
                                                                  "avi" &&
                                                              fileType !=
                                                                  "mov" &&
                                                              fileType !=
                                                                  "wmv" && // Video formats
                                                              fileType !=
                                                                  "mp3" &&
                                                              fileType !=
                                                                  "wav" &&
                                                              fileType !=
                                                                  "aac" &&
                                                              fileType !=
                                                                  "flac" &&
                                                              fileType !=
                                                                  "ogg") {
                                                            // Show error if the file is not allowed
                                                            showDialog(
                                                              context:
                                                                  Get.context!,
                                                              builder: (_) =>
                                                                  AlertDialog(
                                                                contentPadding:
                                                                    EdgeInsets
                                                                        .zero,
                                                                insetPadding:
                                                                    EdgeInsets
                                                                        .zero,
                                                                backgroundColor:
                                                                    Colors
                                                                        .black,
                                                                content:
                                                                    Container(
                                                                  width: double
                                                                      .infinity,
                                                                  height: 20.h,
                                                                  margin:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          15),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color:
                                                                        blackColor,
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(6),
                                                                  ),
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          15),
                                                                  child: Column(
                                                                    children: [
                                                                      const CustomText(
                                                                        text:
                                                                            "Invalid file format",
                                                                        textColor:
                                                                            whiteColor,
                                                                      ),
                                                                      SizedBox(
                                                                        height:
                                                                            2.h,
                                                                      ),
                                                                      const CustomText(
                                                                        text:
                                                                            "Please upload only audio, video, excel, word, text, and pdf files",
                                                                        textColor:
                                                                            whiteColor,
                                                                        textAlign:
                                                                            TextAlign.center,
                                                                        textSize:
                                                                            12,
                                                                      ),
                                                                      SizedBox(
                                                                        height:
                                                                            2.5.h,
                                                                      ),
                                                                      Row(
                                                                        children: [
                                                                          Expanded(
                                                                            child:
                                                                                CustomStrokeBtn(
                                                                              onTap: () {
                                                                                Get.back();
                                                                              },
                                                                              title: "Cancel",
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
                                                          }

                                                          formData.files
                                                              .add(MapEntry(
                                                            "files",
                                                            Dio.MultipartFile
                                                                .fromFileSync(
                                                              file.path!,
                                                              filename: file
                                                                  .path!
                                                                  .split('/')
                                                                  .last,
                                                            ),
                                                          ));
                                                        }
                                                        CustomWidgets
                                                            .showLoader();
                                                        await DioClient()
                                                            .patchMultipartApi(
                                                                "${ApiUrls.uploadScheduleFiles}/${submittedEventsController.eventId.value}",
                                                                formData)
                                                            .then((value) {
                                                          Get.back();
                                                          if (value != null) {
                                                            var response =
                                                                SingleResponse<
                                                                    ContentModel>.fromJson(
                                                              value.data,
                                                              (json) =>
                                                                  ContentModel
                                                                      .fromJson(
                                                                          json),
                                                            );
                                                            if (response
                                                                    .success ??
                                                                false) {
                                                              submittedEventsController
                                                                  .hitGetScheduleApi();
                                                            } else {
                                                              CustomWidgets.errorSnackBar(
                                                                  content: response
                                                                      .message
                                                                      .toString());
                                                            }
                                                          }
                                                        });
                                                      }
                                                    },
                                                    color: greenColor,
                                                    title: 'Upload Document',
                                                  ),
                                                )
                                              ],
                                            ),
                                            Column(
                                              children: [
                                                Expanded(
                                                  child: RefreshIndicator(
                                                      child: commonList1(),
                                                      onRefresh: () async {
                                                        await submittedEventsController
                                                            .hitGetContentApi();
                                                      }),
                                                ),
                                                Align(
                                                  alignment:
                                                      Alignment.bottomCenter,
                                                  child: CustomButton(
                                                    onTap: () async {
                                                      FilePickerResult? result =
                                                          await FilePicker
                                                              .platform
                                                              .pickFiles(
                                                        type: FileType.custom,
                                                        allowMultiple: true,
                                                        allowedExtensions: [
                                                          "xlsx",
                                                          "pdf",
                                                          "xls",
                                                          "doc",
                                                          "docx",
                                                          "txt",
                                                          "word",
                                                          "mp4",
                                                          "avi",
                                                          "mov",
                                                          "mp3",
                                                          "wav",
                                                          "aac",
                                                          "flac",
                                                          "png",
                                                        ],
                                                      );

                                                      if (result != null) {
                                                        if (result
                                                                .files.length >
                                                            5) {
                                                          CustomWidgets
                                                              .errorSnackBar(
                                                                  content:
                                                                      "You can upload a maximum of 5 files at a time");
                                                          return;
                                                        }
                                                        Dio.FormData formData =
                                                            Dio.FormData();
                                                        for (var file
                                                            in result.files) {
                                                          String fileType = file
                                                              .path!
                                                              .split('.')
                                                              .last;

                                                          if (fileType !=
                                                                  "xlsx" &&
                                                              fileType !=
                                                                  "pdf" &&
                                                              fileType !=
                                                                  "xls" &&
                                                              fileType !=
                                                                  "doc" &&
                                                              fileType !=
                                                                  "docx" &&
                                                              fileType !=
                                                                  "txt" &&
                                                              fileType !=
                                                                  "mp4" &&
                                                              fileType !=
                                                                  "mkv" &&
                                                              fileType !=
                                                                  "avi" &&
                                                              fileType !=
                                                                  "mov" &&
                                                              fileType !=
                                                                  "wmv" && // Video formats
                                                              fileType !=
                                                                  "mp3" &&
                                                              fileType !=
                                                                  "wav" &&
                                                              fileType !=
                                                                  "aac" &&
                                                              fileType !=
                                                                  "flac" &&
                                                              fileType !=
                                                                  "ogg") {
                                                            // Show error if the file is not allowed
                                                            showDialog(
                                                              context:
                                                                  Get.context!,
                                                              builder: (_) =>
                                                                  AlertDialog(
                                                                contentPadding:
                                                                    EdgeInsets
                                                                        .zero,
                                                                insetPadding:
                                                                    EdgeInsets
                                                                        .zero,
                                                                backgroundColor:
                                                                    Colors
                                                                        .black,
                                                                content:
                                                                    Container(
                                                                  width: double
                                                                      .infinity,
                                                                  height: 20.h,
                                                                  margin:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          15),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color:
                                                                        blackColor,
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(6),
                                                                  ),
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          15),
                                                                  child: Column(
                                                                    children: [
                                                                      const CustomText(
                                                                        text:
                                                                            "Invalid file format",
                                                                        textColor:
                                                                            whiteColor,
                                                                      ),
                                                                      SizedBox(
                                                                        height:
                                                                            2.h,
                                                                      ),
                                                                      const CustomText(
                                                                        text:
                                                                            "Please upload only audio, video, excel, word, text, and pdf files",
                                                                        textColor:
                                                                            whiteColor,
                                                                        textAlign:
                                                                            TextAlign.center,
                                                                        textSize:
                                                                            12,
                                                                      ),
                                                                      SizedBox(
                                                                        height:
                                                                            2.5.h,
                                                                      ),
                                                                      Row(
                                                                        children: [
                                                                          Expanded(
                                                                            child:
                                                                                CustomStrokeBtn(
                                                                              onTap: () {
                                                                                Get.back();
                                                                              },
                                                                              title: "Cancel",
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
                                                          }

                                                          formData.files
                                                              .add(MapEntry(
                                                            "files",
                                                            Dio.MultipartFile
                                                                .fromFileSync(
                                                              file.path!,
                                                              filename: file
                                                                  .path!
                                                                  .split('/')
                                                                  .last,
                                                            ),
                                                          ));
                                                        }
                                                        CustomWidgets
                                                            .showLoader();
                                                        await DioClient()
                                                            .patchMultipartApi(
                                                                "${ApiUrls.uploadContentFiles}/${submittedEventsController.eventId.value}",
                                                                formData)
                                                            .then((value) {
                                                          Get.back();
                                                          if (value != null) {
                                                            var response =
                                                                SingleResponse<
                                                                    ContentModel>.fromJson(
                                                              value.data,
                                                              (json) =>
                                                                  ContentModel
                                                                      .fromJson(
                                                                          json),
                                                            );
                                                            if (response
                                                                    .success ??
                                                                false) {
                                                              submittedEventsController
                                                                  .hitGetContentApi();
                                                            } else {
                                                              CustomWidgets.errorSnackBar(
                                                                  content: response
                                                                      .message
                                                                      .toString());
                                                            }
                                                          }
                                                        });
                                                      }
                                                    },
                                                    color: greenColor,
                                                    title: 'Upload Document',
                                                  ),
                                                )
                                              ],
                                            )
                                          ],
                                        )),
                                      ]))),
                                  // RefreshIndicator(
                                  //   backgroundColor: pinkColor,
                                  //   color: whiteColor,
                                  //   onRefresh: () async {
                                  //     await submittedEventsController
                                  //         .hitGetActionRequiredEventLogsApi();
                                  //   },
                                  //   child: Obx(() {
                                  //     return (submittedEventsController
                                  //             .actionRequiredEventLogsList
                                  //             .isEmpty)
                                  //         ? SizedBox(
                                  //             height: Get.height * 0.8,
                                  //             child:
                                  //                 const SingleChildScrollView(
                                  //               physics:
                                  //                   AlwaysScrollableScrollPhysics(),
                                  //               child: Row(
                                  //                 mainAxisAlignment:
                                  //                     MainAxisAlignment.center,
                                  //                 children: [
                                  //                   Center(
                                  //                     child: CustomText(
                                  //                       text: "No Logs Found",
                                  //                       textColor: whiteColor,
                                  //                     ),
                                  //                   ),
                                  //                 ],
                                  //               ),
                                  //             ),
                                  //           )
                                  //         : ListView.builder(
                                  //             shrinkWrap: true,
                                  //             itemCount: submittedEventsController
                                  //                 .actionRequiredEventLogsList
                                  //                 .length,
                                  //             itemBuilder: (context, index) {
                                  //               EventLogsModel model =
                                  //                   submittedEventsController
                                  //                           .actionRequiredEventLogsList[
                                  //                       index];
                                  //               log("leng ${model.eventName}");

                                  //               return Container(
                                  //                   padding: const EdgeInsets
                                  //                       .symmetric(
                                  //                       horizontal: 10,
                                  //                       vertical: 5),
                                  //                   margin:
                                  //                       const EdgeInsets.only(
                                  //                           bottom: 10),
                                  //                   decoration: BoxDecoration(
                                  //                       color: index.isEven
                                  //                           ? whiteColor
                                  //                               .withAlpha(30)
                                  //                           : Colors
                                  //                               .transparent,
                                  //                       border: Border.all(
                                  //                           color: whiteColor
                                  //                               .withAlpha(30),
                                  //                           width: 1.5),
                                  //                       borderRadius:
                                  //                           BorderRadius
                                  //                               .circular(5)),
                                  //                   child: Column(
                                  //                     crossAxisAlignment:
                                  //                         CrossAxisAlignment
                                  //                             .start,
                                  //                     children: [
                                  //                       CustomText(
                                  //                         text:
                                  //                             model.eventName ??
                                  //                                 "",
                                  //                         textColor: whiteColor,
                                  //                         fontWeight:
                                  //                             FontWeight.w300,
                                  //                         textSize: 12,
                                  //                       ),
                                  //                       CustomText(
                                  //                         text: model
                                  //                                 .description ??
                                  //                             "",
                                  //                         textColor: whiteColor,
                                  //                         fontWeight:
                                  //                             FontWeight.w300,
                                  //                         textSize: 10,
                                  //                       ),
                                  //                       SizedBox(
                                  //                         height: 1.h,
                                  //                       ),
                                  //                       Row(
                                  //                         children: [
                                  //                           CustomText(
                                  //                             text: model
                                  //                                     .userName ??
                                  //                                 '',
                                  //                             textColor:
                                  //                                 greenColor,
                                  //                             fontWeight:
                                  //                                 FontWeight
                                  //                                     .w300,
                                  //                             textSize: 8,
                                  //                           ),
                                  //                           Expanded(
                                  //                             child: Row(
                                  //                               crossAxisAlignment:
                                  //                                   CrossAxisAlignment
                                  //                                       .start,
                                  //                               mainAxisAlignment:
                                  //                                   MainAxisAlignment
                                  //                                       .end,
                                  //                               children: [
                                  //                                 CustomText(
                                  //                                   text:
                                  //                                       'Activity Time:  ',
                                  //                                   textColor: whiteColor
                                  //                                       .withAlpha(
                                  //                                           90),
                                  //                                   fontWeight:
                                  //                                       FontWeight
                                  //                                           .w300,
                                  //                                   textSize: 9,
                                  //                                 ),
                                  //                                 CustomText(
                                  //                                   text: model.activityTime !=
                                  //                                           null
                                  //                                       ? CustomWidgets.utcToTimezoneWithDate(
                                  //                                           model.activityTime ??
                                  //                                               "",
                                  //                                           submittedEventsController.newRequestDetailModel.value.eventData?.eventTimeZone ??
                                  //                                               "")
                                  //                                       : '10:12 am jan 20, 2024',
                                  //                                   textAlign:
                                  //                                       TextAlign
                                  //                                           .end,
                                  //                                   textColor:
                                  //                                       whiteColor,
                                  //                                   fontWeight:
                                  //                                       FontWeight
                                  //                                           .w300,
                                  //                                   textSize: 9,
                                  //                                 ),
                                  //                               ],
                                  //                             ),
                                  //                           ),
                                  //                         ],
                                  //                       )
                                  //                     ],
                                  //                   ));
                                  //             });
                                  //   }),
                                  // ),
                                ]))
                          ],
                        ),
                      );
              })
            ],
          ),
        ),
      ),
    );
  }

  void _showDialog(SessionPositionsNewModel model, int index) {
    CustomAlertDialog.showDelayedDeleteDialog(
      color: redColor,
      title: "Delete",
      subTitle: "Are you sure you want to delete this position?",
      onTap: () async {
        _showPasswordDialog(model, index);
      },
    );
  }

  void _showPasswordDialog(SessionPositionsNewModel model, int index) {
    final passwordController = TextEditingController();
    var isPasswordOn = false.obs;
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
                    CustomWidgets.showLoader();
                    await DioClient().patch(
                      "${ApiUrls.deleteSession}/${model.sId ?? ""}",
                      {"confirmationPassword": passwordController.text},
                    ).then((value) async {
                      // Get.back();
                      CustomWidgets.hideLoader();

                      if (value != null) {
                        if (value.statusCode == 200) {
                          // Add Delete Log
                          UserModel userModel =
                              Get.find<Storage>().restoreUserData();
                          await DioClient().put(
                              "${ApiUrls.addLog}/${submittedEventsController.eventId.value}",
                              {
                                "actionById": userModel.id,
                                "sessionId": model.sId,
                                "description":
                                    "${model.sessionName} session is deleted",
                              });
                          clientConfigController.sessionsList.removeAt(index);
                          clientConfigController.sessionsList.refresh();
                          await clientConfigController.hitGetSessionsApi(
                            eventIds: submittedEventsController.eventId.value,
                            // hideLoader: true,
                          );
                        }
                      }
                    });
                  },
                  color: pinkColor,
                  title: "Submit",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditDialog(
      SessionPositionsNewModel model, dynamic startDate, dynamic endDate) {
    sessionNameEditController.text = model.sessionName ?? "";
    sessionStartDateEditController.text =
        CustomWidgets.formattedStringDateTimeWithFormatIOS(
            model.sessionStart ?? "", "E MM/dd/yyyy");
    sessionEndDateEditController.text =
        CustomWidgets.formattedStringDateTimeWithFormatIOS(
            model.sessionEnd ?? "", "E MM/dd/yyyy");
    sessionPointOfContactEditController.text = model.sessionContactPoint ?? "";
    sessionContactPhoneEditController.text = model.mobile ?? "";
    sessionCheckInLocationEditController.text = model.meetingLocation ?? "";
    address1EditController.text = model.venueAddressLine1 ?? "";
    address2EditController.text = model.venueAddressLine2 ?? "";
    cityEditController.text = model.venueCity ?? "";
    stateEditController.text = model.venueState ?? "";
    zipCodeEditController.text = model.venueZipCode ?? "";
    poNumberController.text = model.poNumber ?? "";
    submittedEventsController.isSameAddressAsEvent.value =
        model.sameLocAsEvent ?? false;

    showDialog(
      context: Get.context!,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        if (context.mounted) {
          sessionNameFocusNode.addListener(() => setState(() {}));
        }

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
                              context, true, startDate, endDate);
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
                              context, false, startDate, endDate);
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
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      PhoneNumberFormatter(),
                    ],
                    maxLength: 12,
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
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Obx(
                    () => (!submittedEventsController
                            .isSameAddressAsEvent.value)
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 2.h,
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
                                  submittedEventsController.lat.value =
                                      prediction.lat ?? "";
                                  submittedEventsController.long.value =
                                      prediction.lng ?? "";
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(submittedEventsController
                                              .lat.value),
                                          double.parse(submittedEventsController
                                              .long.value));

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
                                          double.parse(submittedEventsController
                                              .lat.value),
                                          double.parse(submittedEventsController
                                              .long.value));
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
                          value: submittedEventsController
                              .isSameAddressAsEvent.value,
                          onChanged: (value) {
                            setState(() {
                              submittedEventsController
                                  .isSameAddressAsEvent.value = value ?? true;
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
                    height: 10.h,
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

  hitUpdateSessionApi(SessionPositionsNewModel model) async {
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
        return;
      }
    }
    if (sessionCheckInLocationEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter meeting location");
      return;
    }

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

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy')
            .parse(sessionStartDateEditController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
        .parse(sessionEndDateEditController.text.trim()));

    var map = {
      "sessionName": sessionNameEditController.text.trim(),
      "sessionStart": startDate.replaceAll("/", "-"),
      "sessionEnd": endDate.replaceAll("/", "-"),
      "sessionContactPoint": sessionPointOfContactEditController.text.trim(),
      "sameLocAsEvent": submittedEventsController.isSameAddressAsEvent.value,
      "mobile":
          sessionContactPhoneEditController.text.replaceAll("-", "").trim(),
      "meetingLocation": sessionCheckInLocationEditController.text.trim(),
      "venue": submittedEventsController
              .newRequestDetailModel.value.eventData?.eventVenue ??
          "",
      "venueAddressLine1": address1EditController.text.trim(),
      "venueAddressLine2": address2EditController.text.trim(),
      "venueCity": cityEditController.text.trim(),
      "venueState": stateEditController.text.trim(),
      "venueZipCode": zipCodeEditController.text.trim(),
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
          clientConfigController.sessionsList.refresh();
          // submittedEventsController.hitGetSessionsApi();
          clientConfigController.hitGetSessionsApi(
              eventIds: submittedEventsController.eventId.value);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  DateTime selectedDateEditSession = DateTime.now();

  Future<void> _selectDateEditSession(
      BuildContext context, bool fromDate, startDate, endDates) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(startDate.toString()),
        lastDate: parseDateTime(endDates.toString()));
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

  void _showAddSessionDialog(dynamic startDate, dynamic endDate) {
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
                                context, true, startDate, endDate);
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
                                context, false, startDate, endDate);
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
                    () => (!submittedEventsController
                            .isSameAddressAsEvent.value)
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
                                  submittedEventsController.lat.value =
                                      prediction.lat ?? "";
                                  submittedEventsController.long.value =
                                      prediction.lng ?? "";
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(submittedEventsController
                                              .lat.value),
                                          double.parse(submittedEventsController
                                              .long.value));

                                  if (p.isNotEmpty) {
                                    Placemark place = p[0];
                                    submittedEventsController.place.value =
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
                                  // List<Placemark> p =
                                  //     await placemarkFromCoordinates(
                                  //         double.parse(submittedEventsController
                                  //             .lat.value),
                                  //         double.parse(submittedEventsController
                                  //             .long.value));
                                  Placemark place =
                                      submittedEventsController.place.value;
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
                          value: submittedEventsController
                              .isSameAddressAsEvent.value,
                          onChanged: (value) {
                            setState(() {
                              submittedEventsController
                                  .isSameAddressAsEvent.value = value ?? true;
                              NewRequestDetailModel model =
                                  submittedEventsController
                                      .newRequestDetailModel.value;
                              if (submittedEventsController
                                  .isSameAddressAsEvent.value) {
                                sessionCheckInLocation.text =
                                    model.eventData?.eventVenue ?? "";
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
                                submittedEventsController
                                    .isSameAddressAsEvent(false);
                                Get.back();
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
    ).then((_) {
      sessionNameFocusNode.removeListener(() {});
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
        return;
      }
    }

    if (sessionCheckInLocation.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter meeting location");
      return;
    }
    if (submittedEventsController.isSameAddressAsEvent.value == false) {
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
    NewRequestDetailModel model =
        submittedEventsController.newRequestDetailModel.value;
    if (submittedEventsController.isSameAddressAsEvent.value) {
      sessionCheckInLocation.text = model.eventData?.eventVenue ?? "";
    }
    var map = {
      "sessionName": sessionNameController.text.trim(),
      "sessionStart": startDate,
      "sessionEnd": endDate,
      "sameLocAsEvent": submittedEventsController.isSameAddressAsEvent.value,
      "sessionContactPoint": sessionPointOfContact.text.trim(),
      "mobile": sessionContactPhoneController.text.replaceAll("-", "").trim(),
      "meetingLocation": sessionCheckInLocation.text.trim(),
      "eventId": submittedEventsController.eventId.value,
      "venue": submittedEventsController.isSameAddressAsEvent.value
          ? model.eventData?.eventVenue ?? model.eventData?.venue ?? ""
          : sessionCheckInLocation.text,
      "venueAddressLine1": submittedEventsController.isSameAddressAsEvent.value
          ? model.eventData?.venueAddressLine1
          : address1Controller.text ?? "",
      "venueAddressLine2": submittedEventsController.isSameAddressAsEvent.value
          ? model.eventData?.venueAddressLine2
          : address2Controller.text ?? "",
      "venueCity": submittedEventsController.isSameAddressAsEvent.value
          ? model.eventData?.venueCity
          : cityController.text ?? "",
      "venueState": submittedEventsController.isSameAddressAsEvent.value
          ? model.eventData?.venueState
          : stateController.text ?? "",
      "venueZipCode": submittedEventsController.isSameAddressAsEvent.value
          ? model.eventData?.venueZipCode
          : zipCodeController.text ?? "",
    };
    if (poNumberController.text.trim().isNotEmpty) {
      map["poNumber"] = poNumberController.text.trim();
    }
    log("Add Session  $map");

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
          await DioClient().put(
              "${ApiUrls.addLog}/${submittedEventsController.eventId.value}", {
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
          submittedEventsController.isSameAddressAsEvent(false);
          address1Controller.text = "";
          address2Controller.text = "";
          cityController.text = "";
          stateController.text = "";
          zipCodeController.text = "";
          sessionStartDateController.text = "";
          sessionEndDateController.text = "";
          Get.back();
          await clientConfigController.hitGetSessionsApi(
              eventIds: submittedEventsController.eventId.value);
          await submittedEventsController.hitGetActionRequiredDetailApi(
              submittedEventsController.eventId.value,
              isEventsTab: false);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  commonList() {
    return Obx(() => submittedEventsController.scheduleList.isNotEmpty
        ? ListView.builder(
            shrinkWrap: true,
            itemCount: submittedEventsController.scheduleList.length,
            itemBuilder: (context, index) {
              ContentModel contentModel =
                  submittedEventsController.scheduleList[index];
              String fileName = contentModel.fileName ?? "";

              return InkWell(
                onTap: () {
                  submittedEventsController.showDownloadDialog(contentModel);
                },
                onLongPress: () => _showDialogDelete(contentModel, index, 1),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: index.isEven
                        ? whiteColor.withAlpha(30)
                        : Colors.transparent,
                    border:
                        Border.all(color: whiteColor.withAlpha(30), width: 1.5),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    children: [
                      Image(
                        image: AssetImage(
                          fileName.contains(".doc") ||
                                  fileName.contains(".docx")
                              ? "assets/images/ic_doc.png"
                              : fileName.contains(".pdf")
                                  ? "assets/images/ic_pdf.png"
                                  : fileName.contains(".txt")
                                      ? "assets/images/ic_txt.png"
                                      : fileName.contains(".mp4") ||
                                              fileName.contains(".avi") ||
                                              fileName.contains(".mov")
                                          ? "assets/images/ic_video.png"
                                          : fileName.contains(".png")
                                              ? "assets/images/ic_png.png"
                                              : fileName.contains(".mp3") ||
                                                      fileName
                                                          .contains(".wav") ||
                                                      fileName
                                                          .contains(".aac") ||
                                                      fileName.contains(".flac")
                                                  ? "assets/images/ic_audio.png"
                                                  : "assets/images/ic_excel.png",
                        ),
                        height: 4.h,
                      ),
                      SizedBox(
                        width: 4.w,
                      ),
                      Expanded(
                        child: CustomText(
                          text: contentModel.fileName ?? '',
                          textAlign: TextAlign.start,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w500,
                          textSize: 10,
                        ),
                      ),
                      Expanded(
                        child: CustomText(
                          text: contentModel.uploadDate != null
                              ? "Added: ${CustomWidgets.formattedStringDateTimeWithFormatIOS(contentModel.uploadDate ?? "", "E dd MMM, yyyy")}"
                              : '',
                          textAlign: TextAlign.end,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w500,
                          textSize: 10,
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          )
        : const Center(
            child: CustomText(
              text: "No Files uploaded",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 12,
              textAlign: TextAlign.center,
            ),
          ));
  }

  commonList1() {
    return submittedEventsController.contentList.isNotEmpty
        ? ListView.builder(
            shrinkWrap: true,
            itemCount: submittedEventsController.contentList.length,
            itemBuilder: (context, index) {
              ContentModel contentModel =
                  submittedEventsController.contentList[index];
              String fileName = contentModel.fileName ?? "";
              return InkWell(
                onTap: () {
                  submittedEventsController.index.value = index;
                  //Get.toNamed(Routes.contentDetailScreen);
                },
                onLongPress: () => _showDialogDelete(contentModel, index, 2),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                      color: index.isEven
                          ? whiteColor.withAlpha(30)
                          : Colors.transparent,
                      border: Border.all(
                          color: whiteColor.withAlpha(30), width: 1.5),
                      borderRadius: BorderRadius.circular(5)),
                  child: Row(
                    children: [
                      Image(
                        image: AssetImage(
                          fileName.contains(".doc") ||
                                  fileName.contains(".docx")
                              ? "assets/images/ic_doc.png"
                              : fileName.contains(".pdf")
                                  ? "assets/images/ic_pdf.png"
                                  : fileName.contains(".txt")
                                      ? "assets/images/ic_txt.png"
                                      : fileName.contains(".mp4") ||
                                              fileName.contains(".avi") ||
                                              fileName.contains(".mov")
                                          ? "assets/images/ic_video.png"
                                          : fileName.contains(".png")
                                              ? "assets/images/ic_png.png"
                                              : fileName.contains(".mp3") ||
                                                      fileName
                                                          .contains(".wav") ||
                                                      fileName
                                                          .contains(".aac") ||
                                                      fileName.contains(".flac")
                                                  ? "assets/images/ic_audio.png"
                                                  : "assets/images/ic_excel.png",
                        ),
                        height: 4.h,
                      ),
                      SizedBox(
                        width: 4.w,
                      ),
                      Expanded(
                        child: CustomText(
                          text: contentModel.fileName ?? '',
                          textAlign: TextAlign.start,
                          textColor: whiteColor,
                          fontWeight: FontWeight.w500,
                          textSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            })
        : const Center(
            child: CustomText(
              text: "No Files uploaded",
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 12,
              textAlign: TextAlign.center,
            ),
          );
  }

  void _showDialogDelete(ContentModel contentModel, index, dialog) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 24.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const CustomText(
                text: "Delete",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              const CustomText(
                text: "Are you sure you want to delete this file?",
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
                      child: CustomButton(
                          onTap: () {
                            dialog == 1
                                ? submittedEventsController
                                    .hitGetScheduleDeleteApi(
                                        contentId: contentModel.sId.toString())
                                : submittedEventsController.hitContentDeleteApi(
                                    contentId: contentModel.sId.toString());
                          },
                          color: redColor,
                          title: "Delete")),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () => Get.back(), title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
