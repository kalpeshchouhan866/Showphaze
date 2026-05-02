import 'dart:developer';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/network/model/session_positions_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/controllers/admin_approved_event_resource_controller.dart';
import 'package:showphaze/ui/admin/controllers/admin_events_controller.dart';
import 'package:showphaze/ui/admin/home/estimate/controller/estimateController.dart';
import 'package:showphaze/ui/admin/home/estimate/tabs/page_estimate_details.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/new_request_resource_tab.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_message_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/utils/get_state_short_name.dart';
import 'package:showphaze/utils/keyboard_dismiss_on_tap.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

import '../../../../widgets/colors.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/custom_storke_btn.dart';
import '../../../../widgets/custom_text_field.dart';
import 'tabs/page_event_details.dart';

class EstimateDetailScreen extends StatefulWidget {
  const EstimateDetailScreen({super.key});

  @override
  State<EstimateDetailScreen> createState() => _EstimateDetailScreenState();
}

class _EstimateDetailScreenState extends State<EstimateDetailScreen>
    with TickerProviderStateMixin {
  late TabController tabController;
  late TabController tabController1;

  final estimateController = Get.put(Estimatecontroller());
  final approvedEventResourceController =
      Get.put(AdminEventResourceController());
  final onboardingController = Get.put(OnboardingController());

  var eventData;
  bool isFromGenEvent = false;
  int index = 0;
  late FocusNode _buttonFocusNode; // FocusNode for the button
  final GlobalKey submitButtonKey = GlobalKey();
  late ScrollController _scrollController; // Scroll controller
  final FocusNode sessionNameFocusNode = FocusNode();
  final buildYourEventController = Get.put(BuildYourEventController());
  final notesMessageController = Get.put(NotesMessageController());
  final notesController = Get.find<NotesController>();
  String roomId = "";
  bool isLoading = true;

  @override
  void initState() {
    if (Get.arguments['index'] != null) {
      index = Get.arguments['index'];
    } else {
      index = 0;
    }
    estimateController.page.value = 1;
    tabController = TabController(length: 4, vsync: this, initialIndex: index);
    _buttonFocusNode = FocusNode();
    _scrollController = ScrollController(); // Initialize scroll controller

    tabController1 = TabController(length: 2, vsync: this);

    if (Get.arguments['isFromGenEvent'] == true) {
      eventData = Get.arguments['data'];
      // Get.arguments['isFromGenEvent'] != true
      isFromGenEvent = Get.arguments['isFromGenEvent'];
      estimateController.submittedConfiguredEstimateModel =
          Get.arguments['configurations'];

      tabController.animateTo(1);
    } else {
      eventData = Get.arguments['data'];
    }
    tabController1.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });

    tabController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
    estimateController.initializeTabController();

    _loadInitialData();
    estimateController.onInit();

    estimateController.showOTDTSeparately(false);

    super.initState();
  }

  Future<void> _loadInitialData() async {
    try {
      if (mounted) {
        setState(() {
          isLoading = true;
        });
      }
      final eventId = eventData.sId ?? "";

      // First batch - important config and notes
      // await Future.wait<void>([
      //   estimateController
      //       .hitGetSubmittedConfiguredEstimateApi(eventId, true)
      //       .then((_) => _initializeEstimateTabController()),
      //   // notesController.hitGetAssignedUsersOfEventApi(eventId: eventId),
      //   // notesController.getOneOnOneRooms(eventId: eventId),
      // ]);
      await estimateController.hitGetActionRequiredDetailApi(eventId,
          hideLoader: true);

      await estimateController.hitGetSessionsApi(eventIds: eventId);

      // Second batch - less urgent or secondary data
      await Future.wait<void>(eagerError: true, [
        estimateController
            .hitGetSubmittedConfiguredEstimateApi(eventId, true)
            .then((_) => _initializeEstimateTabController()),
        // estimateController.hitGetActionRequiredEventLogsApi(eventId),
        estimateController.hitGetAllCoordinatorsApi(),
      ]);
      setState(() {
        isLoading = false;
      });
      // Post loading setup
      if (mounted) {
        // notesMessageController.joinNotesRoom([roomId], eventId);
        _initializeHalfDayCheck();
      }
    } catch (error) {
      log("Data loading failed: $error");
      // Show error message to user if needed
    } finally {
      if (mounted) {}
      // Optionally hide loading here
    }
  }

  void _initializeEstimateTabController() {
    estimateController.initializeTabController();

    final poNumber = estimateController.currentConfig?.PONumber ?? "";
    estimateController.estimatepoNumberController.text = poNumber;

    estimateController.configuredEstimateTabController.addListener(() {
      if (estimateController.configuredEstimateTabController.indexIsChanging) {
        estimateController.updateTabIndex(
          estimateController.configuredEstimateTabController.index,
        );
        final newPoNumber = estimateController.currentConfig?.PONumber ?? "";
        estimateController.estimatepoNumberController.text = newPoNumber;
      }
    });
  }

  void _initializeHalfDayCheck() {
    bool hasHalfDay = false;

    // Check all positions across sessions
    for (var session in estimateController.sessionsList) {
      final positions = estimateController.sessionPositions[session.sId] ?? [];

      if (positions.any((pos) => pos.isHalfdayHours!.value ?? false)) {
        hasHalfDay = true;
      }
    }

    // Update checkbox state based on existing positions' status
    estimateController.isHalfDayPriceIncrement.value = hasHalfDay;
  }

  @override
  void dispose() {
    super.dispose();
    _buttonFocusNode.dispose();
    _scrollController.dispose();
    estimateController.result.value = null;
    estimateController.selectedConfigIndex.value = 0;
    estimateController.configuredEstimateTabController.dispose();
    buildYourEventController.sessionPointOfContactList.clear();
    onboardingController.updateUserProfile();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Get.find<Storage>().clearAllSessionAndPositionData();

        return true;
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: CustomWidgets.noAppBar(),
        body: KeyboardDismissOnTap(
          child: CustomBackgroundContainer(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                children: [
                  CommonToolBar(onBackClick: () {
                    Get.find<Storage>().clearAllSessionAndPositionData();
                    Get.back();
                  }),
                  SizedBox(
                    height: 2.h,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          height: 5.5.h,
                          decoration: BoxDecoration(
                              border: Border.all(color: pinkColor, width: 2),
                              borderRadius: BorderRadius.circular(5)),
                          child: TabBar(
                              isScrollable: isTab() ? false : true,
                              tabAlignment: isTab()
                                  ? TabAlignment.fill
                                  : TabAlignment.start,
                              indicatorSize: TabBarIndicatorSize.tab,
                              labelStyle: TextStyle(
                                  fontSize: isTab() ? 8.sp : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: "Kanit"),
                              dividerColor: Colors.transparent,
                              onTap: (index) {
                                if (index == 3) {
                                  estimateController
                                      .hitGetActionRequiredEventLogsApi(
                                          eventData.sId ?? "");
                                }
                                if (index == 2) {
                                  // approvedEventResourceController.eventId.value =
                                  //     eventData.sId!;
                                  approvedEventResourceController
                                      .hitGetScheduleApi(
                                          eventId: eventData.sId ?? "");
                                  // approvedEventResourceController.eventId.value = eventData.sId!;
                                  approvedEventResourceController
                                      .hitGetContentApi(
                                          eventId: eventData.sId ?? "");
                                }
                              },
                              indicator: const BoxDecoration(
                                color: pinkColor,
                              ),
                              labelColor: whiteColor,
                              unselectedLabelColor: whiteColor,
                              controller: tabController,
                              tabs: const [
                                Tab(
                                  text: 'Event Details',
                                ),
                                Tab(
                                  text: 'Estimate',
                                ),
                                Tab(
                                  text: "Resource",
                                ),
                                Tab(
                                  text: 'Event Log ',
                                ),
                              ]),
                        ),
                        SizedBox(
                          height: .5.h,
                        ),
                        if (eventData.eventEditedByClient ?? false)
                          Text.rich(
                            TextSpan(
                              text:
                                  "The client has updated information related to this event. Please review the changes at your earliest convenience. ",
                              style: TextStyle(
                                color: whiteColor,
                                fontSize: isTab() ? 8.sp : 11.sp,
                              ),
                              children: [
                                TextSpan(
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      CustomAlertDialog.showAlertDialog(
                                        onTap: () async {
                                          Get.back();
                                          CustomWidgets.showLoader();
                                          await DioClient().put(
                                            "${ApiUrls.updateEventEditedByClient}?eventId=${eventData.sId}",
                                            {},
                                          ).then((value) async {
                                            CustomWidgets.hideLoader();
                                            if (value != null &&
                                                value.statusCode == 200) {
                                              setState(() {
                                                eventData.eventEditedByClient =
                                                    false;
                                              });
                                              WidgetsBinding.instance
                                                  .addPostFrameCallback((_) {
                                                Get.find<
                                                        AdminEventsController>()
                                                    .hitGetActionRequiredApi();

                                                // Get.back();
                                              });
                                            } else {
                                              CustomWidgets.errorSnackBar(
                                                content: value
                                                        ?.data['message'] ??
                                                    "Failed to cancel event.",
                                              );
                                            }
                                          });
                                        },
                                        title: "Warning",
                                        subTitle:
                                            "This action will remove the alert, make sure you've reviewed all client's changes.",
                                        btnText: "Dismiss Alert",
                                      );
                                    },
                                  text: "Dismiss Alert",
                                  style: TextStyle(
                                      color: whiteColor,
                                      fontSize: isTab() ? 8.sp : 11.sp,
                                      decoration: TextDecoration.underline,
                                      decorationColor: whiteColor,
                                      fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                        if (!(eventData.eventEditedByClient ?? false))
                          SizedBox(
                            height: 2.h,
                          ),
                        Expanded(
                            child: isLoading
                                ? CustomWidgets.cupertino()
                                : TabBarView(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    controller: tabController,
                                    children: [
                                        EventDetailPage(
                                          eventData: eventData,
                                          tabController: tabController,
                                          notesController: notesController,
                                          notesMessageController:
                                              notesMessageController,
                                          sessionNameFocusNode:
                                              sessionNameFocusNode,
                                          showEditDialog: _showEditDialog,
                                          showPasswordDialog:
                                              showPasswordDialog,
                                        ),
                                        EstimateDetailPage(
                                          eventData: eventData,
                                          showEstimateConfigDialog:
                                              _showEstimateConfigDialog,
                                        ),
                                        NewRequestResourceTab(
                                            tabController1: tabController1,
                                            approvedEventResourceController:
                                                Get.find<
                                                    AdminEventResourceController>(),
                                            eventData: eventData),
                                        pageEventLogs()
                                      ]))
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  pageEventLogs() {
    return Obx(() {
      return (estimateController.actionRequiredEventLogsList.isEmpty)
          ? const Center(
              child: CustomText(
                text: "No Logs Found",
                textColor: whiteColor,
              ),
            )
          : ListView.builder(
              shrinkWrap: true,
              itemCount: estimateController.actionRequiredEventLogsList.length,
              itemBuilder: (context, index) {
                EventLogsModel model =
                    estimateController.actionRequiredEventLogsList[index];
                return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                        color: index.isEven
                            ? whiteColor.withAlpha(30)
                            : Colors.transparent,
                        border: Border.all(
                            color: whiteColor.withAlpha(30), width: 1.5),
                        borderRadius: BorderRadius.circular(5)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: model.eventName ?? "",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 12,
                        ),
                        CustomText(
                          text: model.description ?? "",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w300,
                          textSize: 10,
                        ),
                        if (model.previousValues != null &&
                            model.updatedValues != null)
                          TextButton(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    backgroundColor: Colors.black,
                                    title: const Text(
                                      "Changes",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          "Description: Crew Steward position is edited.",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                        const SizedBox(height: 8),
                                        // const Text(
                                        //   "Time In changed from November 9, 2024 at 10:45 AM to November 9, 2024 at 10:00 AM.",
                                        //   style: TextStyle(color: Colors.white),
                                        // ),
                                        if (model.previousValues?.timeIn !=
                                            null)
                                          Text.rich(
                                            TextSpan(
                                              children: [
                                                _buildTextSpans('*Time In*'),
                                                const TextSpan(
                                                  text: " changed from ",
                                                ),
                                                _buildTextSpans(
                                                    "*${CustomWidgets.utcDateAndTimeToTimezone(model.previousValues!.timeIn ?? '', eventData.eventTimezone.toString())}*"),
                                                const TextSpan(
                                                  text: " to ",
                                                ),
                                                _buildTextSpans(
                                                    "*${CustomWidgets.utcDateAndTimeToTimezone(model.updatedValues!.timeIn ?? '', eventData.eventTimezone.toString())}*"),
                                              ],
                                              style: const TextStyle(
                                                  color: Colors.white),
                                            ),
                                          ),
                                        if (model.previousValues?.timeOut !=
                                            null)
                                          Text.rich(
                                            TextSpan(
                                              children: [
                                                _buildTextSpans('*Time Out*'),
                                                const TextSpan(
                                                  text: " changed from ",
                                                ),
                                                _buildTextSpans(
                                                    "*${CustomWidgets.utcDateAndTimeToTimezone(model.previousValues!.timeOut ?? '', eventData.eventTimezone.toString())}*"),
                                                const TextSpan(
                                                  text: " to ",
                                                ),
                                                _buildTextSpans(
                                                    "*${CustomWidgets.utcDateAndTimeToTimezone(model.updatedValues!.timeOut ?? '', eventData.eventTimezone.toString())}*"),
                                              ],
                                              style: const TextStyle(
                                                  color: Colors.white),
                                            ),
                                          ),
                                      ],
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        style: TextButton.styleFrom(
                                          backgroundColor: Colors.grey,
                                        ),
                                        child: const Text(
                                          "Close",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.black,
                            ),
                            child: const Text(
                              "Show Changes",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
                            CustomText(
                              text: model.actionByUserName ?? '',
                              textColor: greenColor,
                              fontWeight: FontWeight.w300,
                              textSize: 8,
                            ),
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  CustomText(
                                    text: 'Activity Time:  ',
                                    textColor: whiteColor.withAlpha(90),
                                    fontWeight: FontWeight.w300,
                                    textSize: 9,
                                  ),
                                  CustomText(
                                    text: model.activityTime != null
                                        ? CustomWidgets.utcToTimezoneWithDate(
                                            model.activityTime ?? "",
                                            model.eventTimeZone ??
                                                eventData?.eventTimeZone ??
                                                "")
                                        : '10:12 am jan 20, 2024',
                                    textAlign: TextAlign.end,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w300,
                                    textSize: 9,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      ],
                    ));
              });
    });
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
                        await DioClient()
                            .put("${ApiUrls.addLog}/${eventData.sId}", {
                          "actionById": userModel.id,
                          "sessionId": model.sId,
                          "description":
                              "${model.sessionName} session is deleted",
                        });

                        // Remove the session from the list and update the UI
                        setState(() {
                          estimateController.sessionsList.removeAt(index);
                        });

                        // Optionally, refetch session data if needed
                        estimateController
                            .hitGetActionRequiredDetailApi(eventData.sId ?? 0);
                        estimateController.hitGetSessionsApi(
                            eventIds: eventData.sId);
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

  void _showEditDialog(dynamic model, startDate, endDates) {
    estimateController.sessionNameEditController.text = model.sessionName ?? "";
    estimateController.sessionStartDateEditController.text =
        CustomWidgets.formattedStringDateYy(model.sessionStart ?? "");
    estimateController.sessionEndDateEditController.text =
        CustomWidgets.formattedStringDateYy(model.sessionEnd ?? "");
    estimateController.sessionPointOfContactEditController.text =
        model.sessionContactPoint ?? "";

    estimateController.sessionContactPhoneEditController.text =
        model.mobile ?? "";
    estimateController.sessionCheckInLocationEditController.text =
        model.meetingLocation ?? "";

    estimateController.address1EditController.text =
        model.venueAddressLine1 ?? "";
    estimateController.address2EditController.text =
        model.venueAddressLine2 ?? "";
    estimateController.cityEditController.text = model.venueCity ?? "";
    estimateController.stateEditController.text = model.venueState ?? "";
    estimateController.zipCodeEditController.text = model.venueZipCode ?? "";
    estimateController.poNumberController.text = model.poNumber ?? "";
    estimateController.isSameAddressAsEvent.value =
        model.sameLocAsEvent ?? false;
    for (var session in estimateController.sessionsList) {
      buildYourEventController.addSessionPointOfContact(
          session.sessionContactPoint ?? "", session.mobile ?? "");
    }
    buildYourEventController.addSessionPointOfContact(
        "${estimateController.contactInfo.firstName ?? ""} ${estimateController.contactInfo.lastName ?? ""}",
        estimateController.contactInfo.mobile ?? "");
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
                    controller: estimateController.sessionNameEditController,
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
                          estimateController.selectDateEditSession(
                              context, true, startDate, endDates);
                        },
                        child: CustomTextField(
                            enabled: false,
                            controller: estimateController
                                .sessionStartDateEditController,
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
                          estimateController.selectDateEditSession(
                              context, false, startDate, endDates);
                        },
                        child: CustomTextField(
                            enabled: false,
                            controller:
                                estimateController.sessionEndDateEditController,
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
                    controller: estimateController.poNumberController,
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
                    controller:
                        estimateController.sessionPointOfContactEditController,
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
                                estimateController
                                    .sessionPointOfContactEditController
                                    .text = name;
                                estimateController
                                        .sessionContactPhoneEditController
                                        .text =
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
                    controller:
                        estimateController.sessionContactPhoneEditController,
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
                    controller:
                        estimateController.sessionCheckInLocationEditController,
                    heading: "Meeting Location",
                    hintText: "Type here",
                    textInputAction: TextInputAction.next,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Obx(
                    () => (!estimateController.isSameAddressAsEvent.value)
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
                                textEditingController:
                                    estimateController.address1EditController,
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
                                  estimateController.lat.value =
                                      prediction.lat ?? "";
                                  estimateController.long.value =
                                      prediction.lng ?? "";
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(
                                              estimateController.lat.value),
                                          double.parse(
                                              estimateController.long.value));

                                  if (p.isNotEmpty) {
                                    Placemark place = p[0];
                                    estimateController.cityEditController.text =
                                        place.locality ??
                                            place.administrativeArea ??
                                            "";
                                    if (place.country == 'Saudi Arabia') {
                                      estimateController
                                          .cityEditController.text = 'Riyadh';
                                    }
                                    // estimateController.stateEditController
                                    //     .text = place.administrativeArea ?? "";
                                    String? shortState =
                                        await getStateShortName(
                                            prediction.placeId!);

                                    estimateController
                                            .stateEditController.text =
                                        shortState ??
                                            place.administrativeArea ??
                                            "";
                                    estimateController.zipCodeEditController
                                        .text = place.postalCode ?? "";
                                  }
                                },
                                // itemClick: (Prediction prediction) async {
                                //   estimateController.address1EditController.text =
                                //       prediction.description ?? "";
                                //   estimateController
                                //           .address1EditController.selection =
                                //       TextSelection.fromPosition(TextPosition(
                                //           offset: (prediction.description ?? "")
                                //               .length));
                                // },
                                itemClick: (Prediction prediction) async {
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(
                                              estimateController.lat.value),
                                          double.parse(
                                              estimateController.long.value));
                                  Placemark place = p[0];

                                  final fullAddress =
                                      prediction.description ?? "";
                                  final parts = fullAddress.split(',');

                                  // Set Address Line 1 to the first part of the address.
                                  estimateController
                                          .address1EditController.text =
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

                                    estimateController.address2EditController
                                        .text = addressParts.join(', ').trim();
                                  } else {
                                    estimateController
                                        .address2EditController.text = "";
                                  }

                                  // Optionally, update the selection of the text in Address Line 1.
                                  estimateController.address1EditController
                                      .selection = TextSelection.fromPosition(
                                    TextPosition(
                                        offset: estimateController
                                            .address1EditController
                                            .text
                                            .length),
                                  );
                                },
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller:
                                    estimateController.address2EditController,
                                heading: "Address Line 2",
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller:
                                    estimateController.cityEditController,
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
                                controller:
                                    estimateController.stateEditController,
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                width: 1.5.h,
                              ),
                              CustomTextField(
                                heading: "Zip Code",
                                controller:
                                    estimateController.zipCodeEditController,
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
                          value: estimateController.isSameAddressAsEvent.value,
                          onChanged: (value) {
                            setState(() {
                              estimateController.isSameAddressAsEvent.value =
                                  value ?? true;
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

  void _showEstimateConfigDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: blackColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: pinkColor, width: 1),
        ),
        title: const CustomText(
            text: "Estimate Configurationsss", textColor: whiteColor),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.6,
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  // Changed from Expanded to Flexible
                  child: (estimateController.submittedConfiguredEstimateModel
                              .value.configurations?.isEmpty ??
                          true)
                      ? const Center(
                          child: CustomText(
                            text: "No estimates configured",
                            textColor: Colors.grey,
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          itemCount: estimateController
                              .submittedConfiguredEstimateModel
                              .value
                              .configurations
                              ?.length,
                          itemBuilder: (context, index) {
                            final config = estimateController
                                .submittedConfiguredEstimateModel
                                .value
                                .configurations![index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: pinkColor),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8), // Added padding
                                title: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildConfigRow("Estimate Name:",
                                        config.estimateName ?? ""),
                                    const SizedBox(height: 4),
                                    _buildConfigRow(
                                        "Included Sessions:",
                                        _getSessionNames(
                                            config.sessionId ?? [])),
                                  ],
                                ),
                                trailing: _shouldShowActions(config)
                                    ? ConstrainedBox(
                                        // Added constraints
                                        constraints:
                                            const BoxConstraints(maxWidth: 80),
                                        child: Row(
                                          children: [
                                            _buildIconButton(
                                              icon:
                                                  "assets/images/ic_edit_admin.png",
                                              onTap: () =>
                                                  _editConfiguration(config),
                                            ),
                                            const SizedBox(width: 8),
                                            _buildIconButton(
                                              icon:
                                                  "assets/images/ic_delete_admin.png",
                                              onTap: () => CustomAlertDialog
                                                  .showAlertDialog(
                                                onTap: () {
                                                  _deleteConfiguration(config);
                                                  Navigator.pop(context);
                                                },
                                                title: "Warning",
                                                subTitle:
                                                    "Are you sure, you want to delete this estimate.",
                                                btnText: "Delete",
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : null,
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 16),
                CustomButton(
                  onTap: () {
                    Navigator.pop(context);
                    _createNewEstimate();
                  },
                  title: "Create Estimate",
                  color: pinkColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConfigRow(String label, String value) {
    return Row(
      children: [
        CustomText(
          text: label,
          textColor: greenColor,
          textSize: 12,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: CustomText(
            text: value,
            textColor: whiteColor,
            textSize: 12,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildIconButton({required String icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Image(
        image: AssetImage(icon),
        height: 2.8.h, // Fixed size
      ),
    );
  }

  void _deleteConfiguration(Configuration config) {
    estimateController.deleteConfigEstimate(
      eventId: estimateController.estimate.value.sId ?? "",
      config: config,
      configurationId: config.id ?? "",
    );
    estimateController.submittedConfiguredEstimateModel.value.configurations;
  }

  void _editConfiguration(Configuration config) {
    Navigator.pop(context); // Close config dialog
    _createNewEstimate(
        editConfig: config); // Assume _createNewEstimate handles editing
  }

  String _getSessionNames(List<String> sessionIds) {
    return sessionIds.map((id) {
      final session = estimateController.sessionsList.firstWhere(
        (s) => s.sId == id,
        orElse: () => SessionPositionsNewModel(sessionName: 'Unknown'),
      );
      return session.sessionName;
    }).join(', ');
  }

  void _createNewEstimate({Configuration? editConfig}) {
    final TextEditingController nameController = TextEditingController(
      text: editConfig?.estimateName ?? "",
    );
    final List<String> selectedSessions = editConfig?.sessionId?.toList() ?? [];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            scrollable: true,
            backgroundColor: blackColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: pinkColor, width: 1),
            ),
            title: CustomText(
              text: editConfig == null ? "Create Estimate" : "Edit Estimate",
              textColor: Colors.white,
              textSize: 20,
            ),
            content: SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CustomText(
                    text: "Estimate Name",
                    textColor: Colors.white,
                    textSize: 16,
                  ),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: nameController,
                    hintText: "Estimate name here",
                  ),
                  const SizedBox(height: 20),
                  const CustomText(
                    text: "Select Sessions",
                    textColor: Colors.white,
                    textSize: 16,
                  ),
                  const SizedBox(height: 12),
                  ...estimateController.sessionsList.map((session) {
                    final isSelected = selectedSessions.contains(session.sId);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            selectedSessions.remove(session.sId);
                          } else {
                            selectedSessions.add(session.sId!);
                          }
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? pinkColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: pinkColor,
                            width: 2,
                          ),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: CustomText(
                                    text: session.sessionName ?? "",
                                    textColor: Colors.white,
                                    textSize: 14,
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
                                      "${session.positionsCount} Positions - ${session.shiftCount} Shifts",
                                  textColor: whiteColor,
                                  textSize: 12,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            CustomText(
                              text:
                                  "Start from ${CustomWidgets.formattedStringDateYy(session.sessionStart ?? '')} - Ends at ${CustomWidgets.formattedStringDateYy(session.sessionEnd ?? '')}" ??
                                      "",
                              textColor: whiteColor,
                              textSize: 10,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            actions: [
              Row(
                children: [
                  Flexible(
                    child: CustomStrokeBtn(
                      title: "Cancel",
                      onTap: () {
                        Navigator.pop(context);
                      },
                      textColor: whiteColor,
                      borderColor: pinkColor,
                    ),
                  ),
                  SizedBox(
                    width: 4.w,
                  ),
                  Flexible(
                    child: CustomButton(
                        onTap: () {
                          if (nameController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text("Please enter estimate name")),
                            );
                            return;
                          }

                          if (selectedSessions.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      "Please select at least one session")),
                            );
                            return;
                          }
                          if (editConfig == null) {
                            // Normalize input
                            final inputName = nameController.text.trim();
                            final normalizedInput = inputName.toLowerCase();

                            // 1. Check reserved name
                            if (normalizedInput == "event estimate") {
                              CustomAlertDialog.showAlertDialog(
                                title: "Error",
                                subTitle:
                                    "The name 'Event Estimate' is reserved for estimates with all sessions.\n"
                                    "Please use a different name.",
                                onTap: () => Navigator.pop(context),
                                btnText: "OK",
                              );
                              return;
                            }

                            // 2. Check existing configurations
                            final existingNames = estimateController
                                    .submittedConfiguredEstimateModel
                                    .value
                                    .configurations
                                    ?.map((c) =>
                                        c.estimateName?.trim().toLowerCase())
                                    .whereType<String>()
                                    .toList() ??
                                [];

                            if (existingNames.contains(normalizedInput)) {
                              CustomAlertDialog.showAlertDialog(
                                title: "Error",
                                subTitle:
                                    "The name 'Event Estimate' is reserved for estimates with all sessions.\n"
                                    "Please use a different name.",
                                onTap: () => Navigator.pop(context),
                                btnText: "OK",
                              );
                              return;
                            }
                          }

                          if (editConfig == null) {
                            estimateController.createEstimate(
                              eventId:
                                  estimateController.estimate.value.sId ?? "",
                              estimateName: nameController.text,
                              sessionIds: selectedSessions,
                            );
                          } else {
                            estimateController.updateConfiguration(
                              config: editConfig,
                              eventId:
                                  estimateController.estimate.value.sId ?? "",
                              newName: nameController.text,
                              newSessionIds: selectedSessions,
                              isFromEditConfig: true,
                            );
                          }
                          Navigator.pop(context);
                        },
                        color: pinkColor,
                        title: editConfig == null ? "Create" : "Save"),
                  ),
                ],
              )
            ],
          );
        },
      ),
    );
  }

  // Add this helper method
  bool _shouldShowActions(Configuration config) {
    final configSessionMaster = config.estimateName ?? "";
    final containsSessionMaster =
        configSessionMaster.contains("Event Estimate");

    return !containsSessionMaster;
  }

  hitUpdateSessionApi(dynamic model) async {
    if (estimateController.sessionNameEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter session name");
      return;
    }
    if (estimateController.sessionStartDateEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (estimateController.sessionEndDateEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select end date");
      return;
    }
    if (estimateController.sessionPointOfContactEditController.text
        .trim()
        .isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session point of contact");
      return;
    }
    if (estimateController.sessionContactPhoneEditController.text
        .replaceAll("-", "")
        .trim()
        .isNotEmpty) {
      if (estimateController.sessionContactPhoneEditController.text
              .replaceAll("-", "")
              .trim()
              .length <
          10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid contact phone");
        return;
      }
    }

    if (estimateController.sessionCheckInLocationEditController.text
        .trim()
        .isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter meeting location");
      return;
    }
    if (estimateController.isSameAddressAsEvent.value) {
      if (estimateController.address1EditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue address 1");
        return;
      }
      if (estimateController.cityEditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue city");
        return;
      }
      if (estimateController.stateEditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue state");
        return;
      }
      if (estimateController.zipCodeEditController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue zip code");
        return;
      }
    }

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy').parse(
            estimateController.sessionStartDateEditController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
        .parse(estimateController.sessionEndDateEditController.text.trim()));
    var modelData = estimateController.newRequestDetailModel.value.eventData;

    var map = {
      "sessionName": estimateController.sessionNameEditController.text.trim(),
      "sessionStart": startDate.replaceAll("/", "-"),
      "sessionEnd": endDate.replaceAll("/", "-"),
      "sameLocAsEvent": estimateController.isSameAddressAsEvent.value,
      "sessionContactPoint":
          estimateController.sessionPointOfContactEditController.text.trim(),
      "mobile": estimateController.sessionContactPhoneEditController.text
          .replaceAll("-", "")
          .trim(),
      "meetingLocation":
          estimateController.sessionCheckInLocationEditController.text.trim(),
      "venue": estimateController
              .newRequestDetailModel.value.eventData?.eventVenue ??
          "",
      "venueAddressLine1": estimateController.isSameAddressAsEvent.value
          ? modelData?.venueAddressLine1
          : estimateController.address1EditController.text.trim(),
      "venueAddressLine2": estimateController.isSameAddressAsEvent.value
          ? modelData?.venueAddressLine2
          : estimateController.address2EditController.text.trim(),
      "venueCity": estimateController.isSameAddressAsEvent.value
          ? modelData?.venueCity
          : estimateController.cityEditController.text.trim(),
      "venueState": estimateController.isSameAddressAsEvent.value
          ? modelData?.venueState
          : estimateController.stateEditController.text.trim(),
      "venueZipCode": estimateController.isSameAddressAsEvent.value
          ? modelData?.venueZipCode
          : estimateController.zipCodeEditController.text.trim(),
    };
    if (estimateController.poNumberController.text.trim().isNotEmpty) {
      map["poNumber"] = estimateController.poNumberController.text.trim();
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
          if (model.sessionName !=
              estimateController.sessionNameEditController.text.trim()) {
            previousValues["sessionName"] = model.sessionName;
            updatedValues["sessionName"] =
                estimateController.sessionNameEditController.text.trim();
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
              estimateController.sessionPointOfContactEditController.text
                  .trim()) {
            previousValues["sessionContactPoint"] = model.sessionContactPoint;
            updatedValues["sessionContactPoint"] = estimateController
                .sessionPointOfContactEditController.text
                .trim();
          }
          if (model.mobile !=
              estimateController.sessionContactPhoneEditController.text
                  .trim()) {
            previousValues["mobile"] = model.mobile;
            updatedValues["mobile"] = estimateController
                .sessionContactPhoneEditController.text
                .trim();
          }
          if (model.meetingLocation !=
              estimateController.sessionCheckInLocationEditController.text
                  .trim()) {
            previousValues["meetingLocation"] = model.meetingLocation;
            updatedValues["meetingLocation"] = estimateController
                .sessionCheckInLocationEditController.text
                .trim();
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

            if (estimateController.estimate.value.isEstimateGenerated!) {
              // log("object");
              var eventMap = {
                "isEventEditedAfterEstimate": true,
              };
              await DioClient()
                  .patch(
                      "${ApiUrls.isEventEditedAfterEstimate}/${response.data?.eventId}",
                      eventMap)
                  .then((value) {});
            }
          }
          Get.back();
          await estimateController.hitGetActionRequiredDetailApi(
              estimateController.estimate.value.sId);
          estimateController.hitGetSessionsApi(
              eventIds: estimateController.estimate.value.sId ?? "");
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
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
