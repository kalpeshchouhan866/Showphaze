import 'dart:developer';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart' hide Terms;
import 'package:intl/intl.dart';

import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/utils/calculationInbackgroundTask.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/content_model.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/network/model/session_positions_model.dart'
    hide Terms;
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/utils/calculator.dart';
import 'package:showphaze/ui/client_side/home/controller/client_config_controller.dart';
import 'package:showphaze/ui/client_side/home/controller/client_estimate_controller.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/ui/client_side/home/widgets/client_estimate_detail_tab.dart';
import 'package:showphaze/ui/client_side/home/widgets/client_invoice_detail_tab.dart';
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
import 'package:dio/dio.dart' as Dio;
import 'package:showphaze/widgets/custom_background_container.dart';

import '../../../network/model/admin_model/admin_user.dart';
import '../../admin/widget/admin_client_detail_widget.dart';

class ClientEventDetailScreen extends StatefulWidget {
  const ClientEventDetailScreen({super.key});

  @override
  State<ClientEventDetailScreen> createState() =>
      _ClientEventDetailScreenState();
}

class _ClientEventDetailScreenState extends State<ClientEventDetailScreen>
    with TickerProviderStateMixin {
  late TabController tabController1;
  late TabController tabController; // Make tabController nullable

  final submittedEventsController = Get.put(SubmittedEventsController());
  final onboardingController = Get.put(OnboardingController());

  final clientConfigController = Get.put(ClientConfigController());
  final clientEstimateController = Get.put(ClientEstimateController());

  final notesController = Get.find<NotesController>();
  final notesMessageController = Get.put(NotesMessageController());
  late ScrollController _scrollController;
  NewRequestDetailModel event = NewRequestDetailModel();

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
  late final String sId;
  final FocusNode sessionNameFocusNode = FocusNode();
  final buildYourEventController = Get.put(BuildYourEventController());
  void initializeData() async {
    await clientConfigController.hitGetClientInvoiceApi(sId).then((value) {
      clientEstimateController.initializeInvoiceTabController();
    });

    await submittedEventsController
        .hitGetActionRequiredDetailApi(sId, isEventsTab: false)
        .then((value) async {
      bool isEventComplete = submittedEventsController
              .newRequestDetailModel.value.eventData?.markEventComplete ??
          false;

      if (isEventComplete) {
        bool hasInvoiceConfigs =
            clientConfigController.getSubmittedLatestConfigInvoice.isNotEmpty ??
                false;

        int tabCount = (isEventComplete && hasInvoiceConfigs) ? 6 : 5;

        // Only recreate if tab count changed
        if (tabController.length != tabCount) {
          // Store current index before disposing
          int currentIndex = tabController.index;

          // Dispose old controller
          tabController.dispose();

          // Create new controller with correct length
          tabController = TabController(
            length: tabCount,
            vsync: this,
            initialIndex: currentIndex < tabCount
                ? currentIndex
                : 0, // Ensure valid index
          );

          tabController.addListener(() {
            if (mounted) {
              setState(() {});
            }
          });

          if (mounted) {
            setState(() {}); // Rebuild with new controller
          }
        }

        if (hasInvoiceConfigs) {
          clientEstimateController.initializeInvoiceTabController();
          clientEstimateController.updateInvoiceData(
              submittedEventsController.newRequestDetailModel.value,
              _calculatePositionTotal);
        }
      }
    });

    await clientConfigController.hitGetSessionsApi(eventIds: sId);
    await submittedEventsController.hitGetSubmittedEstimateApi(eventId: sId);
    await clientConfigController
        .hitGetSubmittedConfiguredEstimateApi(sId ?? "", true)
        .then((value) {
      clientConfigController.initializeTabController();
    });
    await clientConfigController.hitGetClientEstimateApi(sId).then((value) {
      clientEstimateController.initializeTabController();
    });

    await submittedEventsController.hitGetAssignedCoordinatorApi();

    await Future.wait<void>([
      // your existing future.wait code
    ]).then((value) {
      if (mounted) {
        setState(() {});
      }
    }).catchError((error) {
      log("Error $error");
    });
    log("Data initialized");
  }

  String roomId = "";

  @override
  void initState() {
    sId = Get.arguments as String;

    // Initialize tabController with default length immediately
    tabController = TabController(length: 4, vsync: this);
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
    clientEstimateController.initializeTabController();
    _scrollController = ScrollController();

    initializeData();
    super.initState();
  }

  @override
  void dispose() {
    submittedEventsController.isAllSessionEnable.value = false;
    buildYourEventController.sessionPointOfContactList.clear();
    submittedEventsController.clientCoordinatorList.clear();
    tabController.dispose();
    if (clientConfigController.configuredEstimateTabController != null) {
      clientConfigController.configuredEstimateTabController?.dispose();
    }
    if (clientEstimateController.configuredEstimateTabController != null) {
      clientEstimateController.configuredEstimateTabController?.dispose();
    }
    // clientConfigController.submittedConfiguredEstimateModel.close();
    clientConfigController.selectedConfigIndex.value = 0;
    clientEstimateController.selectedConfigInvoiceIndex.value = 0;
    _scrollController.dispose();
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
                // Get current configurations
                final currentConfig = clientConfigController.currentConfig;
                // final currentInvoiceConfig =
                //     clientConfigController.currentInvoiceConfig;

// Update selected invoice type (if available)
                // clientConfigController.selectedInvoiceType.value =
                //     currentInvoiceConfig?.invoiceType ?? "perPosition";

// Filter sessions for estimates
                final configSessionIds = currentConfig?.sessionId;
                // final configInvoiceSessionIds = currentInvoiceConfig?.sessionId;

                // final filteredSessions = (configSessionIds == null ||
                //         configSessionIds.isEmpty)
                //     ? submittedEventsController
                //         .getSessionListForSubmittedEstimate
                //     : submittedEventsController
                //         .getSessionListForSubmittedEstimate
                //         .where(
                //             (session) => configSessionIds.contains(session.id))
                //         .toList();

                // final filteredInvoiceSessions =
                //     (configInvoiceSessionIds == null ||
                //             configInvoiceSessionIds.isEmpty)
                //         ? (model.sessionData ?? [])
                //         : (model.sessionData ?? [])
                //             .where((session) =>
                //                 configInvoiceSessionIds.contains(session.sId))
                //             .toList();

                // double subtotalAmount = (filteredInvoiceSessions.fold(
                //         0.0,
                //         (sum, session) =>
                //             sum! +
                //             (clientConfigController
                //                     .clientSessionPositions[session.sId]
                //                     ?.fold<double>(
                //                         0.0,
                //                         (s, p) =>
                //                             (s ?? 0.0) +
                //                             (_calculatePositionTotal(
                //                                     p,
                //                                     submittedEventsController
                //                                         .newRequestDetailModel
                //                                         .value
                //                                         .eventData) ??
                //                                 0.0)) ??
                //                 0.0))) ??
                //     0.0;
                // double invoiceVatAmount = (subtotalAmount *
                //         (model.eventData?.tax?.taxValue?.toDouble() ?? 0)) /
                //     100.0;
                // double invoicegrandTotal = subtotalAmount + invoiceVatAmount;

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

                //       final estimateMap = calcEstimateFOROTDT(
                //         model.eventData?.terms ?? Terms(),
                //         (position.estimateAppliedRate != 0)
                //             ? position.estimateAppliedRate
                //             : position.positionData.defaultRate,
                //         timeDiff,
                //         afterFullTime: timeDiffData['afterFullTime'] ?? true,
                //         overT: (position.isHalfdayHours.value ?? false)
                //             ? timeDiffData['overtimeHalfDay'] ?? 0
                //             : timeDiffData['overtime'] ?? 0,
                //         overtimeForHalfDay:
                //             timeDiffData['overtimeHalfDay'] ?? 0,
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
                // String taxName = model.eventData?.tax?.taxName ?? "";
                // num vatPercentage = model.eventData?.tax?.taxValue ?? 0.0;
                // double vatAmount = (totalEstimate * vatPercentage) / 100;
                // double grandTotal = totalEstimate + vatAmount;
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
                                      fontSize: isTab() ? 9.sp : 10.sp,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: "Kanit"),
                                  dividerColor: Colors.transparent,
                                  indicator: const BoxDecoration(
                                    color: pinkColor,
                                  ),
                                  onTap: (index) async {
                                    if (index == 3) {
                                      submittedEventsController
                                          .hitGetScheduleApi();
                                    }
                                    if ((tabController.length ?? 0) > 5 &&
                                        index == 6) {
                                      // submittedEventsController
                                      //     .hitGetActionRequiredEventLogsApi();
                                    } else if ((tabController.length ?? 0) <
                                            5 &&
                                        index == 5) {
                                      // submittedEventsController
                                      //     .hitGetActionRequiredEventLogsApi();
                                    }
                                  },
                                  labelColor: whiteColor,
                                  unselectedLabelColor: whiteColor,
                                  controller: tabController,
                                  isScrollable: true,
                                  tabAlignment: TabAlignment.start,
                                  tabs: [
                                    const Tab(
                                      text: 'Event Detail',
                                    ),
                                    const Tab(
                                      text: 'Approved Estimate',
                                    ),
                                    const Tab(
                                      text: 'Sessions',
                                    ),
                                    const Tab(
                                      text: 'Resources',
                                    ),
                                    if (model.eventData?.markEventComplete ==
                                            true &&
                                        clientConfigController
                                                .getSubmittedLatestConfigInvoice
                                                .value
                                                ?.isNotEmpty ==
                                            true)
                                      const Tab(
                                        text: 'Invoice',
                                      ),
                                    // const Tab(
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
                                      await submittedEventsController
                                          .hitGetActionRequiredDetailApi(sId);
                                      clientConfigController.hitGetSessionsApi(
                                          eventIds: sId);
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
                                                                sId)
                                                            .firstOrNull
                                                            ?.chatId ??
                                                        "";
                                                    Get.toNamed(
                                                        Routes
                                                            .notesOneToOneScreen,
                                                        arguments: {
                                                          "eventId": sId,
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
                                                                            sId ??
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
                                                                        ?.getUnreadNotesCountByEventId(
                                                                            sId)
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
                                                                    (notesController?.getUnreadNotesCountByEventId(sId).value ??
                                                                                0) <
                                                                            100
                                                                        ? (notesController?.getUnreadNotesCountByEventId(sId).value ??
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
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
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
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment.end,
                                                      children: [
                                                        const CustomText(
                                                          text: "Ends: ",
                                                          textColor: pinkColor,
                                                          textSize: 11,
                                                        ),
                                                        Expanded(
                                                          child: CustomText(
                                                            text: CustomWidgets
                                                                .formattedStringDateTimeWithFormatIOS(
                                                              model.eventData
                                                                      ?.eventEnd ??
                                                                  "",
                                                              "E MM/dd/yyyy",
                                                            ),
                                                            textColor:
                                                                whiteColor,
                                                            textSize: 12,
                                                          ),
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
                                          // if (model.coordinatorData
                                          //         ?.isNotEmpty ??
                                          //     false)
                                          //   CustomText(
                                          //     text:
                                          //         "Coordinator Information",
                                          //     textColor: whiteColor,
                                          //     textSize: 15,
                                          //   ),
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
                                                        "number": 2,
                                                        "eventId": sId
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
                                                                //     TextOverflow.ellipsis,
                                                                textSize: 13,
                                                                // maxLines: 1,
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
                                                                      "${sessionModel.totalPositionsCountWithoutBackup ?? 0} Positions - ${sessionModel.shiftCountWithoutBackup ?? 0} Shifts",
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
                                                                    // _showDialog(sessionModel, index);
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
                                        ],
                                      ),
                                    ),
                                  ),
                                  ClientEstimateDetailTab(
                                    sId: sId,
                                    isFromApprovedEvent: true,
                                  ),
                                  RefreshIndicator(
                                    backgroundColor: pinkColor,
                                    color: whiteColor,
                                    onRefresh: () async {
                                      await clientConfigController
                                          .hitGetSessionsApi(eventIds: sId);
                                    },
                                    child: CustomScrollView(
                                      slivers: [
                                        SliverList(
                                          delegate: SliverChildListDelegate(
                                            [
                                              Column(
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      const CustomText(
                                                        text: "Sessions",
                                                        textColor: whiteColor,
                                                        textSize: 15,
                                                      ),
                                                      InkWell(
                                                        onTap: () {
                                                          setState(() {
                                                            submittedEventsController
                                                                    .isAllSessionEnable
                                                                    .value =
                                                                !submittedEventsController
                                                                    .isAllSessionEnable
                                                                    .value;
                                                          });
                                                        },
                                                        child: Center(
                                                          child: Row(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .center,
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              (submittedEventsController
                                                                          .isAllSessionEnable
                                                                          .value ==
                                                                      true)
                                                                  ? Image(
                                                                      image: const AssetImage(
                                                                          "assets/images/ic_pink_check_box.png"),
                                                                      height:
                                                                          2.h,
                                                                    )
                                                                  : Container(
                                                                      height:
                                                                          2.h,
                                                                      width:
                                                                          2.h,
                                                                      decoration: BoxDecoration(
                                                                          border: Border.all(
                                                                              color:
                                                                                  pinkColor),
                                                                          borderRadius:
                                                                              BorderRadius.circular(4)),
                                                                    ),
                                                              SizedBox(
                                                                width: 2.w,
                                                              ),
                                                              const CustomText(
                                                                text:
                                                                    "All session",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w300,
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
                                                  ListView.builder(
                                                      shrinkWrap: true,
                                                      physics:
                                                          const NeverScrollableScrollPhysics(),
                                                      itemCount:
                                                          clientConfigController
                                                              .sessionsList
                                                              .length,
                                                      itemBuilder:
                                                          (context, index) {
                                                        SessionPositionsNewModel?
                                                            sessionModel =
                                                            clientConfigController
                                                                    .sessionsList[
                                                                index];

                                                        List<PositionsDetails>?
                                                            ccmodel =
                                                            clientConfigController
                                                                    .clientSessionPositions[
                                                                sessionModel
                                                                    .sId];

                                                        return InkWell(
                                                          onTap: () {
                                                            if (submittedEventsController
                                                                .isAllSessionEnable
                                                                .value) {
                                                              Get.toNamed(
                                                                Routes
                                                                    .clientSessionInfoScreen,
                                                                arguments: {
                                                                  'eventId':
                                                                      sessionModel
                                                                          .eventId,
                                                                  'isFromAllSession':
                                                                      true,
                                                                  "number": 4,
                                                                  "sessionId":
                                                                      sessionModel
                                                                          .sId,
                                                                },
                                                              );
                                                            } else {
                                                              submittedEventsController
                                                                      .sessionId
                                                                      .value =
                                                                  sessionModel
                                                                          .sId ??
                                                                      "";
                                                              Get.toNamed(
                                                                Routes
                                                                    .clientSessionInfoScreen,
                                                                arguments: {
                                                                  'startDate':
                                                                      sessionModel
                                                                          .sessionStart,
                                                                  'endDate':
                                                                      sessionModel
                                                                          .sessionEnd,
                                                                  "number": 4,
                                                                  'isFromAllSession':
                                                                      false,
                                                                  "position":
                                                                      ccmodel,
                                                                  "eventId":
                                                                      sId,
                                                                  "sessionId":
                                                                      sessionModel
                                                                          .sId,
                                                                }, // Sending DateTime range
                                                              );
                                                            }
                                                          },
                                                          child: /*Obx(() {*/
                                                              //bool isSelected = submittedEventsController.currentSessionIndex.value == index;
                                                              /*return*/ Container(
                                                            width:
                                                                double.infinity,
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(15),
                                                            margin:
                                                                const EdgeInsets
                                                                    .only(
                                                                    bottom: 15),
                                                            decoration: BoxDecoration(
                                                                color: submittedEventsController
                                                                            .isAllSessionEnable
                                                                            .value ==
                                                                        true
                                                                    ? pinkColor
                                                                    : null,
                                                                border: Border.all(
                                                                    color:
                                                                        pinkColor),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            5)),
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
                                                                      child:
                                                                          CustomText(
                                                                        text: sessionModel.sessionName ??
                                                                            "",
                                                                        textColor:
                                                                            whiteColor,
                                                                        // overflow: TextOverflow.ellipsis,
                                                                        textSize:
                                                                            13,
                                                                      ),
                                                                    ),
                                                                    Row(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .center,
                                                                      children: [
                                                                        Image(
                                                                          image:
                                                                              const AssetImage("assets/images/ic_star.png"),
                                                                          height:
                                                                              2.h,
                                                                        ),
                                                                        SizedBox(
                                                                          width:
                                                                              2.w,
                                                                        ),
                                                                        CustomText(
                                                                          text:
                                                                              "${sessionModel.totalPositionsCountWithoutBackup} Positions - ${sessionModel.shiftCountWithoutBackup} Shifts",
                                                                          textColor: submittedEventsController.isAllSessionEnable.value == true
                                                                              ? whiteColor
                                                                              : pinkColor,
                                                                          fontWeight:
                                                                              FontWeight.w300,
                                                                          textSize:
                                                                              12,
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
                                                                  textColor:
                                                                      whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w300,
                                                                  textSize: 10,
                                                                ),
                                                                const CustomText(
                                                                  text:
                                                                      "View Details", //estimateController.totalEstimate.toStringAsFixed(2)
                                                                  textColor:
                                                                      greenColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  underline:
                                                                      true,
                                                                  textSize: 10,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          /* }),*/
                                                        );
                                                      })
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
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
                                                    child: commonList(),
                                                    onRefresh: () async {
                                                      await submittedEventsController
                                                          .hitGetScheduleApi();
                                                    },
                                                    color: whiteColor,
                                                    backgroundColor: pinkColor,
                                                  ),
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
                                                    },
                                                    color: whiteColor,
                                                    backgroundColor: pinkColor,
                                                  ),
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
                                  if (model.eventData?.markEventComplete ==
                                          true &&
                                      clientConfigController
                                              .getSubmittedLatestConfigInvoice
                                              .value
                                              ?.isNotEmpty ==
                                          true)
                                    ClientInvoiceScreen(
                                      scrollController: _scrollController,
                                      sId: sId,
                                      calculatePositionTotal:
                                          _calculatePositionTotal,
                                    ),
                                  // RefreshIndicator(
                                  //   backgroundColor: pinkColor,
                                  //   color: whiteColor,
                                  //   onRefresh: () async {
                                  //     await submittedEventsController
                                  //         .hitGetActionRequiredEventLogsApi();
                                  //   },
                                  //   child: Obx(() {
                                  //     event = submittedEventsController
                                  //         .newRequestDetailModel.value;

                                  //     return (submittedEventsController
                                  //             .actionRequiredEventLogsList
                                  //             .isEmpty)
                                  //         ? SizedBox(
                                  //             height: Get.height,
                                  //             child:
                                  //                 const SingleChildScrollView(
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
                                  //                       if (model.previousValues !=
                                  //                               null &&
                                  //                           model.updatedValues !=
                                  //                               null)
                                  //                         TextButton(
                                  //                           onPressed: () {
                                  //                             showDialog(
                                  //                               context:
                                  //                                   context,
                                  //                               builder:
                                  //                                   (BuildContext
                                  //                                       context) {
                                  //                                 return AlertDialog(
                                  //                                   backgroundColor:
                                  //                                       Colors
                                  //                                           .black,
                                  //                                   title:
                                  //                                       const Text(
                                  //                                     "Changes",
                                  //                                     style: TextStyle(
                                  //                                         color:
                                  //                                             Colors.white),
                                  //                                   ),
                                  //                                   content:
                                  //                                       Column(
                                  //                                     mainAxisSize:
                                  //                                         MainAxisSize
                                  //                                             .min,
                                  //                                     crossAxisAlignment:
                                  //                                         CrossAxisAlignment
                                  //                                             .start,
                                  //                                     children: [
                                  //                                       const Text(
                                  //                                         "Description: Crew Steward position is edited.",
                                  //                                         style:
                                  //                                             TextStyle(color: Colors.white),
                                  //                                       ),
                                  //                                       const SizedBox(
                                  //                                           height:
                                  //                                               8),
                                  //                                       // const Text(
                                  //                                       //   "Time In changed from November 9, 2024 at 10:45 AM to November 9, 2024 at 10:00 AM.",
                                  //                                       //   style: TextStyle(color: Colors.white),
                                  //                                       // ),
                                  //                                       if (model.previousValues?.timeIn !=
                                  //                                           null)
                                  //                                         Text.rich(
                                  //                                           TextSpan(
                                  //                                             children: [
                                  //                                               _buildTextSpans('*Time In*'),
                                  //                                               const TextSpan(
                                  //                                                 text: " changed from ",
                                  //                                               ),
                                  //                                               _buildTextSpans("*${CustomWidgets.utcDateAndTimeToTimezone(model.previousValues!.timeIn ?? '', event.eventData!.eventTimeZone.toString())}*"),
                                  //                                               const TextSpan(
                                  //                                                 text: " to ",
                                  //                                               ),
                                  //                                               _buildTextSpans("*${CustomWidgets.utcDateAndTimeToTimezone(model.updatedValues!.timeIn ?? '', event.eventData!.eventTimeZone.toString())}*"),
                                  //                                             ],
                                  //                                             style: const TextStyle(color: Colors.white),
                                  //                                           ),
                                  //                                         ),
                                  //                                       if (model.previousValues?.timeOut !=
                                  //                                           null)
                                  //                                         Text.rich(
                                  //                                           TextSpan(
                                  //                                             children: [
                                  //                                               _buildTextSpans('*Time Out*'),
                                  //                                               const TextSpan(
                                  //                                                 text: " changed from ",
                                  //                                               ),
                                  //                                               _buildTextSpans("*${CustomWidgets.utcDateAndTimeToTimezone(model.previousValues!.timeOut ?? '', event.eventData!.eventTimeZone.toString())}*"),
                                  //                                               const TextSpan(
                                  //                                                 text: " to ",
                                  //                                               ),
                                  //                                               _buildTextSpans("*${CustomWidgets.utcDateAndTimeToTimezone(model.updatedValues!.timeOut ?? '', event.eventData!.eventTimeZone.toString())}*"),
                                  //                                             ],
                                  //                                             style: const TextStyle(color: Colors.white),
                                  //                                           ),
                                  //                                         ),
                                  //                                       if (model.previousValues?.comments !=
                                  //                                           null)
                                  //                                         Text.rich(
                                  //                                           TextSpan(
                                  //                                             children: [
                                  //                                               _buildTextSpans('*Comments*'),
                                  //                                               const TextSpan(
                                  //                                                 text: " changed from ",
                                  //                                               ),
                                  //                                               _buildTextSpans("*${model.previousValues?.comments}*"),
                                  //                                               const TextSpan(
                                  //                                                 text: " to ",
                                  //                                               ),
                                  //                                               _buildTextSpans("*${model.updatedValues?.comments}*"),
                                  //                                             ],
                                  //                                             style: const TextStyle(color: Colors.white),
                                  //                                           ),
                                  //                                         ),
                                  //                                     ],
                                  //                                   ),
                                  //                                   actions: [
                                  //                                     TextButton(
                                  //                                       onPressed:
                                  //                                           () {
                                  //                                         Navigator.of(context)
                                  //                                             .pop();
                                  //                                       },
                                  //                                       style: TextButton
                                  //                                           .styleFrom(
                                  //                                         backgroundColor:
                                  //                                             Colors.grey,
                                  //                                       ),
                                  //                                       child:
                                  //                                           const Text(
                                  //                                         "Close",
                                  //                                         style:
                                  //                                             TextStyle(color: Colors.white),
                                  //                                       ),
                                  //                                     ),
                                  //                                   ],
                                  //                                 );
                                  //                               },
                                  //                             );
                                  //                           },
                                  //                           style: TextButton
                                  //                               .styleFrom(
                                  //                             backgroundColor:
                                  //                                 Colors.black,
                                  //                           ),
                                  //                           child: const Text(
                                  //                             "Show Changes",
                                  //                             style: TextStyle(
                                  //                                 color: Colors
                                  //                                     .white),
                                  //                           ),
                                  //                         ),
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
                                  // )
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

  void _showDialogSessionDelete(SessionPositionsNewModel model, int index) {
    CustomAlertDialog.showDelayedDeleteDialog(
      color: redColor,
      title: "Delete",
      subTitle: "Are you sure you want to delete this position?",
      onTap: () {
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
                              eventIds: sId);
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
        return false;
      }
    }
    if (sessionCheckInLocationEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter meeting location");
      return;
    }

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy')
            .parse(sessionStartDateEditController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
        .parse(sessionEndDateEditController.text.trim()));

    var map = {
      "sessionName": sessionNameEditController.text.trim(),
      "sessionStart": startDate,
      "sessionEnd": endDate,
      "sameLocAsEvent": submittedEventsController.isSameAddressAsEvent.value,
      "sessionContactPoint": sessionPointOfContactEditController.text.trim(),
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
          Get.back();
          clientConfigController.sessionsList.refresh();
          await clientConfigController.hitGetSessionsApi(eventIds: sId);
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

  double _calculatePositionTotal(PositionsDetails position, dynamic eventData) {
    final rate = (position.estimateAppliedRate?.toDouble() ?? 0) > 0
        ? position.estimateAppliedRate?.toDouble() ?? 0.0
        : position?.defaultRate?.toDouble() ?? 0.0;

    final quantity = position.quantity ?? 1;

    // Calculate break durations
    DateTime? break1 = DateTime.tryParse(position.firstBreak ?? "");
    DateTime? break1In = DateTime.tryParse(position.afterFirstBreakIn ?? "");
    DateTime? break2 = DateTime.tryParse(position.secondBreak ?? "");
    DateTime? break2In = DateTime.tryParse(position.afterSecondBreakIn ?? "");

    double? hoursDifferenceBreak2;
    double? hoursDifferenceBreak1;
    if (break1 != null && break1In != null) {
      int differencebreak1 = break1In.difference(break1).inMilliseconds;
      int absoluteDifference1 = differencebreak1.abs();
      // Convert milliseconds to hours
      hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
    }

    if (break2 != null && break2In != null) {
      int differencebreak2 = break2In.difference(break2).inMilliseconds;
      int absoluteDifference2 = differencebreak2.abs();

      // Convert milliseconds to hours
      hoursDifferenceBreak2 = absoluteDifference2 / (1000 * 60 * 60);
    }

    // Get the absolute value of the time difference
    double firstBreak = 0;
    double secondBreak = 0;
    if ((position.selectOption ?? "").contains("1 hour walk away")) {
      if (position.timeIn == "TBD" || position.timeOut == "TBD") {
        firstBreak = hoursDifferenceBreak1 ?? 0;
        secondBreak = hoursDifferenceBreak2 ?? 0;
      } else {
        firstBreak = hoursDifferenceBreak1 ?? 0;
        secondBreak = hoursDifferenceBreak2 ?? 0;
      }
    }
    // Calculate time differences
    final timeIn = position.actualStart ?? position.timeIn;
    final timeOut = position.actualEnd ?? position.timeOut;
    final timeDiffData = Calculator.calculateTimeDiffNew(
      CustomWidgets.utcToTimezoneDateAndTime(
          timeIn!, eventData?.eventTimeZone ?? ""),
      CustomWidgets.utcToTimezoneDateAndTime(
          timeOut!, eventData?.eventTimeZone ?? ""),
      position.selectOption ?? "",
      terms: eventData?.terms,
    );

    final breaks = {
      "firstBreak": firstBreak,
      "secondBreak": secondBreak,
    };

    // Get calculation data
    final data = Calculator.calcEstimateForInvoice(
      terms: submittedEventsController
          .newRequestDetailModel.value.eventData?.terms,
      appliedRate: rate.toDouble(),
      isHalfDay: (position.isHalfdayHours?.value ?? false),
      isHDOverride: (position.isHalfDayManualOverride?.value ?? false),
      timeDiffData: timeDiffData,
      breaks: breaks,
      numberOfHours: position.numberOfHours?.toDouble() ?? 0,
      givenOtAndDt: {
        "givenOt": position.oT,
        "givenDt": position.dT,
      },
    );
    // Calculate totals
    final estimate = (data["estimate"] ?? 0.0) * quantity;
    final mealHours = double.tryParse(position.mealPenaltyHours ?? "0") ?? 0.0;
    final mealPenalty = mealHours * rate * 1.5;

    return estimate + mealPenalty;
  }

  // Map<String, double> calcEstimateFOROTDT(
  //     dynamic terms, dynamic appliedRate, double timeDiff,
  //     {bool afterFullTime = true,
  //     double overT = 0,
  //     double overtimeForHalfDay = 0,
  //     dynamic position}) {
  //   bool isHalfDay = position?.isHalfdayHours?.value ?? false;

  //   double halfDay = isHalfDay ? 0 : (terms?.halfDayHours?.toDouble() ?? 0);
  //   double fullDay = isHalfDay
  //       ? (terms?.halfDayHours?.toDouble() ?? 0)
  //       : (terms?.fullDayHours?.toDouble() ?? 0);
  //   double overTime = terms?.overTimeHours?.toDouble() ?? 0;

  //   if (halfDay == 0 && fullDay == 0 && overTime == 0) {
  //     return {"regular": 0, "overtime": 0, "doubleTime": 0};
  //   }

  //   // Parse the UTC dates
  //   DateTime? break1 = DateTime.tryParse(position?.firstBreak ?? "");
  //   DateTime? break1In = DateTime.tryParse(position?.afterFirstBreakIn ?? "");
  //   DateTime? break2 = DateTime.tryParse(position?.secondBreak ?? "");
  //   DateTime? break2In = DateTime.tryParse(position?.afterSecondBreakIn ?? "");

  //   double? hoursDifferenceBreak2;
  //   double? hoursDifferenceBreak1;
  //   if (position?.selectOption != "NA") {
  //     if (position?.selectOption != "meal provided") {
  //       if (break1 != null && break1In != null) {
  //         int differencebreak1 = break1In.difference(break1).inMilliseconds;
  //         int absoluteDifference1 = differencebreak1.abs();
  //         // Convert milliseconds to hours
  //         hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
  //       }

  //       if (break2 != null && break2In != null) {
  //         int differencebreak2 =
  //             break2In.difference(break2).inMilliseconds ?? 0;
  //         int absoluteDifference2 = differencebreak2.abs();

  //         // Convert milliseconds to hours
  //         hoursDifferenceBreak2 = absoluteDifference2 / (1000 * 60 * 60);
  //       }
  //     }
  //   }

  //   // Get the absolute value of the time difference
  //   double firstBreak = 0;
  //   double secondBreak = 0;
  //   if ((position?.selectOption ?? "").contains("1 hour walk away")) {
  //     if (position?.timeIn == "TBD" && position?.timeOut == "TBD" ||
  //         position?.timeIn == null && position?.timeOut == null) {
  //       firstBreak = 1;
  //     } else {
  //       firstBreak = hoursDifferenceBreak1 ?? 0;
  //       secondBreak = 0; //hoursDifferenceBreak2 ??
  //     }
  //   }

  //   timeDiff -= (firstBreak + secondBreak);

  //   double regularEstimate = 0;
  //   double overtimeEstimate = 0;
  //   double doubleTimeEstimate = 0;

  //   if (afterFullTime) {
  //     if (timeDiff <= halfDay) {
  //       regularEstimate = appliedRate * halfDay;
  //     } else if (timeDiff <= fullDay) {
  //       regularEstimate = appliedRate * fullDay;
  //     } else if (timeDiff <= (fullDay + overTime)) {
  //       regularEstimate = (appliedRate * fullDay) +
  //           ((timeDiff - fullDay) * (appliedRate * 1.5));

  //       double remainingTime = timeDiff - fullDay;
  //       if (remainingTime <= overTime) {
  //         overtimeEstimate = appliedRate * 1.5 * remainingTime;
  //       } else {
  //         overtimeEstimate = appliedRate * 1.5 * overTime;
  //         doubleTimeEstimate = appliedRate * 2 * (remainingTime - overTime);
  //       }
  //     } else {
  //       regularEstimate = (appliedRate * fullDay) +
  //           overTime * (appliedRate * 1.5) +
  //           (timeDiff - fullDay - overTime) * (appliedRate * 2);
  //       // }

  //       double remainingTime = timeDiff - fullDay;
  //       if (remainingTime <= overTime) {
  //         overtimeEstimate = appliedRate * 1.5 * remainingTime;
  //       } else {
  //         overtimeEstimate = appliedRate * 1.5 * overTime;
  //         doubleTimeEstimate = appliedRate * 2 * (remainingTime - overTime);
  //       }
  //     }
  //   } else {
  //     double overTimePay = overT * appliedRate * 1.5; // (isHalfDay ? 1.5 : 1);

  //     if (timeDiff <= halfDay) {
  //       regularEstimate = appliedRate * (halfDay - overT) + overTimePay;
  //       overtimeEstimate = overTimePay;
  //     } else if (timeDiff <= fullDay) {
  //       regularEstimate = appliedRate * (fullDay - overT) + overTimePay;
  //       // }
  //       overtimeEstimate = overTimePay;
  //     } else if (timeDiff <= (fullDay + overTime)) {
  //       regularEstimate = appliedRate * (fullDay - overT) +
  //           ((timeDiff - fullDay) * (appliedRate * 1.5)) +
  //           overTimePay;
  //       // }

  //       double remainingTime = timeDiff - fullDay;
  //       if (remainingTime <= overTime) {
  //         overtimeEstimate = appliedRate * 1.5 * remainingTime + overTimePay;
  //       } else {
  //         overtimeEstimate = appliedRate * 1.5 * overTime + overTimePay;
  //         doubleTimeEstimate = appliedRate * 2 * (remainingTime - overTime);
  //       }
  //     } else {
  //       regularEstimate = appliedRate * (fullDay - overT) +
  //           overTime * (appliedRate * 1.5) +
  //           (timeDiff - fullDay - overTime) * (appliedRate * 2) +
  //           overTimePay;

  //       double remainingTime = timeDiff - fullDay;
  //       if (remainingTime <= overTime) {
  //         overtimeEstimate = appliedRate * 1.5 * remainingTime + overTimePay;
  //       } else {
  //         overtimeEstimate = appliedRate * 1.5 * overTime + overTimePay;
  //         doubleTimeEstimate = appliedRate * 2 * (remainingTime - overTime);
  //       }
  //     }
  //   }

  //   return {
  //     "regular": regularEstimate,
  //     "overtime": overtimeEstimate,
  //     "doubleTime": doubleTimeEstimate,
  //   };
  // }

  parseDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return null; // Return null if the input is null or empty
    }

    try {
      return DateTime.parse(dateTimeString);
    } catch (e) {
      // Handle parsing errors, e.g., log the error or return null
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
      "sameLocAsEvent": submittedEventsController.isSameAddressAsEvent.value,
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
          startDate = "";
          endDate = "";
          sessionPointOfContact.text = "";
          sessionContactPhoneController.text = "";
          sessionCheckInLocation.text = "";
          sessionStartDateController.text = "";
          sessionEndDateController.text = "";
          Get.back();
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

  Widget infoTitleValue(String title, String value) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: title,
              textColor: Colors.lightBlueAccent,
              textSize: 9,
            ),
            Expanded(
              child: CustomText(
                text: value,
                textColor: whiteColor,
                textSize: 9,
              ),
            ),
          ],
        ),
        SizedBox(
          height: 0.5.h,
        )
      ],
    );
  }

  DataColumn tableColum(String value) {
    return DataColumn(
        label: CustomText(
      text: value,
      textColor: whiteColor,
      textSize: 9,
    ));
  }

  DataRow positionTaxAndTotal(String field, String value) {
    return DataRow(color: const WidgetStatePropertyAll(blackColor), cells: [
      const DataCell(SizedBox.shrink()),
      const DataCell(SizedBox.shrink()),
      const DataCell(SizedBox.shrink()),
      // const DataCell(SizedBox.shrink()),
      // const DataCell(SizedBox.shrink()),
      // const DataCell(SizedBox.shrink()),
      // const DataCell(SizedBox.shrink()),
      DataCell(CustomText(
        text: field,
        textColor: whiteColor,
        textSize: 9,
      )),
      DataCell(CustomText(
        text: value,
        textColor: whiteColor,
        textSize: 9,
      )),
    ]);
  }

  DataRow sessionNameRow(String sessionName) {
    return DataRow(color: const WidgetStatePropertyAll(blackColor), cells: [
      DataCell(CustomText(
        text: sessionName,
        textColor: whiteColor,
        textSize: 9,
      )),
      const DataCell(SizedBox.shrink()),
      const DataCell(SizedBox.shrink()),
      const DataCell(SizedBox.shrink()),
      const DataCell(SizedBox.shrink()),
    ]);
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

  TextSpan _buildTextSpans(String text) {
    List<TextSpan> spans = [];
    RegExp regExp =
        RegExp(r'\*([^*]+)\*|([^*]+)'); // Regex to find *text* and other text
    Iterable<RegExpMatch> matches = regExp.allMatches(text);

    for (var match in matches) {
      if (match.group(1) != null) {
        // This is the part wrapped in * (bold)
        spans.add(TextSpan(
          text: match.group(1),
          style:
              const TextStyle(fontWeight: FontWeight.bold, color: whiteColor),
        ));
      } else if (match.group(2) != null) {
        // This is the regular text
        spans.add(TextSpan(text: match.group(2)));
      }
    }
    return TextSpan(children: spans);
  }
}
