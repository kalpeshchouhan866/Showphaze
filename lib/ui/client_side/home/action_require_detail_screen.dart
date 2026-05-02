import 'dart:developer';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart' hide Terms;
import 'package:intl/intl.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/utils/calculationInbackgroundTask.dart';
import 'package:showphaze/network/model/content_model.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/network/model/session_positions_model.dart'
    hide Terms;
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/utils/calculator.dart';
import 'package:showphaze/ui/client_side/home/controller/client_config_controller.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/ui/client_side/home/widgets/client_estimate_detail_tab.dart';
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
import '../../../network/model/new_request_detail_model.dart';
import 'package:dio/dio.dart' as Dio;
import '../../../network/client/api_url.dart';
import '../../../network/client/dio_client.dart';
import '../../../network/model/common_models/single_model.dart';
import 'package:showphaze/widgets/custom_background_container.dart';

import '../../admin/widget/admin_client_detail_widget.dart';

class ActionRequireDetailScreen extends StatefulWidget {
  const ActionRequireDetailScreen({super.key});

  @override
  State<ActionRequireDetailScreen> createState() =>
      _ActionRequireDetailScreenState();
}

class _ActionRequireDetailScreenState extends State<ActionRequireDetailScreen>
    with TickerProviderStateMixin {
  late TabController tabController, tabController1;
  final submittedEventsController = Get.put(SubmittedEventsController());
  final onboardingController = Get.put(OnboardingController());

  final clientConfigController = Get.put(ClientConfigController());
  final notesController = Get.find<NotesController>();
  final notesMessageController = Get.put(NotesMessageController());
  final searchController = TextEditingController();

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

  String sId = "";
  String roomId = "";

  @override
  void initState() {
    tabController = TabController(length: 3, vsync: this);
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
    clientConfigController.initializeTabController();
    // NewRequestDetailModel event = NewRequestDetailModel();
    sId = Get.arguments as String;
    initalizeData();
    super.initState();
  }

  void initalizeData() async {
    await submittedEventsController.hitGetActionRequiredDetailApi(sId,
        isEventsTab: false);
    await clientConfigController.hitGetSessionsApi(eventIds: sId);
    await submittedEventsController.hitGetSubmittedEstimateApi(eventId: sId);

    await Future.wait<void>([
      clientConfigController
          .hitGetSubmittedConfiguredEstimateApi(sId, true)
          .then((value) {
        clientConfigController.initializeTabController();
        // submittedEventsController.submittedConfiguredEstimateModel.value =
        //     clientConfigController.submittedConfiguredEstimateModel.value;
        // Add listener to sync tab index with controller
      }),

      clientConfigController.hitGetClientEstimateApi(sId),

      submittedEventsController.hitGetNewRequestEstimateCommentApi(),
      submittedEventsController.hitGetScheduleApi(),
      submittedEventsController.hitGetContentApi(),
      submittedEventsController.hitGetAssignedCoordinatorApi(),
      notesController.hitGetAllNotesCountApi(isLimitUse: false).then((_) {
        notesController.getUnreadNotesCount();
        notesController.getNewAssigneeNotesCount();
      }),
      // notesController.hitGetAssignedUsersOfEventApi(
      //     eventId: submittedEventsController.eventId.value),
      // notesController.getOneOnOneRooms(
      //   eventId: submittedEventsController.eventId.value,
      // ),

      // submittedEventsController.hitGetEventLogsApi(),
      // submittedEventsController.hitGetActionRequiredEventLogsApi(),
    ]).then((value) {
      if (mounted) {
        // notesMessageController
        //     .joinNotesRoom([roomId], submittedEventsController.eventId.value);
        setState(() {});
      }
    }).catchError((error) {
      log("Error $error");
    });
  }

  @override
  void dispose() {
    buildYourEventController.sessionPointOfContactList.clear();
    submittedEventsController.clientCoordinatorList.clear();
    if (clientConfigController.configuredEstimateTabController != null) {
      clientConfigController.configuredEstimateTabController?.dispose();
    }
    clientConfigController.selectedConfigIndex.value = 0;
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

                // final sessionsEstimate =
                //     model.eventData?.sessionsEstimate ?? [];

                // Get current configuration
                // final currentConfig = clientConfigController.currentConfig;

// Filter sessions based on current config's session IDs
                // final configSessionIds = currentConfig?.sessionId ?? [];
                // final filteredSessions = submittedEventsController
                //     .getSessionListForSubmittedEstimate
                //     .where((session) => configSessionIds.contains(session.id))
                //     .toList();
                // double overallRegularEstimate = 0.0;
                // double overallOvertimeEstimate = 0.0;
                // double overallDoubleTimeEstimate = 0.0;
                // clientConfigController.sessionTotals =
                //     filteredSessions.fold<Map<String, Map<String, double>>>(
                //   {},
                //   (acc, session) {
                //     double sessionRegularTotal = 0.0;
                //     double sessionOvertimeTotal = 0.0;
                //     double sessionDoubleTimeTotal = 0.0;

                //     for (var position in (session.positions ?? [])) {
                //       final timeIn = position.timeIn != null
                //           ? CustomWidgets.utcToTimezoneDateAndTime(
                //               position.timeIn,
                //               model.eventData?.eventTimeZone ?? "")
                //           : "";
                //       final timeOut = position.timeOut != null
                //           ? CustomWidgets.utcToTimezoneDateAndTime(
                //               position.timeOut,
                //               model.eventData?.eventTimeZone ?? "")
                //           : "";

                //       final timeDiffData = (position.timeOut != null)
                //           ? Calculator.calculateTimeDiffNew(
                //               timeIn,
                //               timeOut,
                //               position.selectOption ?? "",
                //               terms: model.eventData?.terms,
                //             )
                //           : {};

                //       double timeDiff = (position.timeIn == "TBD" &&
                //               position.timeOut == "TBD")
                //           ? position.numberOfHours?.toDouble() ?? 0
                //           : timeDiffData['timeDiff'] ?? 0.0;

                //       final estimateMap = Calculator.calcEstimateFOROTDT(
                //         model.eventData?.terms ?? Terms(),
                //         (position.estimateAppliedRate != 0)
                //             ? position.estimateAppliedRate
                //             : position.positionData.defaultRate,
                //         timeDiff,
                //         afterFullTime: timeDiffData['afterFullTime'] ?? true,
                //         overT: (position.isHalfdayHours.value ?? false)
                //             ? timeDiffData['overtimeHalfDay'] ?? 0
                //             : timeDiffData['overtime'] ?? 0,
                //         // overtimeForHalfDay:
                //         //     timeDiffData['overtimeHalfDay'] ?? 0,
                //         position: position,
                //       );

                //       overallRegularEstimate += estimateMap["regular"] ?? 0;
                //       overallOvertimeEstimate += estimateMap["overtime"] ?? 0;
                //       overallDoubleTimeEstimate +=
                //           estimateMap["doubleTime"] ?? 0;

                //       sessionRegularTotal += estimateMap["regular"] ?? 0;
                //       sessionOvertimeTotal += estimateMap["overtime"] ?? 0;
                //       sessionDoubleTimeTotal += estimateMap["doubleTime"] ?? 0;
                //     }

                //     final sessionOTDT =
                //         sessionOvertimeTotal + sessionDoubleTimeTotal;
                //     final sessionExcOTDT = sessionRegularTotal - sessionOTDT;
                //     final sessionIncOTDT = sessionRegularTotal;

                //     acc[session.id] = {
                //       "regular": sessionRegularTotal,
                //       "totalOTDT": sessionOTDT,
                //       "totalExcOTDT": sessionExcOTDT,
                //       "totalIncOTDT": sessionIncOTDT,
                //     };

                //     return acc;
                //   },
                // );
                // double totalEstimate = overallRegularEstimate;

                // // double totalEstimate = 0.0;
                // String taxName = model.eventData?.tax?.taxName ?? "";
                // double vatPercentage =
                //     model.eventData?.tax?.taxValue?.toDouble() ?? 0;
                // double vatAmount = ((totalEstimate ?? 0) * vatPercentage) / 100;
                // double grandTotal = (totalEstimate ?? 0) + vatAmount;
                // double totalOTDT =
                //     overallOvertimeEstimate + overallDoubleTimeEstimate;
                // double totalExcOTDT = overallRegularEstimate - totalOTDT;
                // double totalIncOTDT = overallRegularEstimate;
                // clientConfigController.result.value = CalculationResult(
                //     totalOTDT: totalOTDT,
                //     totalIncOTDT: totalIncOTDT,
                //     totalExcOTDT: totalExcOTDT,
                //     vatAmount: vatAmount,
                //     contractorTotal: 0,
                //     totalEstimate: totalEstimate,
                //     estimatedProfit: 0,
                //     grandTotal: grandTotal,
                //     positionEachSessionTotals:
                //         clientConfigController.sessionTotals,
                //     positionWiseOTDTData: {});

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
                                  onTap: (index) {
                                    if (index == 3) {
                                      // submittedEventsController
                                      //     .hitGetActionRequiredEventLogsApi();
                                    }
                                    if (index == 2) {
                                      // submittedEventsController
                                      //     .hitGetScheduleApi();
                                    }
                                  },
                                  indicatorSize: TabBarIndicatorSize.tab,
                                  labelStyle: TextStyle(
                                      fontSize: isTab() ? 8.sp : 8.sp,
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
                                      text: 'Event \nInformation',
                                    ),
                                    Tab(
                                      text: 'Estimate',
                                    ),
                                    Tab(
                                      text: 'Resources',
                                    ),
                                    // Tab(
                                    //   text: 'Events Logs',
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
                                      await submittedEventsController
                                          .hitGetActionRequiredDetailApi(sId);
                                      // await submittedEventsController
                                      //     .hitGetSessionsApi();
                                    },
                                    child: SingleChildScrollView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          (model.eventData?.isEventEditedAfterEstimate ==
                                                      true &&
                                                  model.eventData
                                                          ?.isNewEstimateRequest ==
                                                      false)
                                              ? Container(
                                                  width: double.infinity,
                                                  padding:
                                                      const EdgeInsets.all(4),
                                                  margin: const EdgeInsets.only(
                                                      bottom: 4),
                                                  decoration: BoxDecoration(
                                                    color: pinkColor,
                                                    border: Border.all(
                                                        color: pinkColor),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            5),
                                                  ),
                                                  child: RichText(
                                                    text: TextSpan(
                                                      children: [
                                                        TextSpan(
                                                          text:
                                                              'This event has been edited after generation of this estimate. You can request a fresh estimate from ',
                                                          style: TextStyle(
                                                            color: whiteColor,
                                                            fontSize: isTab()
                                                                ? 5.sp
                                                                : 11.sp,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                        ),
                                                        WidgetSpan(
                                                          alignment:
                                                              PlaceholderAlignment
                                                                  .baseline,
                                                          baseline: TextBaseline
                                                              .alphabetic,
                                                          child: InkWell(
                                                            onTap: () async {
                                                              var map = {
                                                                "isNewEstimateRequest":
                                                                    true,
                                                              };
                                                              await DioClient()
                                                                  .patch(
                                                                      "${ApiUrls.newEstimateRequest}/${submittedEventsController.eventId.value}",
                                                                      map)
                                                                  .then(
                                                                      (value) {
                                                                clientConfigController
                                                                    .sessionsList
                                                                    .refresh();
                                                                submittedEventsController
                                                                    .hitGetActionRequiredDetailApi(
                                                                        sId);
                                                              });
                                                            },
                                                            child: CustomText(
                                                              text: "here",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: isTab()
                                                                  ? 4.sp
                                                                  : 11.sp,
                                                              underline: true,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                )
                                              : const SizedBox.shrink(),
                                          model.eventData
                                                      ?.isNewEstimateRequest ==
                                                  true
                                              ? Container(
                                                  width: double.infinity,
                                                  padding:
                                                      const EdgeInsets.all(4),
                                                  margin: const EdgeInsets.only(
                                                      bottom: 4),
                                                  decoration: BoxDecoration(
                                                    color: pinkColor,
                                                    border: Border.all(
                                                        color: pinkColor),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            5),
                                                  ),
                                                  child: CustomText(
                                                    text:
                                                        "Request for new estimate has been sent.",
                                                    textColor: whiteColor,
                                                    textSize: 7.sp,
                                                  ),
                                                )
                                              : const SizedBox.shrink(),
                                          SizedBox(
                                            height: 1.h,
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              const CustomText(
                                                text: "Event Information",
                                                textColor: whiteColor,
                                                textSize: 15,
                                              ),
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
                                            height: 0.5.h,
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
                                                              .isNotEmpty &&
                                                          part != "")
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
                                                        CustomText(
                                                          text: CustomWidgets
                                                              .formattedStringDateTimeWithFormatIOS(
                                                                  model.eventData
                                                                          ?.eventStart ??
                                                                      "",
                                                                  "E MM/dd/yyyy"),
                                                          textColor: whiteColor,
                                                          textSize: 12,
                                                        ),
                                                      ],
                                                    )),
                                                    Expanded(
                                                        child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment.end,
                                                      children: [
                                                        const CustomText(
                                                          text: "Ends: ",
                                                          textColor: pinkColor,
                                                          textSize: 11,
                                                        ),
                                                        CustomText(
                                                          text: CustomWidgets
                                                              .formattedStringDateTimeWithFormatIOS(
                                                                  model.eventData
                                                                          ?.eventEnd ??
                                                                      "",
                                                                  "E MM/dd/yyyy"),
                                                          textColor: whiteColor,
                                                          textSize: 12,
                                                        ),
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
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                            // flex: 2,
                                                            child: Row(
                                                          children: [
                                                            const CustomText(
                                                              text:
                                                                  "First Name:",
                                                              textColor:
                                                                  pinkColor,
                                                              textSize: 11,
                                                            ),
                                                            Expanded(
                                                              child: CustomText(
                                                                text: model
                                                                        .contactInformationData
                                                                        ?.firstName ??
                                                                    "N/A",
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
                                                              MainAxisAlignment
                                                                  .start,
                                                          children: [
                                                            const CustomText(
                                                              text:
                                                                  "Last Name: ",
                                                              textColor:
                                                                  pinkColor,
                                                              textSize: 11,
                                                            ),
                                                            Expanded(
                                                              child: CustomText(
                                                                text: model
                                                                        .contactInformationData
                                                                        ?.lastName ??
                                                                    "N/A",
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
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Expanded(
                                                            child: Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .start,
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
                                                              text: CustomWidgets
                                                                      .formatMobileNumber(model
                                                                          .contactInformationData
                                                                          ?.mobile) ??
                                                                  "N/A",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 12,
                                                            ),
                                                          ],
                                                        )),
                                                        Expanded(
                                                            child: Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .start,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            const CustomText(
                                                              text: "Emails: ",
                                                              textColor:
                                                                  pinkColor,
                                                              textSize: 11,
                                                            ),
                                                            CustomText(
                                                              text: model
                                                                      .contactInformationData
                                                                      ?.email ??
                                                                  "N/A",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 12,
                                                            ),
                                                          ],
                                                        ))
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: 1.h,
                                                    ),
                                                    if (model.contactInformationData
                                                                ?.company !=
                                                            null &&
                                                        model
                                                            .contactInformationData!
                                                            .company!
                                                            .isNotEmpty)
                                                      Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          const CustomText(
                                                            text:
                                                                "Company Name: ",
                                                            textColor:
                                                                pinkColor,
                                                            textSize: 11,
                                                          ),
                                                          CustomText(
                                                            text: model
                                                                    .contactInformationData
                                                                    ?.company ??
                                                                "N/A",
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 12,
                                                          ),
                                                        ],
                                                      ),
                                                    SizedBox(
                                                      height: 1.h,
                                                    ),
                                                  ])),
                                          if (model.coordinatorData
                                                  ?.isNotEmpty ??
                                              false)
                                            const CustomText(
                                              text: "Coordinator Information",
                                              textColor: whiteColor,
                                              textSize: 15,
                                            ),
                                          SizedBox(
                                            height: 0.5.h,
                                          ),
                                          Column(
                                            children: [
                                              ...model.coordinatorData?.map(
                                                    (e) {
                                                      return Container(
                                                          width:
                                                              double.infinity,
                                                          decoration: BoxDecoration(
                                                              border: Border.all(
                                                                  color:
                                                                      pinkColor),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          5)),
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(15),
                                                          child: Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                const CustomText(
                                                                  text:
                                                                      "Coordinator Name:",
                                                                  textColor:
                                                                      pinkColor,
                                                                  textSize: 11,
                                                                ),
                                                                CustomText(
                                                                  text:
                                                                      e.fullName ??
                                                                          "N/A",
                                                                  textColor:
                                                                      whiteColor,
                                                                  textSize: 12,
                                                                ),
                                                                SizedBox(
                                                                  height: 1.h,
                                                                ),
                                                                Row(
                                                                  children: [
                                                                    Expanded(
                                                                        child:
                                                                            Row(
                                                                      children: [
                                                                        const CustomText(
                                                                          text:
                                                                              "Phone: ",
                                                                          textColor:
                                                                              pinkColor,
                                                                          textSize:
                                                                              11,
                                                                        ),
                                                                        CustomText(
                                                                          text: e.mobile ??
                                                                              "N/A",
                                                                          textColor:
                                                                              whiteColor,
                                                                          textSize:
                                                                              12,
                                                                        ),
                                                                      ],
                                                                    )),
                                                                    Expanded(
                                                                        child:
                                                                            Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        const CustomText(
                                                                          text:
                                                                              "Emails: ",
                                                                          textColor:
                                                                              pinkColor,
                                                                          textSize:
                                                                              11,
                                                                        ),
                                                                        Expanded(
                                                                          child:
                                                                              CustomText(
                                                                            text:
                                                                                e.email ?? "N/A",
                                                                            textColor:
                                                                                whiteColor,
                                                                            textSize:
                                                                                12,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ))
                                                                  ],
                                                                ),
                                                              ]));
                                                    },
                                                  ) ??
                                                  [],
                                            ],
                                          ),
                                          SizedBox(
                                            height: 1.h,
                                          ),
                                          clientConfigController
                                                  .sessionsList.isNotEmpty
                                              ? Row(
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
                                                            model.eventData
                                                                ?.eventEnd);
                                                      },
                                                      child: Container(
                                                        height: 5.h,
                                                        width: 5.h,
                                                        margin: const EdgeInsets
                                                            .only(bottom: 5),
                                                        decoration:
                                                            BoxDecoration(
                                                          gradient:
                                                              const LinearGradient(
                                                                  colors: [
                                                                    Color(
                                                                        0xFFFF00FF),
                                                                    Color(
                                                                        0xFF8F00FF),
                                                                  ],
                                                                  begin:
                                                                      FractionalOffset(
                                                                          0.0,
                                                                          0.0),
                                                                  end:
                                                                      FractionalOffset(
                                                                          1.0,
                                                                          0.0),
                                                                  stops: [
                                                                    0.0,
                                                                    1.0
                                                                  ],
                                                                  tileMode:
                                                                      TileMode
                                                                          .clamp),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(5),
                                                          border: Border.all(
                                                              color:
                                                                  whiteColor),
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
                                                )
                                              : const SizedBox.shrink(),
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
                                                        "sessionId":
                                                            sessionModel.sId,
                                                        'endDate': sessionModel
                                                            .sessionEnd,
                                                        'number': 2,
                                                        "eventId": sId
                                                      },
                                                    );
                                                    /*submittedEventsController.setCurrentSessionIndex(index);
                                                    submittedEventsController.hitGetSpecificEventApi2(hideLoader: true, sessionList: sessionModel.sId);*/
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
                                                                // overflow: TextOverflow.ellipsis,
                                                                textSize: 13,
                                                              ),
                                                            ),
                                                            Row(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .center,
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
                                                                  textColor: submittedEventsController
                                                                              .isAllSessionEnable
                                                                              .value ==
                                                                          true
                                                                      ? whiteColor
                                                                      : pinkColor,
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
                                                              "Start from ${CustomWidgets.formattedStringDateTimeWithFormatIOS(sessionModel.sessionStart ?? "", "E MM/dd/yyyy")} - Ends at ${CustomWidgets.formattedStringDateTimeWithFormatIOS(sessionModel.sessionEnd ?? "", "E MM/dd/yyyy")}",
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
                                                                    _showDialogSessionDelete(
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
                                          /*  submittedEventsController.specificPosition.isNotEmpty ? Row(
                                            children: [
                                              CustomText(
                                                text: "Positions",
                                                textColor: whiteColor,
                                                textSize: 15,
                                              ),
                                            ],
                                          ) : const SizedBox.shrink(),
                                          SizedBox(
                                            height: 1.h,
                                          ),
                                          Obx(() {
                                            final session = submittedEventsController.specificPosition;
                                            List<double> grandTotals = session.map((item) {
                                              double vatAmounts = (item.defaultRate ?? 0).toDouble() * 10;
                                              return vatAmounts;
                                            }).toList();
                                            double totalGrandTotal = grandTotals.reduce((a, b) => a + b);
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
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                children: [
                                                  Container(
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
                                                            label: Text('LP/WA',
                                                                style: TextStyle(
                                                                    color:
                                                                    Colors.white))),
                                                        DataColumn(
                                                            label: Text('Quantity',
                                                                style: TextStyle(
                                                                    color:
                                                                    Colors.white))),
                                                        DataColumn(
                                                            label: Text('Rate',
                                                                style: TextStyle(
                                                                    color:
                                                                    Colors.white))),
                                                        DataColumn(
                                                            label: Text('Estimate',
                                                                style: TextStyle(
                                                                    color:
                                                                    Colors.white))),
                                                      ],
                                                      rows:
                                                      submittedEventsController.specificPosition.asMap().entries.map((entry) {
                                                        //final int index = entry.key;
                                                        final model = entry.value;
                                                        double grandTotals = (model.defaultRate ?? 0).toDouble() * 10; //
                                                        return DataRow(
                                                          cells: [
                                                            DataCell(Text(
                                                                model.positionName ??
                                                                    '-',
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(Text(
                                                                model.startDate ??
                                                                    "",
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(
                                                              Row(
                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                children: [
                                                                  Text(
                                                                    model.timeIn != null
                                                                        ? CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                                                        model.timeIn ?? "",
                                                                        "hh:mm a"
                                                                    )
                                                                        : "-",
                                                                    style: const TextStyle(color: whiteColor),
                                                                  ),
                                                                  SizedBox(width: 1.w),
                                                                  const  Text(
                                                                    "-",
                                                                    style: TextStyle(color: Colors.white),
                                                                  ),
                                                                  SizedBox(width: 1.w),
                                                                  Text(
                                                                    model.timeOut != null
                                                                        ? CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                                                        model.timeOut ?? "",
                                                                        "hh:mm a"
                                                                    )
                                                                        : "-",
                                                                    style: const TextStyle(color: Colors.white),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                            DataCell(Text(
                                                                model.selectOption == 'lunch provided' ? "LP" : "WA" ,
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white))),
                                                            DataCell(Text(
                                                                "${model.quantity ?? 0}",
                                                                textAlign: TextAlign.center,
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white)),),
                                                            DataCell(Text(
                                                                "\$${model.defaultRate ?? model.contractorRate}",
                                                                textAlign: TextAlign.center,
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white)),),
                                                            DataCell(Text(
                                                                "\$${grandTotals}",
                                                                textAlign: TextAlign.center,
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .white)),),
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
                                                  SizedBox(
                                                    height: 1.h,
                                                  ),
                                                  Row(
                                                    children: [
                                                       Text(
                                                          "Total:",
                                                          textAlign: TextAlign.center,
                                                          style: TextStyle(
                                                              color: pinkColor,fontSize: 16.sp)),
                                                      SizedBox(
                                                        width: 1.w,
                                                      ),
                                                      Text(
                                                          "\$${totalGrandTotal.toStringAsFixed(2) }",
                                                          textAlign: TextAlign.center,
                                                          style:  TextStyle(
                                                              color: pinkColor,
                                                            fontSize: 16.sp
                                                          ))
                                                    ],
                                                  )
                                                ],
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
                                  ClientEstimateDetailTab(
                                    sId: sId ?? "",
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
                                                // if (index == 0) {
                                                //   submittedEventsController
                                                //       .hitGetScheduleApi();
                                                // } else {
                                                //   submittedEventsController
                                                //       .hitGetContentApi();
                                                // }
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
                                                      backgroundColor:
                                                          pinkColor,
                                                      color: whiteColor,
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
                                  //     // await submittedEventsController
                                  //     //     .hitGetEventLogsApi();
                                  //     await submittedEventsController
                                  //         .hitGetActionRequiredEventLogsApi();
                                  //   },
                                  //   child: Obx(() {
                                  //     return (submittedEventsController
                                  //             .actionRequiredEventLogsList
                                  //             .isEmpty)
                                  //         ? SizedBox(
                                  //             height: Get.height,
                                  //             child:
                                  //                 const SingleChildScrollView(
                                  //               physics:
                                  //                   AlwaysScrollableScrollPhysics(),
                                  //               child: Center(
                                  //                 child: CustomText(
                                  //                   text: "No Logs Found",
                                  //                   textColor: whiteColor,
                                  //                 ),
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
                                  //                                     .actionByUserName ??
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
                onLongPress: () => _showDialog(contentModel, index, 1),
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
                              ? "Added: ${CustomWidgets.formattedStringDateTimeWithFormatIOS(contentModel.uploadDate ?? "", "E MM/dd/yyyy")}"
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
                  // Get.toNamed(Routes.contentDetailScreen);
                },
                onLongPress: () => _showDialog(contentModel, index, 2),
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

  void _showDialog(ContentModel contentModel, index, dialog) {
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

  void _showDialogSessionDelete(SessionPositionsNewModel model, int index) {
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
                          clientConfigController.hitGetSessionsApi(
                            eventIds: sId,
                            hideLoader: true,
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
    // for (var session in submittedEventsController.sessionsList) {
    //   buildYourEventController.addSessionPointOfContact(
    //       session.sessionContactPoint ?? "", session.mobile ?? "");
    // }

    showDialog(
      context: Get.context!,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        sessionNameFocusNode.addListener(() => setState(() {}));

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
                  Obx(
                    () => (!submittedEventsController
                            .isSameAddressAsEvent.value)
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
        return false;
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
    // get date in yyyy-mm-dd format
    String startDate = DateFormat("yyyy-MM-dd").format(
        DateFormat("E MM/dd/yyyy")
            .parse(sessionStartDateEditController.text.trim()));
    String endDate = DateFormat("yyyy-MM-dd").format(DateFormat("E MM/dd/yyyy")
        .parse(sessionEndDateEditController.text.trim()));

    var map = {
      "sessionName": sessionNameEditController.text.trim(),
      "sessionStart": startDate,
      "sessionEnd": endDate,
      "sessionContactPoint": sessionPointOfContactEditController.text.trim(),
      "sameLocAsEvent": submittedEventsController.isSameAddressAsEvent.value,
      "mobile":
          sessionContactPhoneEditController.text.trim().replaceAll("-", ""),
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
          var map = {
            "isEventEditedAfterEstimate": true,
          };
          await DioClient()
              .patch(
                  "${ApiUrls.isEventEditedAfterEstimate}/${submittedEventsController.eventId.value}",
                  map)
              .then((value) {});
          Get.back();
          clientConfigController.sessionsList.refresh();
          clientConfigController.hitGetSessionsApi(eventIds: sId);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  DateTime selectedDateEditSession = DateTime.now();

  DateTime parseTime(String dateTime) {
    final DateFormat format = DateFormat("yyyy-MM-dd");
    return format.parse(dateTime);
  }

  Future<void> _selectDateEditSession(BuildContext context, bool fromDate,
      dynamic startDate, dynamic endDate) async {
    DateTime now = DateTime.now();

    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate:
            selectedDate == now ? now : parseTime(startDate.toString()),
        firstDate: selectedDate == now ? now : parseTime(startDate.toString()),
        lastDate: parseTime(endDate.toString()));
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
        // for (var session in submittedEventsController.sessionsList) {
        //   buildYourEventController.addSessionPointOfContact(
        //       session.sessionContactPoint ?? "", session.mobile ?? "");
        // }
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
                                    // stateController.text =
                                    //     place.administrativeArea ?? "";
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

  DateTime selectedDate = DateTime.now();
  DateTime endDate = DateTime.now();

  DateTime selectedDateSession = DateTime.now();
  DateTime selectedDateSessionEnd = DateTime.now();

  Future<void> _selectDateSession(BuildContext context, bool fromDate,
      dynamic startDate, dynamic endDate) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseTime(startDate.toString()),
        firstDate: parseTime(startDate.toString()),
        lastDate: parseTime(endDate.toString()));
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
        return false;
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
      "sessionContactPoint": sessionPointOfContact.text.trim(),
      "mobile": sessionContactPhoneController.text.trim().replaceAll("-", ""),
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
          sessionStartDateController.text = "";
          sessionEndDateController.text = "";
          sessionPointOfContact.text = "";
          sessionContactPhoneController.text = "";
          sessionCheckInLocation.text = "";
          sessionStartDateController.text = "";
          sessionEndDateController.text = "";
          Get.back();
          clientConfigController.sessionsList.refresh();
          await clientConfigController.hitGetSessionsApi(eventIds: sId);
          await submittedEventsController.hitGetActionRequiredDetailApi(
              submittedEventsController.eventId.value,
              isEventsTab: false);
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
}
