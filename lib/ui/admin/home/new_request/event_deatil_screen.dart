import 'dart:developer';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/event_logs_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/controllers/admin_approved_event_resource_controller.dart';
import 'package:showphaze/ui/admin/controllers/admin_events_controller.dart';
import 'package:showphaze/ui/admin/home/new_request/controllers/new_request_controller.dart';
import 'package:showphaze/ui/admin/users/controller/user_admin_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/new_request_event_detail_tab.dart';
import 'package:showphaze/ui/admin/widget/new_request_resource_tab.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_controller.dart';
import 'package:showphaze/ui/home/notesOneToOne/controller/notes_message_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import 'package:showphaze/ui/admin/home/helper/freelance_badge.dart';
import '../../../../widgets/colors.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen>
    with TickerProviderStateMixin {
  late TabController tabController, tabController1;
  // newRequestController newRequestController =
  //     Get.put(newRequestController());
  final onboardingController = Get.put(OnboardingController());
  final newRequestController = Get.put(NewRequestController());
  final adminEventResourceController = Get.put(AdminEventResourceController());

  final notesController = Get.find<NotesController>();
  final notesMessageController = Get.put(NotesMessageController());

  SubmitUserAdmin submittedUserAdminController = Get.put(SubmitUserAdmin());
  NewRequestDetailModel event = NewRequestDetailModel();
  var eventData;
  UserModel? userModel;
  String roomId = "";
  bool isLoading = true;

  UserData selectedCoordinator = UserData();
  @override
  void initState() {
    userModel = Get.find<Storage>().restoreUserData() ?? UserModel();

    eventData = Get.arguments;
    // Initialize TabControllers
    tabController = TabController(length: 3, vsync: this);
    tabController.addListener(_handleTabChange);
    tabController1 = TabController(length: 2, vsync: this);
    tabController1.addListener(_handleTabChange);
    newRequestController.isSameAddressAsEvent(true);

    _loadInitialData();
    super.initState();
  }

  // EventDetailScreen - Update _loadInitialData method

  Future<void> _loadInitialData() async {
    try {
      if (mounted) {
        setState(() {
          isLoading = true;
        });
      }

      await Future.wait<void>([
        if (userModel!.userRole != "coordinator")
          newRequestController.hitGetSubmittedConfiguredEstimateApi(
              eventData.sId ?? 0,
              initialState: true),
        notesController.hitGetAssignedUsersOfEventApi(
            eventId: eventData.sId ?? ""),
        notesController.getOneOnOneRooms(
          eventId: eventData.sId ?? "",
        ),
        newRequestController.hitGetActionRequiredDetailApi(eventData.sId ?? 0),
        submittedUserAdminController
            .hitGetActiveCoordinatorsApi(), // CHANGED: from hitGetAllCoordinatorsApi1()
        // if (userModel!.userRole != "coordinator")
        newRequestController.hitGetRequestLogsApi(eventData.sId),
      ]);

      if (mounted) {
        notesMessageController.joinNotesRoom([roomId], eventData?.sId ?? "");
        setState(() {
          isLoading = false;
          log('setState called after Future.wait');
        });
      }
    } catch (error) {
      log("Error $error");
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        CustomWidgets.errorSnackBar(
          content: "Failed to load data. Please try again.",
        );
      }
    }
  }

  void _handleTabChange() {
    if (mounted) {
      setState(() {
        log('setState called for tab change: tabController.index=${tabController.index}, tabController1.index=${tabController1.index}'); // Debug log
      });
      if (tabController.index == 1) {
        adminEventResourceController.hitGetScheduleApi(
            eventId: event.eventData?.sId ?? "");
        adminEventResourceController.hitGetContentApi(
            eventId: event.eventData?.sId ?? "");
      }
    }
  }

  @override
  void dispose() {
    // Dispose TabControllers
    tabController.removeListener(_handleTabChange);
    tabController.dispose();
    tabController1.removeListener(_handleTabChange);
    tabController1.dispose();
    onboardingController.updateUserProfile();

    // Note: GetX controllers are managed by GetX, no need to dispose manually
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
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 5.5.h,
                      decoration: BoxDecoration(
                          border: Border.all(color: pinkColor, width: 2),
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
                          onTap: (index) {
                            if (index == 1) {
                              adminEventResourceController.hitGetScheduleApi(
                                  eventId: event.eventData?.sId ?? "");
                              adminEventResourceController.hitGetContentApi(
                                  eventId: event.eventData?.sId ?? "");
                            }
                          },
                          tabs: const [
                            Tab(
                              text: 'Event Details',
                            ),
                            Tab(
                              text: 'Resources',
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
                                            Get.find<AdminEventsController>()
                                                .hitNewRequestsSuperAdminApi();
                                            // Get.back();
                                          });
                                        } else {
                                          CustomWidgets.errorSnackBar(
                                            content: value?.data['message'] ??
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
                    // Row(
                    //   children: [
                    //     Expanded(
                    //       child: CustomText(
                    //         text:
                    //             "The client has updated information related to this event. Please review the changes at your earliest convenience.",
                    //         textSize: 12,
                    //         textColor: whiteColor,
                    //       ),
                    //     ),
                    //     SizedBox(
                    //       width: 1.w,
                    //     ),
                    //     CustomText(
                    //       text: "Dismiss Alert",
                    //       textSize: 12,
                    //       textColor: pinkColor,
                    //       underline: true,
                    //       fontWeight: FontWeight.w500,
                    //     ),
                    //   ],
                    // ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Expanded(
                        child: isLoading
                            ? CustomWidgets.cupertino()
                            : TabBarView(
                                physics: const NeverScrollableScrollPhysics(),
                                controller: tabController,
                                children: [
                                    pageEventDetail(eventData),
                                    NewRequestResourceTab(
                                      tabController1: tabController1,
                                      approvedEventResourceController:
                                          adminEventResourceController,
                                      eventData: eventData,
                                    ),
                                    pageEventLogs()
                                  ]))
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  pageEventLogs() {
    return Obx(() {
      return (newRequestController.requestLogsList.isEmpty)
          ? const Center(
              child: CustomText(
                text: "No Logs Found",
                textColor: whiteColor,
              ),
            )
          : ListView.builder(
              shrinkWrap: true,
              itemCount: newRequestController.requestLogsList.length,
              itemBuilder: (context, index) {
                EventLogsModel model =
                    newRequestController.requestLogsList[index];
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
                                                event
                                                    .eventData?.eventTimeZone ??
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

  pageEventDetail(dynamic events) {
    return Obx(() {
      event = newRequestController.newRequestDetailModel.value;
      dynamic eventData = event.eventData;
      ContactInformationData contactInformationData =
          event.contactInformationData ?? ContactInformationData();
      List<SessionData> sessionData = event.sessionData ?? [];
      List<UserData> getAllActiveCoordinatorsList = // CHANGED: variable name
          submittedUserAdminController
              .getAllActiveCoordinatorsList; // CHANGED: use getAllActiveCoordinatorsList
      return NewRequestEventDetailTab(
          getAllActiveCoordinatorsList:
              getAllActiveCoordinatorsList, // CHANGED: parameter name
          event: event,
          eventData: eventData,
          contactInformationData: contactInformationData,
          sessionData: sessionData,
          newRequestController: newRequestController,
          notesController: notesController,
          notesMessageController: notesMessageController,
          selectedCoordinator: selectedCoordinator,
          events: events);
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

  Widget coordinatorsChips(final List<CoordinatorData> coordinators) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Wrap(
        spacing: 8.0,
        runSpacing: 4.0,
        children: coordinators
            .map((role) => Chip(
                  padding: const EdgeInsets.all(0),
                  labelPadding: EdgeInsets.zero,
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(width: 8),
                      Text(
                        role.fullName ?? "",
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      if (role.userRole == "FreelanceEC") ...[
                        const SizedBox(width: 6),
                        FreelanceBadge().freelanceBadge(role),
                      ],
                      const SizedBox(width: 8),
                    ],
                  ),
                  backgroundColor: pinkColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                        50), // Adjust to make the chip cylindrical
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class CoordinatorListDisplay extends StatelessWidget {
  final List<CoordinatorData> selectedItems;
  final String? heading;

  const CoordinatorListDisplay({
    super.key,
    required this.selectedItems,
    this.heading,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if ((heading ?? "").isNotEmpty)
          Text(
            heading ?? "",
            style: TextStyle(
              color: whiteColor,
              fontWeight: FontWeight.w400,
              fontSize: 15.sp,
            ),
          ),
        SizedBox(height: (heading ?? "").isNotEmpty ? .5.h : 0),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            runAlignment: WrapAlignment.center,
            spacing: 8.0,
            runSpacing: 4.0,
            children: selectedItems.map((CoordinatorData coordinator) {
              return Chip(
                padding: const EdgeInsets.all(0),
                labelPadding: EdgeInsets.zero,
                deleteIcon: const Icon(
                  Icons.info_outline,
                  color: Colors.white,
                  size: 18,
                ),
                onDeleted: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        backgroundColor: Colors.transparent,
                        content: Container(
                          margin: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                              color: blackColor,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: pinkColor, width: 1)),
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Name: ${coordinator.fullName ?? ""}',
                                style: const TextStyle(color: Colors.white),
                              ),
                              Text(
                                'Email: ${coordinator.email ?? ""}',
                                style: const TextStyle(color: Colors.white),
                              ),
                              Text(
                                'Phone: ${coordinator.mobile ?? ""}',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(width: 8),
                    Text(
                      coordinator.fullName ?? "",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                    if (coordinator.userRole == "FreelanceEC") ...[
                      const SizedBox(width: 6),
                      FreelanceBadge().freelanceBadge(coordinator),
                    ],
                  ],
                ),
                backgroundColor: pinkColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class CoordinatorDropdownButton extends StatelessWidget {
  final List<CoordinatorData> items;
  final List<CoordinatorData>? selectedItems;
  final String? heading;
  final String? hint;
  final ValueChanged<String?> onChanged;
  final ValueChanged<String?> onDeleted;

  const CoordinatorDropdownButton({
    super.key,
    required this.items,
    this.selectedItems,
    required this.onChanged,
    required this.onDeleted,
    this.heading,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Visibility(
          visible: (heading ?? "").isNotEmpty,
          child: Text(
            heading ?? "",
            style: TextStyle(
              color: whiteColor,
              fontWeight: FontWeight.w400,
              fontSize: 15.sp,
            ),
          ),
        ),
        SizedBox(height: (heading ?? "").isNotEmpty ? .5.h : 0),
        Stack(
          children: [
            //  CustomSearchDropdown<UserData>(
            //     heading: "Select Airport",
            //     items: items.map((CoordinatorData e) => UserData(
            //           firstName: e.fullName ?? "",
            //           sId: e.sId,
            //         )).toList(),
            //     displayText: (e) => e.firstName ?? "Unnamed",
            //     selectedValue: "",
            //     onChanged: (airport) {
            //       // log("Selected airport: ${airport.airportName}");
            //       // Do your logic
            //     },
            //   ),
            Container(
              height: 6.h,
              width: MediaQuery.of(context).orientation == Orientation.portrait
                  ? MediaQuery.of(context).size.width
                  : MediaQuery.of(context).size.width * 0.8,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                border: Border.all(color: whiteColor, width: 0.8),
                borderRadius: BorderRadius.circular(5),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton(
                  selectedItemBuilder: (context) {
                    return selectedItems?.map((CoordinatorData value) {
                          return Chip(
                            label: Text(
                              value.fullName ?? "",
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                            backgroundColor: pinkColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  50), // Adjust to make the chip cylindrical
                            ),
                          );
                        }).toList() ??
                        [];
                  },
                  hint: (selectedItems?.isEmpty ?? true)
                      ? Text(
                          hint?.isNotEmpty == true
                              ? hint! // Use the passed hint
                              : "Select Coordinator", // Default hint
                          style: TextStyle(
                            fontSize: isTab() ? 8.sp : 12.sp,
                            fontWeight: FontWeight.w500,
                            color: lightWhiteColor,
                          ),
                        )
                      : null,
                  icon: const Icon(Icons.keyboard_arrow_down,
                      color: Colors.white),
                  iconEnabledColor: Colors.white,
                  isExpanded: true,
                  isDense: true,
                  dropdownColor: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  items: items.map((CoordinatorData value) {
                    return DropdownMenuItem<String>(
                      value: value.sId,
                      child: Text(
                        value.fullName ?? "",
                        style: TextStyle(
                          fontSize: isTab() ? 8.sp : 11.sp,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: onChanged,
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 35,
              left: 2.w,
              child: Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Wrap(
                    spacing: 8.0,
                    runSpacing: 4.0,
                    children: selectedItems
                            ?.map(
                              (role) => GestureDetector(
                                onTap: () {
                                  selectedItems?.remove(role);
                                  onDeleted(role.sId);
                                },
                                child: Chip(
                                  padding: const EdgeInsets.all(0),
                                  labelPadding: EdgeInsets.zero,
                                  label: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const SizedBox(width: 8),
                                      Text(
                                        role.fullName ?? "",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                      if (role.userRole == "FreelanceEC") ...[
                                        const SizedBox(width: 6),
                                        FreelanceBadge().freelanceBadge(role),
                                      ],
                                      const SizedBox(
                                        width: 8,
                                      ),
                                      const Icon(
                                        Icons.close,
                                        color: whiteColor,
                                        size: 15,
                                      ),
                                    ],
                                  ),
                                  backgroundColor: pinkColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        50), // Adjust to make the chip cylindrical
                                  ),
                                ),
                              ),
                            )
                            .toList() ??
                        [],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
