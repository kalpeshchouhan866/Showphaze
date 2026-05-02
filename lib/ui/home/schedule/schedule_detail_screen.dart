import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:interval_time_picker/interval_time_picker.dart';
import 'package:interval_time_picker/models/visible_step.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/contractor_position_side_model.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/schedule_detail_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_message_controller.dart';
import 'package:showphaze/ui/home/scan_qr/qr_scanner_screen.dart';
import 'package:showphaze/ui/home/schedule/controller/schedule_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_time_picker.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/notes_icon_widget.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

import '../../../widgets/custom_storke_btn.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/upload_media_dialog.dart';

class ScheduleDetailScreen extends StatefulWidget {
  const ScheduleDetailScreen({super.key});

  @override
  State<ScheduleDetailScreen> createState() => _ScheduleDetailScreenState();
}

class _ScheduleDetailScreenState extends State<ScheduleDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  ScheduleController scheduleController = Get.put(ScheduleController());
  final notesMessageController = Get.put(NotesMessageController());
  final notesController = Get.find<NotesController>();
  String roomId = "";
  String eventId = "";
  bool isFromNotesNotification = false;
  bool showNotes = false;

  // Define TextEditingControllers for each field
  final userModel = Get.find<Storage>().restoreUserData();

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      // scheduleController.hitGetScheduleApi(tabController.index);
    });
    if (Get.arguments != null && Get.arguments["eventId"] != null) {
      eventId = Get.arguments["eventId"];
    } else {
      eventId = scheduleController.eventId.value;
    }
    if (Get.arguments != null &&
        Get.arguments["isFromNotesNotification"] != null) {
      isFromNotesNotification = Get.arguments['isFromNotesNotification'];
    }
    if (Get.arguments != null && Get.arguments["showNotes"] != null) {
      showNotes = Get.arguments['showNotes'];
    }
    Future.wait<void>([
      scheduleController.updateUserProfile(),
      scheduleController.hitGetScheduleDetailApi(hideLoader: true),
      scheduleController.hitGetPositionContractorSideApi(hideLoader: true),
      scheduleController.hitGetEventLogsApi(),
      scheduleController.hitGetPositionMediaApi(sortField: 'aToz'),
      //   if (isFromNotesNotification || showNotes)
      //     notesController.hitGetAssignedUsersOfEventApi(eventId: eventId ?? ""),
      //   if (isFromNotesNotification || showNotes)
      //     notesController.getOneOnOneRooms(
      //       eventId: eventId ?? "",
      //     )
    ]).then((value) {
      //   if (isFromNotesNotification || showNotes) {
      //     notesMessageController.joinNotesRoom([roomId], eventId ?? "");
      // }
      //   setState(() {});
    }).catchError((error) {
      log("Error $error");
    });

    super.initState();
  }

  late GoogleMapController mapController;

  final Set<Marker> _markers = {};

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
        child: SafeArea(
          child: Obx(() {
            ScheduleDetailModel model =
                scheduleController.scheduleDetailModel.value;
            ContractorSidePositionModel contractorSidePositionModel =
                scheduleController.contractorSidePosition.value;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  CommonToolBar(),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Expanded(
                      child: scheduleController.isLoading.value
                          ? CustomWidgets.showScreenLoader()
                          : SingleChildScrollView(
                              child: Column(
                                children: [
                                  // Container(
                                  //   height: 5.5.h,
                                  //   decoration: BoxDecoration(
                                  //       border: Border.all(
                                  //           color: pinkColor, width: 2),
                                  //       borderRadius: BorderRadius.circular(5)),
                                  //   child: TabBar(
                                  //       indicatorSize: TabBarIndicatorSize.tab,
                                  //       labelStyle: TextStyle(
                                  //           fontSize: isTab() ? 8.sp : 12.sp,
                                  //           fontWeight: FontWeight.w500,
                                  //           fontFamily: "Kanit"),
                                  //       dividerColor: Colors.transparent,
                                  //       indicator: const BoxDecoration(
                                  //         color: pinkColor,
                                  //       ),
                                  //       labelColor: whiteColor,
                                  //       unselectedLabelColor: whiteColor,
                                  //       controller: tabController,
                                  //       tabs: const [
                                  //         Tab(
                                  //           text: 'Position Details',
                                  //         ),
                                  //         Tab(
                                  //           text: 'Event Logs',
                                  //         ),
                                  //       ]),
                                  // ),
                                  SizedBox(
                                    height: 2.h,
                                  ),
                                  Column(
                                    children: [
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 15, vertical: 15),
                                        margin:
                                            const EdgeInsets.only(bottom: 10),
                                        decoration: BoxDecoration(
                                            border:
                                                Border.all(color: pinkColor),
                                            borderRadius:
                                                BorderRadius.circular(5)),
                                        child: Column(
                                          children: [
                                            if (isFromNotesNotification ||
                                                showNotes)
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
                                                                scheduleController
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
                                                              scheduleController
                                                                  .eventId
                                                                  .value,
                                                          "roomId": roomId,
                                                          "timeZone": model
                                                              ?.eventTimeZone,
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
                                                                        .getAssigneeNotesCountByEventId(
                                                                            scheduleController.eventId.value ??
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
                                                                        .getUnreadNotesCountByEventId(
                                                                            scheduleController.eventId.value ??
                                                                                "")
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
                                                                    (notesController.getUnreadNotesCountByEventId(scheduleController.eventId.value ?? "").value ??
                                                                                0) <
                                                                            100
                                                                        ? (notesController.getUnreadNotesCountByEventId(scheduleController.eventId.value ?? "").value ??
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
                                            Center(
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  CustomText(
                                                    text:
                                                        "${model.positionName ?? ""}${model.positionOrder != null && model.positionOrder != 0 ? " -${model.positionOrder}" : ""}",
                                                    textColor: whiteColor,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                  CustomText(
                                                    text:
                                                        "Event Name: ${model.eventName ?? ""}",
                                                    textColor: greenColor,
                                                    textAlign: TextAlign.center,
                                                    fontWeight: FontWeight.w300,
                                                    textSize: 12,
                                                  ),
                                                  CustomText(
                                                    text:
                                                        "Session: ${model.sessionName ?? ""} ",
                                                    textColor: whiteColor,
                                                    fontWeight: FontWeight.w400,
                                                    textSize: 12,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            // CustomText(
                                            //   text:
                                            //       "Client: ${model.clientName ?? ""}",
                                            //   textColor: whiteColor,
                                            //   fontWeight: FontWeight.w400,
                                            //   textSize: 11,
                                            // ),
                                            CustomText(
                                              text:
                                                  "Coordinator : ${model.coordinatorName ?? ""}",
                                              textColor: whiteColor,
                                              fontWeight: FontWeight.w400,
                                              textSize: 11,
                                            ),
                                            if (model.isBackupPosition == false)
                                              SizedBox(
                                                height: 2.h,
                                              ),
                                            if (model.isBackupPosition == false)
                                              Container(
                                                decoration: BoxDecoration(
                                                    border: Border.all(
                                                        color: pinkColor),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6)),
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  child: InkWell(
                                                    onTap: () {
                                                      // showScannerDetailDialog();
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                            builder: (context) =>
                                                                const QRScannerScreen()),
                                                      );
                                                    },
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        const CustomText(
                                                          text: 'Check-in',
                                                          textSize: 10,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          textColor: whiteColor,
                                                        ),
                                                        SizedBox(
                                                          width: 2.w,
                                                        ),
                                                        Image.asset(
                                                          'assets/images/qr-code.png',
                                                          height: 2.5.h,
                                                          color: whiteColor,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 2.h,
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: CustomButton(
                                              isEnabled:
                                                  contractorSidePositionModel
                                                          .isGeneratedPo ??
                                                      false,
                                              onTap: () {
                                                scheduleController
                                                    .hitPoDetailApi();
                                              },
                                              color: nameColor,
                                              // title: "View PO",
                                              title: userModel.contractorType ==
                                                      "w2"
                                                  ? "View TimeSheet"
                                                  : "View PO/TimeSheet",
                                            ),
                                          ),
                                          SizedBox(width: 2.w),
                                          Expanded(
                                            child: CustomButton(
                                              onTap: () {
                                                // if (contractorSidePositionModel
                                                //     .contractorActualStart
                                                //     .toString()
                                                //     .isEmpty) {
                                                scheduleController
                                                        .actualStartController
                                                        .text =
                                                    CustomWidgets.utcToTimezone(
                                                        contractorSidePositionModel
                                                                .contractorActualStart ??
                                                            "",
                                                        contractorSidePositionModel
                                                            .eventTimeZone!);
                                                scheduleController
                                                        .actualEndController
                                                        .text =
                                                    CustomWidgets.utcToTimezone(
                                                        contractorSidePositionModel
                                                                .contractorActualEnd ??
                                                            "",
                                                        contractorSidePositionModel
                                                            .eventTimeZone!);
                                                // }

                                                scheduleController
                                                    .afterFirstBreakInController
                                                    .text = contractorSidePositionModel
                                                            .contractorAfterFirstBreakIn ==
                                                        null
                                                    ? ""
                                                    : CustomWidgets.utcToTimezone(
                                                        contractorSidePositionModel
                                                                .contractorAfterFirstBreakIn ??
                                                            "",
                                                        contractorSidePositionModel
                                                            .eventTimeZone!);

                                                scheduleController
                                                    .afterSecondBreakInController
                                                    .text = contractorSidePositionModel
                                                            .contractorAfterSecondBreakIn ==
                                                        null
                                                    ? ""
                                                    : CustomWidgets.utcToTimezone(
                                                        contractorSidePositionModel
                                                                .contractorAfterSecondBreakIn ??
                                                            "",
                                                        contractorSidePositionModel
                                                            .eventTimeZone!);
                                                scheduleController
                                                    .firstBreakController
                                                    .text = contractorSidePositionModel
                                                            .contractorFirstBreak ==
                                                        null
                                                    ? ""
                                                    : CustomWidgets.utcToTimezone(
                                                        contractorSidePositionModel
                                                                .contractorFirstBreak ??
                                                            "",
                                                        contractorSidePositionModel
                                                            .eventTimeZone!);
                                                scheduleController
                                                    .secondBreakController
                                                    .text = contractorSidePositionModel
                                                            .contractorSecondBreak ==
                                                        null
                                                    ? ""
                                                    : CustomWidgets.utcToTimezone(
                                                        contractorSidePositionModel
                                                                .contractorSecondBreak ??
                                                            "",
                                                        contractorSidePositionModel
                                                            .eventTimeZone!);
                                                _showDialogLogHours(
                                                    Get.context!,
                                                    contractorSidePositionModel);
                                              },
                                              color: nameColor,
                                              title: "Log Hours",
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 2.h),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: CustomButton(
                                              isEnabled:
                                                  contractorSidePositionModel
                                                          .isGeneratedSow ??
                                                      false,
                                              onTap: () {
                                                scheduleController
                                                    .hitSowDetailApi();
                                              },
                                              color: nameColor,
                                              title: "View SOW",
                                            ),
                                          ),
                                          SizedBox(width: 2.w),
                                          Expanded(
                                            child: CustomButton(
                                              onTap: () {
                                                _showDialog();
                                              },
                                              color: redColor,
                                              title: "Report Issue",
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: 2.h,
                                      ),
                                      if (model.isBackupPosition != true)
                                        Row(
                                          children: [
                                            Expanded(
                                              child: CustomButton(
                                                onTap: () {
                                                  // scheduleController
                                                  //     .hitSowDetailApi();
                                                  Get.toNamed(
                                                      Routes
                                                          .reReimbursementScreen,
                                                      arguments: {
                                                        "reReimbursement":
                                                            model.reImbursement,
                                                        "scheduleDetailModel":
                                                            model,
                                                        "sessionId":
                                                            scheduleController
                                                                .sessionId,
                                                        "sId":
                                                            scheduleController
                                                                .positionId
                                                                .value
                                                      });
                                                  // Navigator.of(context).push(
                                                  //     MaterialPageRoute(
                                                  //         builder: (_) =>
                                                  //             const ReimbursementRecordsPage()));
                                                },
                                                color: pinkColor,
                                                title: "Request Reimbursement",
                                              ),
                                            ),
                                            SizedBox(width: 2.w),
                                            Expanded(
                                              child: CustomButton(
                                                onTap: () {
                                                  if (scheduleController
                                                      .positionMediaList
                                                      .isNotEmpty) {
                                                    // Navigate to position media screen if media exists
                                                    Get.toNamed(
                                                        Routes
                                                            .positionMediaScreen,
                                                        arguments: {
                                                          "eventId":
                                                              scheduleController
                                                                  .eventId
                                                                  .value,
                                                          "positionId":
                                                              scheduleController
                                                                  .positionId
                                                                  .value,
                                                          "hasMedia":
                                                              scheduleController
                                                                  .hasMediaFiles
                                                                  .value,
                                                          "mediaList":
                                                              scheduleController
                                                                  .positionMediaList,
                                                        });
                                                  } else {
                                                    // Show upload dialog directly if no media exists
                                                    UploadMediaDialog.show(
                                                      context,
                                                      onUpload: (files, caption,
                                                          date, time) {
                                                        Get.back();
                                                        scheduleController
                                                            .uploadPositionMedia(
                                                          files: files,
                                                          caption: caption,
                                                          date: date,
                                                          time: time,
                                                        );
                                                      },
                                                    );
                                                  }
                                                },
                                                color: pinkColor,
                                                title: "Add Media",
                                              ),
                                            ),
                                          ],
                                        ),
                                      SizedBox(
                                        height: 2.h,
                                      ),
                                      Container(
                                        decoration: BoxDecoration(
                                            border:
                                                Border.all(color: pinkColor),
                                            borderRadius:
                                                BorderRadius.circular(6)),
                                        padding: const EdgeInsets.all(15),
                                        child: Column(
                                          children: [
                                            model.timeIn == 'TBD' ||
                                                    model.timeOut == 'TBD'
                                                ? CustomText(
                                                    text:
                                                        ("${model.startDate != null ? CustomWidgets.formattedStringDateYy(model.startDate ?? "") : ""} TBD (${model.numberOfHours} Hours)"),
                                                    textAlign: TextAlign.end,
                                                    textColor: whiteColor,
                                                    fontWeight: FontWeight.w400,
                                                    textSize: 12,
                                                  )
                                                : CustomText(
                                                    text:
                                                        ("${model.startDate != null ? CustomWidgets.formattedStringDateYy(model.startDate ?? "") : ""} ${model.timeIn != null ? CustomWidgets.utcToTimezone(model.timeIn ?? "", model.eventTimeZone ?? "") : ""} - ${model.timeOut != null ? CustomWidgets.utcToTimezone(model.timeOut ?? "", model.eventTimeZone ?? "") : ""}"),
                                                    textAlign: TextAlign.end,
                                                    textColor: whiteColor,
                                                    fontWeight: FontWeight.w400,
                                                    textSize: 12,
                                                  ),
                                            Divider(
                                              color: pinkColor,
                                              height: 3.h,
                                            ),
                                            Row(
                                              children: [
                                                Expanded(
                                                  flex: 2,
                                                  child: Row(
                                                    children: [
                                                      const CustomText(
                                                        text: "Complexity: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text:
                                                            model.complexity ??
                                                                "",
                                                        textColor: whiteColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                  children: [
                                                    const CustomText(
                                                      text: "Attire: ",
                                                      textColor: pinkColor,
                                                      textSize: 11,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                    CustomText(
                                                      text: model.attire ?? "",
                                                      textColor: whiteColor,
                                                      textSize: 11,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            Divider(
                                              color: pinkColor,
                                              height: 3.h,
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                const CustomText(
                                                  text: "Info: ",
                                                  textColor: pinkColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                Expanded(
                                                  child: CustomText(
                                                    text: model.info ?? "",
                                                    textColor: whiteColor,
                                                    textSize: 11,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Divider(
                                              color: pinkColor,
                                              height: 3.h,
                                            ),
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const CustomText(
                                                  text: "Comments: ",
                                                  textColor: pinkColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                Expanded(
                                                  child: CustomText(
                                                    text: model.comments ?? "",
                                                    textColor: whiteColor,
                                                    textSize: 11,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Divider(
                                              color: pinkColor,
                                              height: 3.h,
                                            ),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      const CustomText(
                                                        text: "Actual Start: ",
                                                        textColor: greenColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text: model.contractorActualStart !=
                                                                    null ||
                                                                model.actualStart !=
                                                                    null
                                                            ? CustomWidgets.utcToTimezone(
                                                                model.contractorActualStart ??
                                                                    model
                                                                        .actualStart ??
                                                                    "",
                                                                model
                                                                    .eventTimeZone!)
                                                            : "N/A",
                                                        textColor: whiteColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      const CustomText(
                                                        text: "Actual End: ",
                                                        textColor: greenColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text: model.contractorActualEnd !=
                                                                    null ||
                                                                model.actualEnd !=
                                                                    null
                                                            ? CustomWidgets.utcToTimezone(
                                                                model.contractorActualEnd ??
                                                                    model
                                                                        .actualEnd ??
                                                                    "",
                                                                model
                                                                    .eventTimeZone!)
                                                            : "N/A",
                                                        textColor: whiteColor,
                                                        textSize: 11,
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
                                              height: 3.h,
                                            ),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      const CustomText(
                                                        text: "OT: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text: model
                                                                .contractorOT ??
                                                            model.oT ??
                                                            "N/A",
                                                        textColor: whiteColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      const CustomText(
                                                        text: "DT: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text: model
                                                                .contractorDT ??
                                                            model.dT ??
                                                            "N/A",
                                                        textColor: whiteColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 2,
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.end,
                                                    children: [
                                                      const CustomText(
                                                        text: "Meal Penalty: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text: model
                                                                .contractorActualMealPenalty ??
                                                            model.mealPenalty ??
                                                            "N/A",
                                                        textColor: whiteColor,
                                                        textSize: 11,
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
                                              height: 3.h,
                                            ),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      const CustomText(
                                                        text: "1st Break: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text: model.contractorFirstBreak !=
                                                                    null ||
                                                                model.firstBreak !=
                                                                    null
                                                            ? CustomWidgets.utcToTimezone(
                                                                model.contractorFirstBreak ??
                                                                    model
                                                                        .firstBreak ??
                                                                    "",
                                                                model
                                                                    .eventTimeZone!)
                                                            : "N/A",
                                                        textColor: whiteColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      const CustomText(
                                                        text: "In: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text: model.contractorAfterFirstBreakIn !=
                                                                    null ||
                                                                model.afterFirstBreakIn !=
                                                                    null
                                                            ? CustomWidgets.utcToTimezone(
                                                                model.contractorAfterFirstBreakIn ??
                                                                    model
                                                                        .afterFirstBreakIn ??
                                                                    "",
                                                                model
                                                                    .eventTimeZone!)
                                                            : "N/A",
                                                        textColor: whiteColor,
                                                        textSize: 11,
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
                                              height: 3.h,
                                            ),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      const CustomText(
                                                        text: "2st Break: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text: model.contractorSecondBreak !=
                                                                    null ||
                                                                model.secondBreak !=
                                                                    null
                                                            ? CustomWidgets.utcToTimezone(
                                                                model.contractorSecondBreak ??
                                                                    model
                                                                        .secondBreak ??
                                                                    "",
                                                                model
                                                                    .eventTimeZone!)
                                                            : "N/A",
                                                        textColor: whiteColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      const CustomText(
                                                        text: "In: ",
                                                        textColor: pinkColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text: model.contractorAfterSecondBreakIn !=
                                                                    null ||
                                                                model.afterSecondBreakIn !=
                                                                    null
                                                            ? CustomWidgets.utcToTimezone(
                                                                model.contractorAfterSecondBreakIn ??
                                                                    model
                                                                        .afterSecondBreakIn ??
                                                                    "",
                                                                model
                                                                    .eventTimeZone!)
                                                            : "N/A",
                                                        textColor: whiteColor,
                                                        textSize: 11,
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
                                              height: 3.h,
                                            ),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      const CustomText(
                                                        text: "Notes: ",
                                                        textColor: greenColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                      CustomText(
                                                        text: model.notes ??
                                                            "N/A",
                                                        textColor: whiteColor,
                                                        textSize: 11,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 2.h,
                                      ),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(15),
                                        decoration: BoxDecoration(
                                          color: pinkColor.withAlpha(100),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                children: [
                                                  CustomText(
                                                    text: model.eventLocation ??
                                                        '',
                                                    textColor: whiteColor,
                                                    textAlign: TextAlign.center,
                                                    fontWeight: FontWeight.w300,
                                                    textSize: 9,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(
                                              width: 2.w,
                                            ),
                                            Expanded(
                                                child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              child: SizedBox(
                                                  height: 12.h,
                                                  child: GestureDetector(
                                                    onTap: () {
                                                      MapUtils.openMap(
                                                          model.lat ??
                                                              "37.7749",
                                                          model.long ??
                                                              "-122.4194");
                                                    },
                                                    child: /*GoogleMap(
                                                            zoomControlsEnabled:
                                                            false,
                                                            scrollGesturesEnabled:
                                                            false,
                                                            markers: {
                                                              Marker(
                                                                markerId:
                                                                const MarkerId(
                                                                    'initial_marker'),
                                                                position: LatLng(
                                                                    double.parse(model
                                                                        .lat ??
                                                                        "37.7749"),
                                                                    double.parse(model
                                                                        .long ??
                                                                        "-122.4194")),
                                                                infoWindow:
                                                                InfoWindow(
                                                                  title: model
                                                                      .eventLocation ??
                                                                      "",
                                                                  snippet: '',
                                                                ),
                                                              )
                                                            },
                                                             onMapCreated:
                                                          _onMapCreated,
                                                            initialCameraPosition:
                                                            CameraPosition(
                                                              target: LatLng(
                                                                  double.parse(model
                                                                      .lat ??
                                                                      "37.7749"),
                                                                  double.parse(model
                                                                      .long ??
                                                                      "-122.4194")),
                                                              zoom: 14.0,
                                                            ),
                                                          )*/
                                                        Center(
                                                      child: Container(
                                                        height: 120,
                                                        width:
                                                            300, // Adjust width as needed
                                                        color: Colors.white,
                                                        child: Stack(
                                                          children: [
                                                            Positioned(
                                                              bottom: 8,
                                                              left: 8,
                                                              child: RichText(
                                                                text:
                                                                    const TextSpan(
                                                                  style: TextStyle(
                                                                      fontSize:
                                                                          20,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold),
                                                                  children: [
                                                                    TextSpan(
                                                                        text:
                                                                            'G',
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.blue)),
                                                                    TextSpan(
                                                                        text:
                                                                            'o',
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.red)),
                                                                    TextSpan(
                                                                        text:
                                                                            'o',
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.yellow)),
                                                                    TextSpan(
                                                                        text:
                                                                            'g',
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.blue)),
                                                                    TextSpan(
                                                                        text:
                                                                            'l',
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.green)),
                                                                    TextSpan(
                                                                        text:
                                                                            'e',
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.red)),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  )),
                                            ))
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 2.h,
                                      ),
                                    ],
                                  ),

                                  // Expanded(
                                  //     child: TabBarView(
                                  //         physics:
                                  //             const NeverScrollableScrollPhysics(),
                                  //         controller: tabController,
                                  //         children: [
                                  //     // ListView.builder(
                                  //       //     shrinkWrap: true,
                                  //       //     itemCount: scheduleController
                                  //       //         .eventLogsList.length,
                                  //       //     itemBuilder: (context, index) {
                                  //       //       EventLogsModel model =
                                  //       //           scheduleController
                                  //       //               .eventLogsList[index];

                                  //       //       return InkWell(
                                  //       //         onTap: () {
                                  //       //           // Get.toNamed(
                                  //       //           //     Routes.reportIssueScreen);
                                  //       //         },
                                  //       //         child: Container(
                                  //       //           padding:
                                  //       //               const EdgeInsets.symmetric(
                                  //       //                   horizontal: 15,
                                  //       //                   vertical: 8),
                                  //       //           margin: const EdgeInsets.only(
                                  //       //               bottom: 10),
                                  //       //           decoration: BoxDecoration(
                                  //       //               color: index.isEven
                                  //       //                   ? whiteColor
                                  //       //                       .withAlpha(30)
                                  //       //                   : Colors.transparent,
                                  //       //               border: Border.all(
                                  //       //                   color: whiteColor
                                  //       //                       .withAlpha(30),
                                  //       //                   width: 1.5),
                                  //       //               borderRadius:
                                  //       //                   BorderRadius.circular(
                                  //       //                       5)),
                                  //       //           child: Column(
                                  //       //             crossAxisAlignment:
                                  //       //                 CrossAxisAlignment.start,
                                  //       //             children: [
                                  //       //               CustomText(
                                  //       //                 text: model.description ??
                                  //       //                     '',
                                  //       //                 textColor: whiteColor,
                                  //       //                 fontWeight:
                                  //       //                     FontWeight.w400,
                                  //       //                 textSize: 10,
                                  //       //               ),
                                  //       //               const SizedBox(height: 2),
                                  //       //               CustomText(
                                  //       //                 text:
                                  //       //                     '${model.description ?? ''} by ${model.actionByUserName ?? ''}',
                                  //       //                 textColor: whiteColor,
                                  //       //                 fontWeight:
                                  //       //                     FontWeight.w300,
                                  //       //                 textSize: 9,
                                  //       //               ),
                                  //       //               SizedBox(
                                  //       //                 height: 1.h,
                                  //       //               ),
                                  //       //               Row(
                                  //       //                 children: [
                                  //       //                   /* CustomText(
                                  //       //                     text:
                                  //       //                         model.userName ??
                                  //       //                             '',
                                  //       //                     textColor: greenColor,
                                  //       //                     fontWeight:
                                  //       //                         FontWeight.w300,
                                  //       //                     textSize: 8,
                                  //       //                   ),*/
                                  //       //                   CustomText(
                                  //       //                     text: model
                                  //       //                             .actionByUserName ??
                                  //       //                         '',
                                  //       //                     textColor: greenColor,
                                  //       //                     fontWeight:
                                  //       //                         FontWeight.w300,
                                  //       //                     textSize: 10,
                                  //       //                   ),
                                  //       //                   Expanded(
                                  //       //                     child: Row(
                                  //       //                       crossAxisAlignment:
                                  //       //                           CrossAxisAlignment
                                  //       //                               .start,
                                  //       //                       mainAxisAlignment:
                                  //       //                           MainAxisAlignment
                                  //       //                               .end,
                                  //       //                       children: [
                                  //       //                         CustomText(
                                  //       //                           text:
                                  //       //                               'Activity Time:  ',
                                  //       //                           textColor:
                                  //       //                               whiteColor
                                  //       //                                   .withAlpha(
                                  //       //                                       90),
                                  //       //                           fontWeight:
                                  //       //                               FontWeight
                                  //       //                                   .w300,
                                  //       //                           textSize: 9,
                                  //       //                         ),
                                  //       //                         Flexible(
                                  //       //                           child:
                                  //       //                               CustomText(
                                  //       //                             maxlines: 1,
                                  //       //                             overflow:
                                  //       //                                 TextOverflow
                                  //       //                                     .ellipsis,
                                  //       //                             text: model.activityTime !=
                                  //       //                                     null
                                  //       //                                 ? CustomWidgets.utcToTimezoneWithDate(
                                  //       //                                     model.activityTime ??
                                  //       //                                         "",
                                  //       //                                     model.eventTimeZone ??
                                  //       //                                         "")
                                  //       //                                 : 'N/A',
                                  //       //                             textAlign:
                                  //       //                                 TextAlign
                                  //       //                                     .end,
                                  //       //                             textColor:
                                  //       //                                 whiteColor,
                                  //       //                             fontWeight:
                                  //       //                                 FontWeight
                                  //       //                                     .w300,
                                  //       //                             textSize: 9,
                                  //       //                           ),
                                  //       //                         ),
                                  //       //                       ],
                                  //       //                     ),
                                  //       //                   ),
                                  //       //                 ],
                                  //       //               )
                                  //       //             ],
                                  //       //           ),
                                  //       //         ),
                                  //       //       );
                                  //       //     })

                                  //     ]))
                                ],
                              ),
                            ))
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  void _showDialogLogHours(
      BuildContext context, ContractorSidePositionModel model) {
    // Store initial values when dialog opens to detect changes
    final Map<String, String> initialValues = {
      'actualStart': model.contractorActualStart != null
          ? CustomWidgets.utcToTimezone(
              model.contractorActualStart ?? "", model.eventTimeZone ?? "")
          : '',
      'actualEnd': model.contractorActualEnd != null
          ? CustomWidgets.utcToTimezone(
              model.contractorActualEnd ?? "", model.eventTimeZone ?? "")
          : '',
      'afterFirstBreakIn': model.contractorAfterFirstBreakIn != null
          ? CustomWidgets.utcToTimezone(model.contractorAfterFirstBreakIn ?? "",
              model.eventTimeZone ?? "")
          : '',
      'afterSecondBreakIn': model.contractorAfterSecondBreakIn != null
          ? CustomWidgets.utcToTimezone(
              model.contractorAfterSecondBreakIn ?? "",
              model.eventTimeZone ?? "")
          : '',
      'firstBreak': model.contractorFirstBreak != null
          ? CustomWidgets.utcToTimezone(
              model.contractorFirstBreak ?? "", model.eventTimeZone ?? "")
          : '',
      'secondBreak': model.contractorSecondBreak != null
          ? CustomWidgets.utcToTimezone(
              model.contractorSecondBreak ?? "", model.eventTimeZone ?? "")
          : '',
    };

    showDialog(
      context: context,
      builder: (context) {
        bool isEdited = false;
        String? fieldEdited;
        return AlertDialog(
          contentPadding: const EdgeInsets.all(16.0),
          backgroundColor: blackColor,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: pinkColor),
            borderRadius: BorderRadius.circular(16),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CustomText(
                  text: 'Log Hours',
                  textColor: whiteColor,
                  fontWeight: FontWeight.bold,
                  textSize: 12,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: blackColor, // Slightly lighter dark
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: pinkColor), // Green border
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text(
                      //   'Florist (first\'s second event)',
                      //   style: TextStyle(
                      //     color: Colors.green,
                      //     fontWeight: FontWeight.bold,
                      //   ),
                      // ),
                      Text.rich(TextSpan(children: [
                        TextSpan(
                            text: "${model.positionName ?? ""}"
                                "${model.positionOrder != null && model.positionOrder != 0 ? " -${model.positionOrder}" : ""}",
                            style:
                                TextStyle(color: whiteColor, fontSize: 11.sp)),
                        TextSpan(
                            text: " | ",
                            style:
                                TextStyle(color: pinkColor, fontSize: 14.sp)),
                        TextSpan(
                            text: "${model.eventName}",
                            style: TextStyle(color: nameColor, fontSize: 11.sp))
                      ])),
                      const SizedBox(height: 4),
                      CustomText(
                        text:
                            'Client: ${model.clientName}\nShowPhaze Lead: ${model.coordinatorName ?? "N/A"}',
                        textColor: whiteColor,
                        textSize: 10,
                      ),
                      const SizedBox(height: 8),
                      CustomText(
                        text:
                            "${CustomWidgets.utcToTimezoneWithDate(model.startDate ?? "", model.eventTimeZone ?? "")} ${CustomWidgets.utcToTimezone(model.timeIn ?? "", model.eventTimeZone ?? "")} - ${CustomWidgets.utcToTimezone(model.timeOut ?? "", model.eventTimeZone ?? "")}",
                        fontWeight: FontWeight.w600,
                        textColor: Colors.white,
                        textSize: 10,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildTimeField(
                          'Actual Start',
                          scheduleController.actualStartController,
                          nameColor,
                          model,
                          isStartTime: false,
                          otherTimeController:
                              scheduleController.actualEndController),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildTimeField(
                          'First Break',
                          scheduleController.firstBreakController,
                          whiteColor,
                          model),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildTimeField(
                          'First Break In',
                          scheduleController.afterFirstBreakInController,
                          whiteColor,
                          model),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildTimeField(
                          'Second Break',
                          scheduleController.secondBreakController,
                          whiteColor,
                          model),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: _buildTimeField(
                          'Second Break In',
                          scheduleController.afterSecondBreakInController,
                          whiteColor,
                          model),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildTimeField(
                          'Actual End',
                          scheduleController.actualEndController,
                          nameColor,
                          model,
                          isStartTime: true,
                          otherTimeController:
                              scheduleController.actualStartController),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomButton(
                    onTap: () {
                      // Check if any field that had an initial value is being changed
                      // If a field had a value initially and is now different, show reason dialog
                      bool hasChangedPreviouslyFilledField = false;

                      // Check actualStart
                      if (scheduleController.actualStartController.text
                              .trim()
                              .isNotEmpty &&
                          initialValues['actualStart']!.isNotEmpty &&
                          scheduleController.actualStartController.text
                                  .trim() !=
                              initialValues['actualStart']) {
                        hasChangedPreviouslyFilledField = true;
                      }
                      // Check actualEnd
                      else if (scheduleController.actualEndController.text
                              .trim()
                              .isNotEmpty &&
                          initialValues['actualEnd']!.isNotEmpty &&
                          scheduleController.actualEndController.text.trim() !=
                              initialValues['actualEnd']) {
                        hasChangedPreviouslyFilledField = true;
                      }
                      // Check afterFirstBreakIn
                      else if (scheduleController
                              .afterFirstBreakInController.text
                              .trim()
                              .isNotEmpty &&
                          initialValues['afterFirstBreakIn']!.isNotEmpty &&
                          scheduleController.afterFirstBreakInController.text
                                  .trim() !=
                              initialValues['afterFirstBreakIn']) {
                        hasChangedPreviouslyFilledField = true;
                      }
                      // Check afterSecondBreakIn
                      else if (scheduleController
                              .afterSecondBreakInController.text
                              .trim()
                              .isNotEmpty &&
                          initialValues['afterSecondBreakIn']!.isNotEmpty &&
                          scheduleController.afterSecondBreakInController.text
                                  .trim() !=
                              initialValues['afterSecondBreakIn']) {
                        hasChangedPreviouslyFilledField = true;
                      }
                      // Check firstBreak
                      else if (scheduleController.firstBreakController.text
                              .trim()
                              .isNotEmpty &&
                          initialValues['firstBreak']!.isNotEmpty &&
                          scheduleController.firstBreakController.text.trim() !=
                              initialValues['firstBreak']) {
                        hasChangedPreviouslyFilledField = true;
                      }
                      // Check secondBreak
                      else if (scheduleController.secondBreakController.text
                              .trim()
                              .isNotEmpty &&
                          initialValues['secondBreak']!.isNotEmpty &&
                          scheduleController.secondBreakController.text
                                  .trim() !=
                              initialValues['secondBreak']) {
                        hasChangedPreviouslyFilledField = true;
                      }

                      if (hasChangedPreviouslyFilledField) {
                        // Show reason dialog because a previously filled field is being changed
                        isEdited = true;
                        scheduleController.reasonController.clear();
                        _showReasonDialog(model, isEdited: isEdited);
                      } else {
                        Get.back();
                        hitAddLogHoursApi(model, isEdited);
                      }
                    },
                    color: pinkColor,
                    title: "Save"),
              ],
            ),
          ),
        );
      },
    );
  }

  hitAddLogHoursApi(
      ContractorSidePositionModel positionsDetails, bool? isEdited) async {
    // Check if all required fields are filled
    Map previousValues = {};
    Map updatedValues = {};

    // Check if at least one field is filled
    bool anyFieldFilled = scheduleController.actualStartController.text
            .trim()
            .isNotEmpty ||
        scheduleController.actualEndController.text.trim().isNotEmpty ||
        scheduleController.afterFirstBreakInController.text.trim().isNotEmpty ||
        scheduleController.firstBreakController.text.trim().isNotEmpty ||
        scheduleController.afterSecondBreakInController.text
            .trim()
            .isNotEmpty ||
        scheduleController.secondBreakController.text.trim().isNotEmpty;

    if (!anyFieldFilled) {
      CustomWidgets.errorSnackBar(content: "Please select any field");
      return;
    }
    // if (positionsDetails.contractorActualStart.toString().isNotEmpty ||
    //     positionsDetails.contractorActualEnd.toString().isNotEmpty ||
    //     positionsDetails.contractorAfterFirstBreakIn.toString().isNotEmpty ||
    //     positionsDetails.contractorAfterSecondBreakIn.toString().isNotEmpty ||
    //     positionsDetails.contractorFirstBreak.toString().isNotEmpty ||
    //     positionsDetails.contractorSecondBreak.toString().isNotEmpty) {
    //   isEdited = true;
    // }

    // if (otControllers[index].text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please select OT time");
    //   return;
    // }
    // if (dtControllers[index].text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please select DT time");
    //   return;
    // }

    // Create a map to store the updated position data including new additional details
    var now = DateTime.parse(positionsDetails.startDate!);
    // log("Date: $now");
    // final timeFormat = DateFormat.jm();

    var map = {
      "id": scheduleController.positionId.value ?? "",
      "actualStart":
          scheduleController.actualStartController.text.trim().isEmpty
              ? ""
              : CustomWidgets.convertToUtc(
                  scheduleController.actualStartController.text.trim(),
                  now,
                  positionsDetails.eventTimeZone!),
      "actualEnd": scheduleController.actualEndController.text.trim().isEmpty
          ? ""
          : CustomWidgets.convertToUtc(
              scheduleController.actualEndController.text.trim(),
              now,
              positionsDetails.eventTimeZone!),
      "contractor_actualStart":
          scheduleController.actualStartController.text.trim().isEmpty
              ? ""
              : CustomWidgets.convertToUtc(
                  scheduleController.actualStartController.text,
                  now,
                  positionsDetails.eventTimeZone!),
      "contractor_actualEnd":
          scheduleController.actualEndController.text.trim().isEmpty
              ? ""
              : CustomWidgets.convertToUtc(
                  scheduleController.actualEndController.text,
                  now,
                  positionsDetails.eventTimeZone!),
      "afterFirstBreakIn":
          scheduleController.afterFirstBreakInController.text.trim().isEmpty
              ? ""
              : CustomWidgets.convertToUtc(
                  scheduleController.afterFirstBreakInController.text.trim(),
                  now,
                  positionsDetails.eventTimeZone!),
      "contractor_afterFirstBreakIn":
          scheduleController.afterFirstBreakInController.text.trim().isEmpty
              ? ""
              : CustomWidgets.convertToUtc(
                  scheduleController.afterFirstBreakInController.text.trim(),
                  now,
                  positionsDetails.eventTimeZone!),
      "firstBreak": scheduleController.firstBreakController.text.trim().isEmpty
          ? ""
          : CustomWidgets.convertToUtc(
              scheduleController.firstBreakController.text.trim(),
              now,
              positionsDetails.eventTimeZone!),
      "contractor_firstBreak":
          scheduleController.firstBreakController.text.trim().isEmpty
              ? ""
              : CustomWidgets.convertToUtc(
                  scheduleController.firstBreakController.text.trim(),
                  now,
                  positionsDetails.eventTimeZone!),
      "afterSecondBreakIn":
          scheduleController.afterSecondBreakInController.text.trim().isEmpty
              ? ""
              : CustomWidgets.convertToUtc(
                  scheduleController.afterSecondBreakInController.text.trim(),
                  now,
                  positionsDetails.eventTimeZone!),
      "contractor_afterSecondBreakIn":
          scheduleController.afterSecondBreakInController.text.trim().isEmpty
              ? ""
              : CustomWidgets.convertToUtc(
                  scheduleController.afterSecondBreakInController.text.trim(),
                  now,
                  positionsDetails.eventTimeZone!),
      "secondBreak":
          scheduleController.secondBreakController.text.trim().isEmpty
              ? ""
              : CustomWidgets.convertToUtc(
                  scheduleController.secondBreakController.text.trim(),
                  now,
                  positionsDetails.eventTimeZone!),
      "contractor_secondBreak":
          scheduleController.secondBreakController.text.trim().isEmpty
              ? ""
              : CustomWidgets.convertToUtc(
                  scheduleController.secondBreakController.text.trim(),
                  now,
                  positionsDetails.eventTimeZone!),
    };
    if (isEdited == true) {
      map['reason'] = scheduleController.reasonController.text.trim();
    }
    // log("Data Loaded: $map");
    String url = isEdited == true
        ? ApiUrls.updatePositionContractorSide
        : ApiUrls.addPositionContractorSide;

    CustomWidgets.showLoader();
    // Make a PUT request to the API to update the position data
    await DioClient()
        .put(
      "$url/${scheduleController.sessionId.value}",
      map,
    )
        .then((value) async {
      // Hide the loader
      Get.back();

      // Check if the update was successful
      if (value != null) {
        // Add log entries to track changes made to the position data
        UserModel userModel = Get.find<Storage>().restoreUserData();
        // Map updatedValues = {
        // "actualStart":"",
        // "actualEnd": "",

        // "afterFirstBreakIn": "",
        // "firstBreak": "",
        // "afterSecondBreakIn": ,
        // "secondBreak": ,
        // };
        // CustomWidgets.successSnackBar(content: "Position updated successfully");

        // Log API call to record the updates
        Map<String, dynamic> previous = {
          "actualStart": positionsDetails.actualStart,
          "actualEnd": positionsDetails.actualEnd,
          "contractor_actualStart": positionsDetails.contractorActualStart,
          "contractor_actualEnd": positionsDetails.contractorActualEnd,
          "afterFirstBreakIn": positionsDetails.afterFirstBreakIn,
          "contractor_afterFirstBreakIn":
              positionsDetails.contractorAfterFirstBreakIn,
          "firstBreak": positionsDetails.firstBreak,
          "contractor_firstBreak": positionsDetails.contractorFirstBreak,
          "afterSecondBreakIn": positionsDetails.afterSecondBreakIn,
          "contractor_afterSecondBreakIn":
              positionsDetails.contractorAfterSecondBreakIn,
          "secondBreak": positionsDetails.secondBreak,
          "contractor_secondBreak": positionsDetails.contractorSecondBreak,
          "mealPenalty": positionsDetails.mealPenalty,
        };
        Map<String, dynamic> updated = {
          "actualStart":
              scheduleController.actualStartController.text.trim().isEmpty
                  ? ""
                  : CustomWidgets.convertToUtc(
                      scheduleController.actualStartController.text.trim(),
                      now,
                      positionsDetails.eventTimeZone ?? ""),
          "actualEnd":
              scheduleController.actualEndController.text.trim().isEmpty
                  ? ""
                  : CustomWidgets.convertToUtc(
                      scheduleController.actualEndController.text.trim(),
                      now,
                      positionsDetails.eventTimeZone ?? ""),
          "contractor_actualStart":
              scheduleController.actualStartController.text.trim().isEmpty
                  ? ""
                  : CustomWidgets.convertToUtc(
                      scheduleController.actualStartController.text,
                      now,
                      positionsDetails.eventTimeZone ?? ""),
          "contractor_actualEnd":
              scheduleController.actualEndController.text.trim().isEmpty
                  ? ""
                  : CustomWidgets.convertToUtc(
                      scheduleController.actualEndController.text,
                      now,
                      positionsDetails.eventTimeZone ?? ""),
          "afterFirstBreakIn": scheduleController
                  .afterFirstBreakInController.text
                  .trim()
                  .isEmpty
              ? ""
              : CustomWidgets.convertToUtc(
                  scheduleController.afterFirstBreakInController.text.trim(),
                  now,
                  positionsDetails.eventTimeZone ?? ""),
          "contractor_afterFirstBreakIn": scheduleController
                  .afterFirstBreakInController.text
                  .trim()
                  .isEmpty
              ? ""
              : CustomWidgets.convertToUtc(
                  scheduleController.afterFirstBreakInController.text.trim(),
                  now,
                  positionsDetails.eventTimeZone ?? ""),
          "firstBreak":
              scheduleController.firstBreakController.text.trim().isEmpty
                  ? ""
                  : CustomWidgets.convertToUtc(
                      scheduleController.firstBreakController.text.trim(),
                      now,
                      positionsDetails.eventTimeZone ?? ""),
          "contractor_firstBreak":
              scheduleController.firstBreakController.text.trim().isEmpty
                  ? ""
                  : CustomWidgets.convertToUtc(
                      scheduleController.firstBreakController.text.trim(),
                      now,
                      positionsDetails.eventTimeZone ?? ""),
          "afterSecondBreakIn": scheduleController
                  .afterSecondBreakInController.text
                  .trim()
                  .isEmpty
              ? ""
              : CustomWidgets.convertToUtc(
                  scheduleController.afterSecondBreakInController.text.trim(),
                  now,
                  positionsDetails.eventTimeZone ?? ""),
          "contractor_afterSecondBreakIn": scheduleController
                  .afterSecondBreakInController.text
                  .trim()
                  .isEmpty
              ? ""
              : CustomWidgets.convertToUtc(
                  scheduleController.afterSecondBreakInController.text.trim(),
                  now,
                  positionsDetails.eventTimeZone ?? ""),
          "secondBreak":
              scheduleController.secondBreakController.text.trim().isEmpty
                  ? ""
                  : CustomWidgets.convertToUtc(
                      scheduleController.secondBreakController.text.trim(),
                      now,
                      positionsDetails.eventTimeZone ?? ""),
          "contractor_secondBreak":
              scheduleController.secondBreakController.text.trim().isEmpty
                  ? ""
                  : CustomWidgets.convertToUtc(
                      scheduleController.secondBreakController.text.trim(),
                      now,
                      positionsDetails.eventTimeZone ?? ""),
        };
        Map<String, dynamic> changedFields =
            getChangedFields(previous: previous, updated: updated);
        changedFields['previousValues']["id"] =
            scheduleController.positionId.value;
        changedFields['previousValues']["sessionId"] =
            scheduleController.sessionId.value;
        changedFields['previousValues']["name"] = positionsDetails.positionName;
        changedFields['updatedValues']["id"] =
            scheduleController.positionId.value;
        changedFields['updatedValues']["name"] = positionsDetails.positionName;
        changedFields['updatedValues']["sessionId"] =
            scheduleController.sessionId.value;
        if (changedFields["previousValues"].isNotEmpty) {
          await DioClient().put(
              "${ApiUrls.addEditLogV2}/${scheduleController.eventId.value}", {
            "logData": [
              {
                "actionById": userModel.id,
                "description":
                    "${positionsDetails.positionName} position data has been updated",
                "eventId": scheduleController.eventId.value,
                "positionId": scheduleController.positionId.value,
                "sessionId": scheduleController.sessionId.value,
                ...changedFields,
              }
            ]
          });
        }
        // await DioClient().put(
        //   "${ApiUrls.addEditLog}/${scheduleController.eventId.value}",
        //   {
        //     "actionById": userModel.id,
        //     "positionId": scheduleController.positionId.value ?? "",
        //     "description":
        //         "${positionsDetails.positionName} position data has been updated",
        //     "previousValues": {},
        //     "sessionId": scheduleController.sessionId.value ?? "",
        //     "updatedValues": {}
        //   },
        // );

        // Display success message
        // submittedEventsController.hitGetSessionPositions(id ?? '');
        // Future.wait<void>([
        //   scheduleController.hitGetScheduleDetailApi(),
        //   scheduleController.hitGetPositionContractorSideApi(),
        // ]).then((value) {
        //   scheduleController.update();
        // }).catchError((error) {
        //   log("Error$error");
        // });
        scheduleController.hitGetScheduleDetailApi();
        scheduleController.hitGetPositionContractorSideApi();

        // Get.back();
      }
    });
  }

  Map<String, dynamic> getChangedFields({
    required Map<String, dynamic> previous,
    required Map<String, dynamic> updated,
  }) {
    Map<String, dynamic> previousChanges = {};
    Map<String, dynamic> updatedChanges = {};

    final displayFormat = DateFormat('hh:mm a');

    updated.forEach((key, newValue) {
      final oldValue = previous[key];
      if (newValue == null || (newValue is String && newValue.trim().isEmpty)) {
        return;
      }

      // Check if the value is a UTC timestamp
      if (key.contains("actual") ||
          key.contains("Break") ||
          key.contains("In") ||
          key.contains("Out")) {
        // If both are not empty
        if ((oldValue?.toString().isNotEmpty ?? false) &&
            (newValue?.toString().isNotEmpty ?? false)) {
          final oldFormatted = displayFormat.format(DateTime.parse(oldValue));
          final newFormatted = displayFormat.format(DateTime.parse(newValue));

          if (oldFormatted != newFormatted) {
            previousChanges[key] = oldValue;
            updatedChanges[key] = newValue;
          }
        } else if (oldValue != newValue) {
          // One is null/empty, one is not
          previousChanges[key] = oldValue;
          updatedChanges[key] = newValue;
        }
      } else {
        // Non-time fields (like OT, DT, notes, etc.)
        if (_areValuesDifferent(oldValue, newValue)) {
          previousChanges[key] = oldValue;
          updatedChanges[key] = newValue;
        }
      }
    });

    return {
      "previousValues": previousChanges,
      "updatedValues": updatedChanges,
    };
  }

  bool _areValuesDifferent(dynamic oldValue, dynamic newValue) {
    if (oldValue == null || newValue == null) {
      return oldValue != newValue;
    }

    // Compare dates using UTC normalized time
    if (oldValue is String && newValue is String) {
      DateTime? oldDate = DateTime.tryParse(oldValue)?.toUtc();
      DateTime? newDate = DateTime.tryParse(newValue)?.toUtc();

      if (oldDate != null && newDate != null) {
        return oldDate.compareTo(newDate) !=
            0; // use compareTo instead of isAtSameMomentAs
      }
    }

    // Regular comparison
    return oldValue != newValue;
  }

  Widget _buildTimeField(String label, TextEditingController controller,
      Color color, ContractorSidePositionModel model,
      {bool? isStartTime, TextEditingController? otherTimeController}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: label,
          textSize: 12,
          textColor: color,
        ),
        const SizedBox(height: 4),
        CustomTextField(
          controller: controller,
          hintText: 'hh:mm aa',
          borderColor: pinkColor,
          readOnly: true,
          onTap: () {
            scheduleController.update();

            if (scheduleController.contractorType.value == "w2") {
              _selectTimeForW2(context, controller,
                  otherTimeController: otherTimeController,
                  isStartTime: isStartTime ?? true,
                  data: model,
                  timeZone: model.eventTimeZone);
            } else {
              _selectTime(context, controller);
            }
            return null;
          },
        ),
      ],
    );
  }

  Future<void> _selectTime(
      BuildContext context, TextEditingController timeController) async {
    // TimeOfDay? pickedTime = await showIntervalTimePicker(
    //   interval: 30,
    //   context: context,
    //   initialTime: TimeOfDay.now(),
    //   visibleStep: VisibleStep.thirtieths,
    // );
    final TimeOfDay? pickedTime =
        await timePickerDialog(initialTime: TimeOfDay.now());

    if (pickedTime != null) {
      final now = DateTime.now();
      final dt = DateTime(
          now.year, now.month, now.day, pickedTime.hour, pickedTime.minute);
      final format = DateFormat.jm();
      timeController.text = format.format(dt);
      log("Selected time: ${timeController.text}");
    }
  }

  Future<void> _selectTimeForW2(
      BuildContext context, TextEditingController timeController,
      {TextEditingController? otherTimeController,
      bool isStartTime = true,
      ContractorSidePositionModel? data,
      String? timeZone}) async {
    // TimeOfDay? pickedTime = await showIntervalTimePicker(
    //   interval: 30,
    //   context: context,
    //   initialTime: TimeOfDay.now(),
    //   visibleStep: VisibleStep.thirtieths,
    // );
    final TimeOfDay? pickedTime =
        await timePickerDialog(initialTime: TimeOfDay.now());

    if (pickedTime != null) {
      final now = DateTime.now();
      final selectedTime = DateTime(
          now.year, now.month, now.day, pickedTime.hour, pickedTime.minute);
      final format = DateFormat.jm();
      timeController.text = format.format(selectedTime);

      if (otherTimeController != null && otherTimeController.text.isNotEmpty) {
        final otherTimeString =
            otherTimeController.text.trim().replaceAll(RegExp(r'\s+'), ' ');
        final timeFormat = DateFormat("hh:mm a");

        final parsedTime = timeFormat.parse(otherTimeString);
        final now = DateTime.now();
        final otherDateTime = DateTime(
          now.year,
          now.month,
          now.day,
          parsedTime.hour,
          parsedTime.minute,
        );

        final differenceInHours = isStartTime
            ? otherDateTime.difference(selectedTime).inHours.abs()
            : selectedTime.difference(otherDateTime).inHours.abs();

        // if (differenceInHours >= 16) {
        //   showDialog(
        //     context: Get.context!,
        //     builder: (_) => AlertDialog(
        //       contentPadding: EdgeInsets.zero,
        //       insetPadding: EdgeInsets.zero,
        //       backgroundColor: Colors.black,
        //       content: Container(
        //         width: double.infinity,
        //         height: 25.h,
        //         margin: const EdgeInsets.all(15),
        //         decoration: BoxDecoration(
        //             color: blackColor,
        //             borderRadius: BorderRadius.circular(6),
        //             border: Border.all(color: pinkColor, width: 1)),
        //         padding: const EdgeInsets.all(15),
        //         child: Column(
        //           children: [
        //             const CustomText(
        //               text: "Alert",
        //               textColor: whiteColor,
        //             ),
        //             SizedBox(
        //               height: 2.h,
        //             ),
        //             const CustomText(
        //               text:
        //                   "For W2 contractors, the maximum shift duration is 16 hours.",
        //               textColor: whiteColor,
        //               textAlign: TextAlign.center,
        //               textSize: 12,
        //             ),
        //             SizedBox(
        //               height: 2.5.h,
        //             ),
        //             Row(
        //               children: [
        //                 Expanded(
        //                     child: Padding(
        //                   padding: EdgeInsets.symmetric(
        //                       horizontal: isTab() ? 10.w : 15.w),
        //                   child: CustomStrokeBtn(
        //                       onTap: () {
        //                         Get.back();
        //                         if (isStartTime) {
        //                           timeController.text =
        //                               CustomWidgets.utcToTimezone(
        //                                   data?.contractorActualEnd?.trim() ??
        //                                       '',
        //                                   timeZone!);
        //                         } else {
        //                           timeController.text =
        //                               CustomWidgets.utcToTimezone(
        //                                   data?.contractorActualStart?.trim() ??
        //                                       '',
        //                                   timeZone!);
        //                         }
        //                         // timeController.clear();
        //                       },
        //                       title: "Close"),
        //                 ))
        //               ],
        //             )
        //           ],
        //         ),
        //       ),
        //     ),
        //   );
        // }
      }
    }
  }

  void _showDialog() {
    TextEditingController controller = TextEditingController();

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          // height: 38.h,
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
                text: "Report An Issue",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomTextField(
                controller: controller,
                heading: "Please enter your issue:",
                hintText: "Please report your issue here...",
                maxLines: 4,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () async {
                            if (controller.text.toString().isEmpty) {
                              return;
                            }
                            UserModel userModel =
                                Get.find<Storage>().restoreUserData();
                            var map = {
                              "contractorId": userModel.id ?? "",
                              "contractorMessage": controller.text.trim()
                            };
                            CustomWidgets.showLoader();
                            await DioClient()
                                .put(
                                    "${ApiUrls.addIssues}?sessionId=${scheduleController.sessionId.value}&positionId=${scheduleController.positionId.value}",
                                    map)
                                .then((value) {
                              Get.back();
                              if (value != null) {
                                if (value.statusCode == 200) {
                                  Get.back();
                                  CustomWidgets.successSnackBar(
                                      content: "Issue Reported");
                                }
                              }
                            });
                          },
                          color: redColor,
                          title: "Report Issue")),
                  SizedBox(
                    width: 2.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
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
  }

  void _showReasonDialog(ContractorSidePositionModel model, {bool? isEdited}) {
    // TextEditingController controller = TextEditingController();

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 38.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              const CustomText(
                text: "Reason for the changes",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomTextField(
                controller: scheduleController.reasonController,
                heading: "Please enter your reason:",
                hintText: "State your reason here, within 200 characters",
                maxLines: 4,
              ),
              SizedBox(
                height: 2.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomButton(
                          onTap: () {
                            if (scheduleController.reasonController.text
                                .trim()
                                .isEmpty) {
                              CustomWidgets.errorSnackBar(
                                  content: "Reason is Required");
                              return;
                            } else {
                              Get.back();
                              Get.back();
                              hitAddLogHoursApi(model, isEdited);
                            }
                          },
                          color: pinkColor,
                          title: "Save")),
                  SizedBox(
                    width: 2.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                          onTap: () {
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
  }
}

class MapUtils {
  static Future<void> openMap(String latitude, String longitude) async {
    if (latitude == "37.7749" || longitude == "-122.4194") {
      CustomWidgets.successSnackBar(content: "Location coordinates not found.");
      return;
    }
    String googleMapsUrl =
        "https://www.google.com/maps/search/?api=1&query=$latitude,$longitude";

    if (await canLaunch(googleMapsUrl)) {
      await launch(googleMapsUrl);
    } else {
      throw 'Could not open the map.';
    }
  }
}
