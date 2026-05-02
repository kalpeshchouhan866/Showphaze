import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/event_estimate_model.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/save_draft/controller/admin_save_draft_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/three_dots_button.dart';
import 'package:showphaze/ui/client_side/edit_event/action_request_edit_event.dart';
import 'package:showphaze/ui/client_side/edit_event/edit_event.dart';
import 'package:showphaze/ui/client_side/edit_event/event_edit_event.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/common_notes_widget.dart';
import 'package:showphaze/widgets/custom_calendar.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:super_tooltip/super_tooltip.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';

class ClientHomeScreen extends StatefulWidget {
  int? tabIndex;
  ClientHomeScreen({super.key, this.tabIndex});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen>
    with TickerProviderStateMixin {
  // Map to store controllers for each item
  final Map<int, SuperTooltipController> _controllers = {};
  late TabController tabController;
  final submittedEventsController = Get.put(SubmittedEventsController());
  final adminSaveDraftController = Get.put(AdminSaveDraftController());
  OnboardingController onboardingController = Get.put(OnboardingController());

  /// Event Contact Controller.
  final nameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final companyController = TextEditingController();

  /// Event Edit Controller
  final eventNameController = TextEditingController();
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();
  final venueController = TextEditingController();
  final poNumberController = TextEditingController();
  final venueAddress1Controller = TextEditingController();
  final venueAddress2Controller = TextEditingController();
  final venueCityController = TextEditingController();
  final venueStateController = TextEditingController();
  final venueZipCodeController = TextEditingController();

  bool? isCreateEvent = false;
  UserModel? userModel;
  String? status;

  @override
  void initState() {
    userModel = Get.find<Storage>().restoreUserData();
    onboardingController.updateUserProfile();

    tabController = TabController(length: 3, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });
    _setupScrollListeners();
    log('tabIndex: ${widget.tabIndex}');
    submittedEventsController.updateUserProfile();
    // submittedEventsController.hitGetNewRequestApi();
    if (widget.tabIndex != null) {
      tabController.index = widget.tabIndex ?? 0;
      if (widget.tabIndex == 0) {
        submittedEventsController.hitGetNewRequestApi();
      }
      if (widget.tabIndex == 1) {
        submittedEventsController
            .hitGetClientActionRequiredApi(userModel?.id ?? "");
      }
      if (widget.tabIndex == 2) {
        submittedEventsController.hitGetEventsApi();
      }
    } else {
      Future.wait<void>([
        submittedEventsController.hitGetNewRequestApi(),
        // If user is not approved, we don't need to hit the other APIs
        if (userModel?.isApproved ?? false)
          submittedEventsController
              .hitGetClientActionRequiredApi(userModel?.id ?? ""),
        if (userModel?.isApproved ?? false)
          submittedEventsController.hitGetEventsApi(),
      ]).then((value) {
        setState(() {});
      }).catchError((error) {
        log("Error: $error");
      });
    }

    isCreateEvent = Get.arguments?["isFromBuildEvent"] ?? false;
    log("isCreateEvent: $isCreateEvent");

    super.initState();
  }

  void _setupScrollListeners() {
    // Approved Events pagination
    submittedEventsController.eventClientScroll.addListener(() {
      if (submittedEventsController.eventClientScroll.position.pixels ==
          submittedEventsController
              .eventClientScroll.position.maxScrollExtent) {
        // User reached bottom - load more if available
        if (submittedEventsController.page.value <
            submittedEventsController.totalPages.value) {
          log("🔥 Loading more approved events - Page ${submittedEventsController.page.value + 1}");
          submittedEventsController.page.value++;
          submittedEventsController.hitGetEventsApi();
        }
      }
    });

    // Optional: Add pagination for other tabs too
    submittedEventsController.newRequestClientScroll.addListener(() {
      if (submittedEventsController.newRequestClientScroll.position.pixels ==
          submittedEventsController
              .newRequestClientScroll.position.maxScrollExtent) {
        if (submittedEventsController.page.value <
            submittedEventsController.totalPages.value) {
          submittedEventsController.page.value++;
          submittedEventsController.hitGetNewRequestApi();
        }
      }
    });

    submittedEventsController.actionRequiredClientScroll.addListener(() {
      if (submittedEventsController
              .actionRequiredClientScroll.position.pixels ==
          submittedEventsController
              .actionRequiredClientScroll.position.maxScrollExtent) {
        if (submittedEventsController.page.value <
            submittedEventsController.totalPages.value) {
          submittedEventsController.page.value++;
          submittedEventsController
              .hitGetClientActionRequiredApi(userModel?.id ?? "");
        }
      }
    });
  }

  @override
  void dispose() {
    // Dispose all tooltip controllers
    _controllers.forEach((_, controller) => controller.dispose());

    // 🔥 ADD THIS: Remove scroll listeners
    submittedEventsController.eventClientScroll.removeListener(() {});
    submittedEventsController.newRequestClientScroll.removeListener(() {});
    submittedEventsController.actionRequiredClientScroll.removeListener(() {});

    super.dispose();
  }

  void _showCustomDatePicker(BuildContext context, bool isStartDate,
      TextEditingController controller, Function(DateTime?) onDatePicked) {
    DateTime selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            isStartDate ? "Select Start Date" : "Select End Date",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: CustomCalendar(
              selectedDate: selectedDate,
              controller: controller,
              onDatePicked: (pickedDate) {
                if (pickedDate != null) {
                  // controller.text =
                  //     "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
                  controller.text = DateFormat('MM/dd/yyyy').format(
                      DateFormat('yyyy-MM-dd').parse(pickedDate.toString()));
                } else {
                  // controller.clear();
                }
                onDatePicked(pickedDate);
                // submittedEventsController.hitNewRequestsSuperAdminApi(
                //     startDate: isStartDate ? controller.text : "",
                //     endDate: isStartDate ? "" : controller.text);
                Navigator.pop(context);
              },
            ),
          ),
        );
      },
    );
  }

  _showSessionCalenderFilterOption(
      dynamic offset, VoidCallback onTap, VoidCallback onClear) {
    showMenu(
        color: blackColor,
        context: context,
        position:
            RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
        items: [
          PopupMenuItem(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () {
                      _showCustomDatePicker(
                        context,
                        true,
                        submittedEventsController.startDateController,
                        (date) {
                          // submittedEventsController
                          //     .hitNewRequestsSuperAdminApi(
                          //   startDate: submittedEventsController
                          //       .startDateController.text,
                          //   endDate: submittedEventsController
                          //       .endDateController.text,
                          // );
                          onTap();
                        },
                      );
                    },
                    child: CustomTextField(
                      heading: "Start Date  ",
                      controller: submittedEventsController.startDateController,
                      hintText: "E MM/dd/yyyy",
                      suffixIcon: 'assets/images/ic_calender.png',
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      enabled: false,
                    ),
                  ),
                ],
              )),
          PopupMenuItem(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 1.h,
                  ),
                  InkWell(
                    onTap: () {
                      _showCustomDatePicker(
                        context,
                        false,
                        submittedEventsController.endDateController,
                        (date) {
                          // submittedEventsController
                          //     .hitNewRequestsSuperAdminApi(
                          //   startDate: submittedEventsController
                          //       .startDateController.text,
                          //   endDate: submittedEventsController
                          //       .endDateController.text,
                          // );
                          onTap();
                        },
                      );
                    },
                    child: CustomTextField(
                      heading: "End Date  ",
                      controller: submittedEventsController.endDateController,
                      hintText: "E MM/dd/yyyy",
                      suffixIcon: 'assets/images/ic_calender.png',
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      enabled: false,
                    ),
                  )
                ],
              )),
          PopupMenuItem(
              enabled: false,
              child: Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                      onTap: () {
                        if (submittedEventsController
                                .startDateController.text.isNotEmpty ||
                            submittedEventsController
                                .endDateController.text.isNotEmpty) {
                          onClear();
                        }

                        submittedEventsController.startDateController.clear();

                        submittedEventsController.endDateController.clear();
                      },
                      child: const CustomText(
                        text: "Clear",
                        textColor: pinkColor,
                        textSize: 11,
                      )))),
        ]);
  }

  // void _showDateSelectionDialog(BuildContext context, VoidCallback onTap) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         backgroundColor: appColor,
  //         // title: const Text("Select Dates"),
  //         content: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           crossAxisAlignment: CrossAxisAlignment.center,
  //           children: [
  //             // Start Date Field with Clear Option
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.center,
  //               children: [
  //                 Expanded(
  //                   child: InkWell(
  //                     onTap: () {
  //                       _showCustomDatePicker(
  //                         context,
  //                         true,
  //                         submittedEventsController.startDateController,
  //                         (date) {
  //                           // submittedEventsController
  //                           //     .hitNewRequestsSuperAdminApi(
  //                           //   startDate: submittedEventsController
  //                           //       .startDateController.text,
  //                           //   endDate: submittedEventsController
  //                           //       .endDateController.text,
  //                           // );
  //                           onTap();
  //                         },
  //                       );
  //                     },
  //                     child: CustomTextField(
  //                       heading: "Start Date  ",
  //                       controller:
  //                           submittedEventsController.startDateController,
  //                       hintText: "E MM/dd/yyyy",
  //                       suffixIcon: 'assets/images/ic_calender.png',
  //                       textInputType: TextInputType.text,
  //                       textInputAction: TextInputAction.next,
  //                       enabled: false,
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //             const SizedBox(height: 10),
  //
  //             // End Date Field with Clear Option
  //             Row(
  //               mainAxisAlignment: MainAxisAlignment.center,
  //               children: [
  //                 Expanded(
  //                   child: InkWell(
  //                     onTap: () {
  //                       _showCustomDatePicker(
  //                         context,
  //                         false,
  //                         submittedEventsController.endDateController,
  //                         (date) {
  //                           // submittedEventsController
  //                           //     .hitNewRequestsSuperAdminApi(
  //                           //   startDate: submittedEventsController
  //                           //       .startDateController.text,
  //                           //   endDate: submittedEventsController
  //                           //       .endDateController.text,
  //                           // );
  //                           onTap();
  //                         },
  //                       );
  //                     },
  //                     child: CustomTextField(
  //                       heading: "End Date  ",
  //                       controller: submittedEventsController.endDateController,
  //                       hintText: "E MM/dd/yyyy",
  //                       suffixIcon: 'assets/images/ic_calender.png',
  //                       textInputType: TextInputType.text,
  //                       textInputAction: TextInputAction.next,
  //                       enabled: false,
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ],
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () {
  //               Navigator.pop(context);
  //             },
  //             child: CustomText(
  //               text: "Cancel",
  //               textSize: 12,
  //               textColor: whiteColor,
  //             ),
  //           ),
  //           // TextButton(
  //           //   onPressed: () {
  //           //     // Handle save action
  //           //     log("Start Date: ${startDateController.text}");
  //           //     log("End Date: ${endDateController.text}");
  //           //     Navigator.pop(context);
  //           //   },
  //           //   child: const Text("Save"),
  //           // ),
  //         ],
  //       );
  //     },
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          CommonHeading(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                children: [
                  if (userModel?.isApproved ?? false)
                    Container(
                      height: 5.5.h,
                      decoration: BoxDecoration(
                          border: Border.all(color: pinkColor, width: 2),
                          borderRadius: BorderRadius.circular(5)),
                      child: Row(
                        children: [
                          Expanded(
                            child: TabBar(
                              onTap: (index) {
                                if (index == 0) {
                                  submittedEventsController.page.value = 1;
                                  // 🔥 ADD THIS: Load data when switching to tab
                                  submittedEventsController
                                      .hitGetNewRequestApi();
                                }
                                if (index == 1) {
                                  submittedEventsController.page.value = 1;
                                  // 🔥 ADD THIS: Load data when switching to tab
                                  submittedEventsController
                                      .hitGetClientActionRequiredApi(
                                          userModel?.id ?? "");
                                }
                                if (index == 2) {
                                  submittedEventsController.page.value = 1;
                                  // 🔥 ADD THIS: Load data when switching to tab
                                  submittedEventsController.hitGetEventsApi();
                                }
                              },
                              indicatorSize: TabBarIndicatorSize.tab,
                              labelStyle: TextStyle(
                                  fontSize: isTab() ? 8.sp : 9.5.sp,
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
                                FittedBox(
                                  child: Tab(
                                    text: 'New Requests',
                                  ),
                                ),
                                FittedBox(
                                  child: Tab(
                                    text: 'Review Estimate',
                                  ),
                                ),
                                FittedBox(
                                  child: Tab(
                                    text: 'Approved Events',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTapDown: (tapDownDetails) {
                              final offset = tapDownDetails.globalPosition;
                              showMenu(
                                  context: context,
                                  position: RelativeRect.fromLTRB(offset.dx,
                                      offset.dy, offset.dx, offset.dy),
                                  items: [
                                    PopupMenuItem(
                                      onTap: () {
                                        adminSaveDraftController
                                            .isFromClient.value = true;
                                        Get.toNamed(
                                            Routes.adminSaveDraftScreen);
                                      },
                                      child: CustomText(
                                        text: "Saved Drafts",
                                        fontWeight: FontWeight.w500,
                                        textSize: isTab() ? 3.sp : 8.sp,
                                        textColor: pinkColor,
                                      ),
                                    ),
                                  ]);
                            },
                            child: Container(
                              // margin: const EdgeInsets.symmetric(horizontal: 8),
                              height: 5.h,
                              width: 8.5.w,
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
                                // borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: whiteColor),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.more_vert,
                                  color: blackColor,
                                  size: isTab() ? 30 : 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (userModel?.isApproved ?? false)
                    SizedBox(
                      height: 1.h,
                    ),
                  // Obx(() => Column(
                  //       children: [
                  //         if (submittedEventsController
                  //             .isClientSearchEnable.value)
                  //           CustomText(
                  //             text:
                  //                 "Search results for: ${submittedEventsController.searchClientController.value.text}",
                  //             textColor: whiteColor,
                  //             textSize: 12,
                  //           ),
                  //       ],
                  //     )),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Expanded(
                      child: TabBarView(
                          physics: const NeverScrollableScrollPhysics(),
                          controller: tabController,
                          children: [
                        RefreshIndicator(
                          color: whiteColor,
                          backgroundColor: pinkColor,
                          onRefresh: () async {
                            submittedEventsController.page.value = 1;

                            await submittedEventsController
                                .hitGetNewRequestApi();
                          },
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Expanded(
                                    child: Center(
                                      child: CustomText(
                                        text: "New Requests",
                                        textColor: whiteColor,
                                        textSize: 16,
                                      ),
                                    ),
                                  ),
                                  if (userModel?.isApproved ?? false)
                                    CommonNotesWidget(),
                                  if (userModel?.isApproved ?? false)
                                    SizedBox(
                                      width: 2.w,
                                    ),
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () {
                                        Get.toNamed(
                                            Routes.clientEventSearchScreen);
                                      },
                                      child: CustomTextField(
                                        enabled: false,
                                        controller: TextEditingController(),
                                        // onSumbit: (value) {
                                        //   if ((value ?? "").isNotEmpty) {
                                        //     submittedEventsController
                                        //         .isClientSearchEnable.value = true;
                                        //
                                        //     submittedEventsController
                                        //         .hitGetAllEventsClientApi(
                                        //             eventName: value ?? "");
                                        //   } else {
                                        //     submittedEventsController
                                        //         .isClientSearchEnable.value = false;
                                        //   }
                                        //   return null;
                                        // },
                                        // onChanged: (value) {
                                        //   if ((value ?? "").isNotEmpty) {
                                        //   } else {
                                        //     submittedEventsController
                                        //         .isClientSearchEnable.value = false;
                                        //   }
                                        //   return null;
                                        // },
                                        textInputAction: TextInputAction.search,
                                        hintText:
                                            "Type here to search an event...",
                                        maxLines: 1,
                                        prefixIcon:
                                            "assets/images/ic_search.png",
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 1.5.w,
                                  ),
                                  InkWell(
                                    onTapDown: (tapDownDetails) {
                                      _showSessionCalenderFilterOption(
                                        tapDownDetails.globalPosition,
                                        () {
                                          submittedEventsController
                                              .hitGetNewRequestApi(
                                            startDate: submittedEventsController
                                                    .startDateController
                                                    .text
                                                    .isEmpty
                                                ? ""
                                                : DateFormat('yyyy-MM-dd').format(
                                                    DateFormat('MM/dd/yyyy').parse(
                                                        submittedEventsController
                                                            .startDateController
                                                            .text)),
                                            endDate: submittedEventsController
                                                    .endDateController
                                                    .text
                                                    .isEmpty
                                                ? ""
                                                : DateFormat('yyyy-MM-dd').format(
                                                    DateFormat('MM/dd/yyyy').parse(
                                                        submittedEventsController
                                                            .endDateController
                                                            .text)),
                                          );
                                        },
                                        () {
                                          submittedEventsController
                                              .hitGetNewRequestApi();
                                        },
                                      );
                                    },
                                    child: calendarIcon(),
                                  ),
                                  if (userModel?.isApproved == false)
                                    SizedBox(
                                      width: 1.5.w,
                                    ),
                                  if (userModel?.isApproved == false)
                                    GestureDetector(
                                      onTapDown: (tapDownDetails) {
                                        final offset =
                                            tapDownDetails.globalPosition;
                                        showMenu(
                                            context: context,
                                            position: RelativeRect.fromLTRB(
                                                offset.dx,
                                                offset.dy,
                                                offset.dx,
                                                offset.dy),
                                            items: [
                                              PopupMenuItem(
                                                onTap: () {
                                                  adminSaveDraftController
                                                      .isFromClient
                                                      .value = true;
                                                  Get.toNamed(Routes
                                                      .adminSaveDraftScreen);
                                                },
                                                child: CustomText(
                                                  text: "Saved Drafts",
                                                  fontWeight: FontWeight.w500,
                                                  textSize:
                                                      isTab() ? 3.sp : 8.sp,
                                                  textColor: pinkColor,
                                                ),
                                              ),
                                            ]);
                                      },
                                      child: Container(
                                        // margin: const EdgeInsets.symmetric(horizontal: 8),
                                        height: 5.5.h,
                                        width: 7.5.w,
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
                                          // borderRadius: BorderRadius.circular(5),
                                          border: Border.all(color: whiteColor),
                                        ),
                                        child: Center(
                                          child: Icon(
                                            Icons.more_vert,
                                            color: blackColor,
                                            size: isTab() ? 30 : 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Expanded(child: Obx(() {
                                List<dynamic> newRequestList =
                                    submittedEventsController
                                            .isClientSearchEnable.value
                                        ? submittedEventsController
                                            .allClientSearchEventModel
                                        : submittedEventsController
                                            .newRequestList;

                                return ListView.builder(
                                    controller: submittedEventsController
                                        .newRequestClientScroll,
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount: newRequestList.length,
                                    itemBuilder: (context, index) {
                                      dynamic model = newRequestList[index];
                                      if (model.submitted &&
                                          !model.isDeleted &&
                                          !model.approved &&
                                          !model.isEstimateGenerated) {
                                        status = "New Request";
                                      } else if (model.submitted &&
                                          !model.isDeleted &&
                                          !model.isRejected &&
                                          model.isEstimateGenerated &&
                                          !model.approved) {
                                        status = "Action required";
                                      } else if (model.submitted &&
                                          !model.isDeleted &&
                                          !model.isRejected &&
                                          model.isEstimateGenerated &&
                                          model.clientApproved &&
                                          model.approved) {
                                        status = "Events";
                                      }
                                      return InkWell(
                                        onTap: () {
                                          if (submittedEventsController
                                              .searchClientController
                                              .value
                                              .text
                                              .isNotEmpty) {
                                            if (model.submitted &&
                                                !model.isDeleted &&
                                                !model.approved &&
                                                !model.isEstimateGenerated) {
                                              submittedEventsController.eventId
                                                  .value = model.sId ?? "";
                                              Get.toNamed(Routes
                                                  .submittedEventDetailScreen);
                                            } else if (model.submitted &&
                                                !model.isDeleted &&
                                                !model.isRejected &&
                                                model.isEstimateGenerated &&
                                                !model.approved) {
                                              submittedEventsController.eventId
                                                  .value = model.sId ?? "";

                                              Get.toNamed(
                                                  Routes
                                                      .actionRequireDetailScreen,
                                                  arguments: model.sId ?? "");
                                            } else if (model.submitted &&
                                                !model.isDeleted &&
                                                !model.isRejected &&
                                                model.isEstimateGenerated &&
                                                model.clientApproved &&
                                                model.approved) {
                                              submittedEventsController.eventId
                                                  .value = model.sId ?? "";
                                              Get.toNamed(
                                                  Routes
                                                      .clientEventDetailScreen,
                                                  arguments: model.sId);
                                            }
                                          } else {
                                            submittedEventsController.eventId
                                                .value = model.sId ?? "";
                                            Get.toNamed(Routes
                                                .submittedEventDetailScreen);
                                          }
                                        },
                                        // onLongPress: () {
                                        //   submittedEventsController
                                        //       .eventId.value = model.sId ?? "";
                                        //   _showDialogNewRequest(
                                        //       model, index, 1);
                                        // },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 10),
                                          margin:
                                              const EdgeInsets.only(bottom: 10),
                                          decoration: BoxDecoration(
                                              color: model.isRejected!
                                                  ? redColor.withAlpha(60)
                                                  : index.isEven
                                                      ? whiteColor.withAlpha(30)
                                                      : Colors.transparent,
                                              border: Border.all(
                                                  color:
                                                      whiteColor.withAlpha(30),
                                                  width: 1.5),
                                              borderRadius:
                                                  BorderRadius.circular(5)),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (submittedEventsController
                                                  .searchController
                                                  .value
                                                  .text
                                                  .isNotEmpty)
                                                CustomText(
                                                  text: "Status: $status",
                                                  textColor: pinkColor,
                                                  textSize: 9,
                                                ),
                                              Row(
                                                children: [
                                                  Expanded(
                                                      flex: 40,
                                                      child: CustomText(
                                                        // start date - end date
                                                        text:
                                                            "${CustomWidgets.formattedStringDates(model.eventStart ?? '')}\n${CustomWidgets.formattedStringDates(model.eventEnd ?? '')}",
                                                        textColor: whiteColor,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        textSize: 9,
                                                        maxlines: 2,
                                                      )),
                                                  Expanded(
                                                      flex: 38,
                                                      child: CustomText(
                                                        text: model.eventName ??
                                                            "N/A",
                                                        textAlign:
                                                            TextAlign.center,
                                                        textColor: whiteColor,
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        textSize: 9,
                                                      )),

                                                  Expanded(
                                                    flex: 38,
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .end,
                                                      children: [
                                                        CustomText(
                                                          text: CustomWidgets
                                                              .formatEventAddress(
                                                            venue:
                                                                model.venue ??
                                                                    "",
                                                            venueAddressLine1:
                                                                model.venueAddressLine1 ??
                                                                    "",
                                                            venueAddressLine2:
                                                                model.venueAddressLine2 ??
                                                                    "",
                                                            venueCity: model
                                                                    .venueCity ??
                                                                "",
                                                            venueState: model
                                                                    .venueState ??
                                                                "",
                                                            venueZipCode: model
                                                                    .venueZipCode ??
                                                                "",
                                                          ),
                                                          textAlign:
                                                              TextAlign.end,
                                                          textColor: whiteColor,
                                                          fontWeight:
                                                              FontWeight.w300,
                                                          textSize: 9,
                                                          maxlines: 3,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    width: 2.w,
                                                  ),
                                                  // if (userModel?.userRole != "coordinator")
                                                  ThreeDotsButton(onTapDown:
                                                      (tapDownDetails) {
                                                    showThreeOptionsDialog(
                                                        tapDownDetails
                                                            .globalPosition,
                                                        model,
                                                        index,
                                                        "newRequest");
                                                  })
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    });
                              })),
                              CustomStrokeBtn(
                                  onTap: () {
                                    Get.toNamed(Routes.buildYourEventScreen,
                                        arguments: {'isCreatingEvent': true});

                                    // setState(() {
                                    //   isCreateEvent = true;
                                    // });
                                  },
                                  title: "Create Event"),
                              SizedBox(
                                height: 1.h,
                              ),
                            ],
                          ),
                        ),
                        RefreshIndicator(
                          backgroundColor: pinkColor,
                          color: whiteColor,
                          onRefresh: () async {
                            submittedEventsController.page.value = 1;

                            await submittedEventsController
                                .hitGetClientActionRequiredApi(
                                    userModel?.id ?? "");
                          },
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Expanded(
                                    child: Center(
                                      child: CustomText(
                                        text: "Estimates",
                                        textColor: whiteColor,
                                        textSize: 16,
                                      ),
                                    ),
                                  ),
                                  CommonNotesWidget(),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () {
                                        Get.toNamed(
                                            Routes.clientEventSearchScreen);
                                      },
                                      child: CustomTextField(
                                        controller: TextEditingController(),
                                        enabled: false,
                                        maxLines: 1,
                                        textInputAction: TextInputAction.search,
                                        hintText:
                                            "Type here to search an event...",
                                        prefixIcon:
                                            "assets/images/ic_search.png",
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 1.5.w,
                                  ),
                                  InkWell(
                                    onTapDown: (tapDownDetails) {
                                      _showSessionCalenderFilterOption(
                                        tapDownDetails.globalPosition,
                                        () {
                                          submittedEventsController
                                              .hitGetClientActionRequiredApi(
                                            userModel?.id ?? "",
                                            startDate: submittedEventsController
                                                    .startDateController
                                                    .text
                                                    .isEmpty
                                                ? ""
                                                : DateFormat('yyyy-MM-dd').format(
                                                    DateFormat('MM/dd/yyyy').parse(
                                                        submittedEventsController
                                                            .startDateController
                                                            .text)),
                                            endDate: submittedEventsController
                                                    .endDateController
                                                    .text
                                                    .isEmpty
                                                ? ""
                                                : DateFormat('yyyy-MM-dd').format(
                                                    DateFormat('MM/dd/yyyy').parse(
                                                        submittedEventsController
                                                            .endDateController
                                                            .text)),
                                          );
                                        },
                                        () {
                                          submittedEventsController
                                              .hitGetClientActionRequiredApi(
                                                  userModel?.id ?? "");
                                        },
                                      );
                                    },
                                    child: calendarIcon(),
                                  )
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Expanded(
                                child: Obx(() {
                                  List<dynamic> actionRequiredList =
                                      submittedEventsController
                                              .isClientSearchEnable.value
                                          ? submittedEventsController
                                              .allClientSearchEventModel
                                          : submittedEventsController
                                              .actionRequiredList;
                                  return ListView.builder(
                                      controller: submittedEventsController
                                          .actionRequiredClientScroll,
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      shrinkWrap: true,
                                      itemCount: actionRequiredList.length,
                                      itemBuilder: (context, index) {
                                        // Get or create the controller for the current index
                                        if (!_controllers.containsKey(index)) {
                                          _controllers[index] =
                                              SuperTooltipController();
                                        }
                                        final SuperTooltipController
                                            controller = _controllers[index]!;
                                        dynamic model =
                                            actionRequiredList[index];
                                        if (model.submitted &&
                                            !model.isDeleted &&
                                            !model.approved &&
                                            !model.isEstimateGenerated) {
                                          status = "New Request";
                                        } else if (model.submitted &&
                                            !model.isDeleted &&
                                            !model.isRejected &&
                                            model.isEstimateGenerated &&
                                            !model.approved) {
                                          status = "Action required";
                                        } else if (model.submitted &&
                                            !model.isDeleted &&
                                            !model.isRejected &&
                                            model.isEstimateGenerated &&
                                            model.clientApproved &&
                                            model.approved) {
                                          status = "Events";
                                        }
                                        return InkWell(
                                          onTap: () {
                                            if (submittedEventsController
                                                .searchClientController
                                                .value
                                                .text
                                                .isNotEmpty) {
                                              if (model.submitted &&
                                                  !model.isDeleted &&
                                                  !model.approved &&
                                                  !model.isEstimateGenerated) {
                                                submittedEventsController
                                                    .eventId
                                                    .value = model.sId ?? "";
                                                Get.toNamed(Routes
                                                    .submittedEventDetailScreen);
                                              } else if (model.submitted &&
                                                  !model.isDeleted &&
                                                  !model.isRejected &&
                                                  model.isEstimateGenerated &&
                                                  !model.approved) {
                                                submittedEventsController
                                                    .eventId
                                                    .value = model.sId ?? "";

                                                Get.toNamed(
                                                    Routes
                                                        .actionRequireDetailScreen,
                                                    arguments: model.sId ?? "");
                                              } else if (model.submitted &&
                                                  !model.isDeleted &&
                                                  !model.isRejected &&
                                                  model.isEstimateGenerated &&
                                                  model.clientApproved &&
                                                  model.approved) {
                                                submittedEventsController
                                                    .eventId
                                                    .value = model.sId ?? "";
                                                Get.toNamed(
                                                    Routes
                                                        .clientEventDetailScreen,
                                                    arguments: model.sId);
                                              }
                                            } else {
                                              submittedEventsController.eventId
                                                  .value = model.sId ?? "";

                                              Get.toNamed(
                                                  Routes
                                                      .actionRequireDetailScreen,
                                                  arguments: model.sId ?? "");
                                            }
                                          },
                                          onLongPress: () {
                                            submittedEventsController.eventId
                                                .value = model.sId ?? "";
                                            _showDialogActionRequest(
                                                model, index, 1);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 10),
                                            margin: const EdgeInsets.only(
                                                bottom: 10),
                                            decoration: BoxDecoration(
                                                color: index.isOdd
                                                    ? whiteColor.withAlpha(30)
                                                    : Colors.transparent,
                                                border: Border.all(
                                                    color: whiteColor
                                                        .withAlpha(30),
                                                    width: 1.5),
                                                borderRadius:
                                                    BorderRadius.circular(5)),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                if (submittedEventsController
                                                    .searchClientController
                                                    .value
                                                    .text
                                                    .isNotEmpty)
                                                  CustomText(
                                                    text: "Status: $status",
                                                    textColor: pinkColor,
                                                    textSize: 9,
                                                  ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                        flex: 40,
                                                        child: CustomText(
                                                          // start date - end date
                                                          text:
                                                              "${CustomWidgets.formattedStringDates(model.eventStart ?? '')}\n${CustomWidgets.formattedStringDates(model.eventEnd ?? '')}",
                                                          textColor: whiteColor,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          textSize: 9,
                                                          maxlines: 2,
                                                        )),
                                                    Expanded(
                                                        flex: 38,
                                                        child: CustomText(
                                                          text:
                                                              model.eventName ??
                                                                  "N/A",
                                                          textAlign:
                                                              TextAlign.center,
                                                          textColor: whiteColor,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          textSize: 9,
                                                        )),

                                                    Expanded(
                                                      flex: 38,
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .end,
                                                        children: [
                                                          CustomText(
                                                            text: CustomWidgets
                                                                .formatEventAddress(
                                                              venue:
                                                                  model.venue ??
                                                                      "",
                                                              venueAddressLine1:
                                                                  model.venueAddressLine1 ??
                                                                      "",
                                                              venueAddressLine2:
                                                                  model.venueAddressLine2 ??
                                                                      "",
                                                              venueCity: model
                                                                      .venueCity ??
                                                                  "",
                                                              venueState: model
                                                                      .venueState ??
                                                                  "",
                                                              venueZipCode:
                                                                  model.venueZipCode ??
                                                                      "",
                                                            ),
                                                            textAlign:
                                                                TextAlign.end,
                                                            textColor:
                                                                whiteColor,
                                                            fontWeight:
                                                                FontWeight.w300,
                                                            textSize: 9,
                                                            maxlines: 3,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 2.w,
                                                    ),
                                                    // if (userModel?.userRole != "coordinator")
                                                    ThreeDotsButton(onTapDown:
                                                        (tapDownDetails) {
                                                      showThreeOptionsDialog(
                                                        tapDownDetails
                                                            .globalPosition,
                                                        model,
                                                        index,
                                                        "actionRequired",
                                                      );
                                                    })
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                const Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    /*GestureDetector(
                                                          onTap: () async {
                                                            // Hide all other tooltips
                                                            _controllers.forEach((key, controller) {
                                                              if (key != index && controller.isVisible) {
                                                                controller.hideTooltip();
                                                              }
                                                            });
                                                            // Show or hide the tooltip for the current item
                                                            if (_controller.isVisible) {
                                                              _controller.hideTooltip();
                                                            } else {
                                                              _controller.showTooltip();
                                                            }
                                                          },
                                                          child: SuperTooltip(
                                                            showBarrier: true,
                                                            controller: _controller,
                                                            popupDirection: TooltipDirection.down,
                                                            backgroundColor: const Color(0xff2f2d2f),
                                                            left: 30,
                                                            right: 30,
                                                            arrowTipDistance: 15.0,
                                                            arrowBaseWidth: 20.0,
                                                            arrowLength: 20.0,
                                                            borderWidth: 2.0,
                                                            constraints: const BoxConstraints(
                                                              minHeight: 0.0,
                                                              maxHeight: 100,
                                                              minWidth: 0.0,
                                                              maxWidth: 100,
                                                            ),
                                                            touchThroughAreaShape: ClipAreaShape.rectangle,
                                                            touchThroughAreaCornerRadius: 30,
                                                            barrierColor: const Color.fromARGB(26, 47, 45, 47),
                                                            content: const Text(
                                                              "Review & Approve Estimate \nLorem ipsum dolor sit amet, consetetur sadipscing elitr,",
                                                              softWrap: true,
                                                              style: TextStyle(
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                            ),
                                                            child: const Image(
                                                              image: AssetImage(
                                                                  "assets/images/ic_info.png"),
                                                              height: 24.0, // Adjust according to your design
                                                            ),
                                                          ),
                                                        ),*/
                                                    CustomText(
                                                      text:
                                                          "Review & Approve Estimate",
                                                      textColor: whiteColor,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      textSize: 11,
                                                    ),
                                                  ],
                                                )
                                              ],
                                            ),
                                          ),
                                        );
                                      });
                                }),
                              ),
                              CustomStrokeBtn(
                                  onTap: () {
                                    Get.toNamed(Routes.buildYourEventScreen,
                                        arguments: {'isCreatingEvent': true});
                                  },
                                  title: "Create Event"),
                              SizedBox(
                                height: 1.h,
                              ),
                            ],
                          ),
                        ),
                        RefreshIndicator(
                          backgroundColor: pinkColor,
                          color: whiteColor,
                          onRefresh: () async {
                            submittedEventsController.page.value = 1;

                            await submittedEventsController.hitGetEventsApi();
                          },
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Expanded(
                                    child: Center(
                                      child: CustomText(
                                        text: "Events",
                                        textColor: whiteColor,
                                        textSize: 16,
                                      ),
                                    ),
                                  ),
                                  CommonNotesWidget(),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () {
                                        Get.toNamed(
                                            Routes.clientEventSearchScreen);
                                      },
                                      child: CustomTextField(
                                        // controller: TextEditingController(),
                                        // onSumbit: (value) {
                                        //   if ((value ?? "").isNotEmpty) {
                                        //     submittedEventsController
                                        //         .eventsSearchEnable.value = true;
                                        //     submittedEventsController
                                        //         .hitGetEventsSearchApi(
                                        //             value ?? "");
                                        //   } else {
                                        //     submittedEventsController
                                        //         .eventsSearchEnable.value = false;
                                        //   }
                                        //   return null;
                                        // },
                                        // onChanged: (value) {
                                        //   if ((value ?? "").isNotEmpty) {
                                        //   } else {
                                        //     submittedEventsController
                                        //         .eventsSearchEnable.value = false;
                                        //   }
                                        //   return null;
                                        // },
                                        controller: TextEditingController(),
                                        enabled: false,
                                        // onSumbit: (value) {
                                        //   if ((value ?? "").isNotEmpty) {
                                        //     submittedEventsController
                                        //         .isClientSearchEnable.value = true;
                                        //
                                        //     submittedEventsController
                                        //         .hitGetAllEventsClientApi(
                                        //             eventName: value ?? "");
                                        //   } else {
                                        //     submittedEventsController
                                        //         .isClientSearchEnable.value = false;
                                        //   }
                                        //   return null;
                                        // },
                                        // onChanged: (value) {
                                        //   if ((value ?? "").isNotEmpty) {
                                        //   } else {
                                        //     submittedEventsController
                                        //         .isClientSearchEnable.value = false;
                                        //   }
                                        //   return null;
                                        // },
                                        textInputAction: TextInputAction.search,
                                        maxLines: 1,

                                        hintText:
                                            "Type here to search an event...",
                                        prefixIcon:
                                            "assets/images/ic_search.png",
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 1.5.w,
                                  ),
                                  InkWell(
                                    onTapDown: (tapDownDetails) {
                                      _showSessionCalenderFilterOption(
                                        tapDownDetails.globalPosition,
                                        () {
                                          submittedEventsController
                                              .hitGetEventsApi(
                                            startDate: submittedEventsController
                                                    .startDateController
                                                    .text
                                                    .isEmpty
                                                ? ""
                                                : DateFormat('yyyy-MM-dd').format(
                                                    DateFormat('MM/dd/yyyy').parse(
                                                        submittedEventsController
                                                            .startDateController
                                                            .text)),
                                            endDate: submittedEventsController
                                                    .endDateController
                                                    .text
                                                    .isEmpty
                                                ? ""
                                                : DateFormat('yyyy-MM-dd').format(
                                                    DateFormat('MM/dd/yyyy').parse(
                                                        submittedEventsController
                                                            .endDateController
                                                            .text)),
                                          );
                                        },
                                        () {
                                          submittedEventsController
                                              .hitGetEventsApi();
                                        },
                                      );
                                    },
                                    child: calendarIcon(),
                                  )
                                ],
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              Expanded(
                                child: Obx(() {
                                  List<dynamic> eventsList =
                                      submittedEventsController
                                              .isClientSearchEnable.value
                                          ? submittedEventsController
                                              .allClientSearchEventModel
                                          : submittedEventsController
                                              .eventsList;
                                  return ListView.builder(
                                      controller: submittedEventsController
                                          .eventClientScroll,
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      shrinkWrap: true,
                                      itemCount: eventsList.length +
                                          (submittedEventsController
                                                  .isLoadingMore.value
                                              ? 1
                                              : 0),
                                      itemBuilder: (context, index) {
                                        if (index == eventsList.length) {
                                          return const Center(
                                            child: Padding(
                                              padding: EdgeInsets.all(16.0),
                                              child: CircularProgressIndicator(
                                                color: whiteColor,
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          );
                                        }
                                        dynamic model = eventsList[index];
                                        if (model.submitted &&
                                            !model.isDeleted &&
                                            !model.approved &&
                                            !model.isEstimateGenerated) {
                                          status = "New Request";
                                        } else if (model.submitted &&
                                            !model.isDeleted &&
                                            !model.isRejected &&
                                            model.isEstimateGenerated &&
                                            !model.approved) {
                                          status = "Action required";
                                        } else if (model.submitted &&
                                            !model.isDeleted &&
                                            !model.isRejected &&
                                            model.isEstimateGenerated &&
                                            model.clientApproved &&
                                            model.approved) {
                                          status = "Events";
                                        }
                                        return InkWell(
                                          onTap: () {
                                            if (submittedEventsController
                                                .searchClientController
                                                .value
                                                .text
                                                .isNotEmpty) {
                                              if (model.submitted &&
                                                  !model.isDeleted &&
                                                  !model.approved &&
                                                  !model.isEstimateGenerated) {
                                                submittedEventsController
                                                    .eventId
                                                    .value = model.sId ?? "";
                                                Get.toNamed(Routes
                                                    .submittedEventDetailScreen);
                                              } else if (model.submitted &&
                                                  !model.isDeleted &&
                                                  !model.isRejected &&
                                                  model.isEstimateGenerated &&
                                                  !model.approved) {
                                                submittedEventsController
                                                    .eventId
                                                    .value = model.sId ?? "";

                                                Get.toNamed(
                                                    Routes
                                                        .actionRequireDetailScreen,
                                                    arguments: model.sId ?? "");
                                              } else if (model.submitted &&
                                                  !model.isDeleted &&
                                                  !model.isRejected &&
                                                  model.isEstimateGenerated &&
                                                  model.clientApproved &&
                                                  model.approved) {
                                                submittedEventsController
                                                    .eventId
                                                    .value = model.sId ?? "";
                                                Get.toNamed(
                                                    Routes
                                                        .clientEventDetailScreen,
                                                    arguments: model.sId);
                                              }
                                            } else {
                                              submittedEventsController.eventId
                                                  .value = model.sId ?? "";
                                              Get.toNamed(
                                                  Routes
                                                      .clientEventDetailScreen,
                                                  arguments: model.sId);
                                            }
                                          },
                                          onLongPress: () {
                                            submittedEventsController.eventId
                                                .value = model.sId ?? "";
                                            _showDialogEvent(model, index, 3);
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 10),
                                            margin: const EdgeInsets.only(
                                                bottom: 10),
                                            decoration: BoxDecoration(
                                                color: index.isOdd
                                                    ? whiteColor.withAlpha(30)
                                                    : Colors.transparent,
                                                border: Border.all(
                                                    color: whiteColor
                                                        .withAlpha(30),
                                                    width: 1.5),
                                                borderRadius:
                                                    BorderRadius.circular(5)),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                if (submittedEventsController
                                                    .searchClientController
                                                    .value
                                                    .text
                                                    .isNotEmpty)
                                                  CustomText(
                                                    text: "Status: $status",
                                                    textColor: pinkColor,
                                                    textSize: 9,
                                                  ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                        flex: 40,
                                                        child: CustomText(
                                                          // start date - end date
                                                          text:
                                                              "${CustomWidgets.formattedStringDates(model.eventStart ?? '')}\n${CustomWidgets.formattedStringDates(model.eventEnd ?? '')}",
                                                          textColor: whiteColor,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          textSize: 9,
                                                          maxlines: 2,
                                                        )),
                                                    Expanded(
                                                        flex: 38,
                                                        child: CustomText(
                                                          text:
                                                              model.eventName ??
                                                                  "N/A",
                                                          textAlign:
                                                              TextAlign.center,
                                                          textColor: whiteColor,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          textSize: 9,
                                                        )),

                                                    Expanded(
                                                      flex: 38,
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .end,
                                                        children: [
                                                          CustomText(
                                                            text: CustomWidgets
                                                                .formatEventAddress(
                                                              venue:
                                                                  model.venue ??
                                                                      "",
                                                              venueAddressLine1:
                                                                  model.venueAddressLine1 ??
                                                                      "",
                                                              venueAddressLine2:
                                                                  model.venueAddressLine2 ??
                                                                      "",
                                                              venueCity: model
                                                                      .venueCity ??
                                                                  "",
                                                              venueState: model
                                                                      .venueState ??
                                                                  "",
                                                              venueZipCode:
                                                                  model.venueZipCode ??
                                                                      "",
                                                            ),
                                                            textAlign:
                                                                TextAlign.end,
                                                            textColor:
                                                                whiteColor,
                                                            fontWeight:
                                                                FontWeight.w300,
                                                            textSize: 9,
                                                            maxlines: 3,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 2.w,
                                                    ),
                                                    // if (userModel?.userRole != "coordinator")
                                                    ThreeDotsButton(onTapDown:
                                                        (tapDownDetails) {
                                                      showThreeOptionsDialog(
                                                        tapDownDetails
                                                            .globalPosition,
                                                        model,
                                                        index,
                                                        "event",
                                                      );
                                                    })
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      });
                                }),
                              ),
                              CustomStrokeBtn(
                                  onTap: () {
                                    Get.toNamed(Routes.buildYourEventScreen,
                                        arguments: {'isCreatingEvent': true});
                                  },
                                  title: "Create Event"),
                              SizedBox(
                                height: 1.h,
                              ),
                            ],
                          ),
                        )
                      ]))
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  commonList(int tabIndex) {
    return ListView.builder(
        shrinkWrap: true,
        itemCount: 6,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () {
              Get.toNamed(Routes.submittedEventDetailScreen);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                  color: index.isOdd
                      ? whiteColor.withAlpha(30)
                      : Colors.transparent,
                  border:
                      Border.all(color: whiteColor.withAlpha(30), width: 1.5),
                  borderRadius: BorderRadius.circular(5)),
              child: Row(
                children: [
                  const Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: "Event Name Here",
                        textColor: whiteColor,
                        fontWeight: FontWeight.w400,
                        textSize: 12,
                      ),
                      CustomText(
                        text: "Venue Name Here",
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 10,
                      ),
                    ],
                  )),
                  Expanded(
                      child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: "Start Date:",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 9,
                          ),
                          CustomText(
                            text: "End Date:",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w300,
                            textSize: 9,
                          ),
                        ],
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      const Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          CustomText(
                            text: "Jan 12, 2024",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w500,
                            textSize: 10,
                          ),
                          CustomText(
                            text: "Jan 12, 2024",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w500,
                            textSize: 10,
                          ),
                        ],
                      ),
                    ],
                  ))
                ],
              ),
            ),
          );
        });
  }

  Widget calendarIcon() {
    return Container(
      height: 5.5.h,
      width: 5.5.h,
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
      child: Center(
        child: Icon(
          Icons.calendar_month_rounded,
          color: whiteColor,
          size: isTab() ? 3.4.h : 25,
        ),
      ),
    );
  }

  void showThreeOptionsDialog(
      Offset position, dynamic model, int index, String comeFrom) {
    showMenu(
      context: Get.context!,
      position: RelativeRect.fromLTRB(position.dx, position.dy, 0, 0),
      items: [
        PopupMenuItem(
          onTap: () {
            submittedEventsController.eventId.value = model.sId ?? "";
            if (comeFrom == "newRequest") {
              _showDialogNewRequest(model, index, 1);
            } else if (comeFrom == "actionRequired") {
              _showDialogActionRequest(model, index, 1);
            } else {
              _showDialogEvent(model, index, 1);
            }
          },
          value: 'edit',
          child: Row(
            children: [
              Icon(
                size: isTab() ? 30 : 24,
                Icons.edit,
                color: pinkColor,
              ),
              SizedBox(
                width: 2.w,
              ),
              CustomText(
                text: "Edit",
                textSize: isTab() ? 4.sp : 8.sp,
                textColor: pinkColor,
              ),
            ],
          ),
        ),
        if (comeFrom == "newRequest")
          PopupMenuItem(
            onTap: () {
              CustomAlertDialog.showAlertDialog(
                onTap: () async {
                  Get.back();
                  CustomWidgets.showLoader();

                  await DioClient().patch(
                    "${ApiUrls.rejectEvent}/${model.sId ?? ""}",
                    {},
                  ).then((value) async {
                    CustomWidgets.hideLoader();
                    if (value != null && value.statusCode == 200) {
                      CustomWidgets.successSnackBar(
                        content: value.data['message'] ??
                            "Event cancelled successfully.",
                      );
                      submittedEventsController.newRequestList.removeAt(index);
                    } else {
                      CustomWidgets.errorSnackBar(
                        content:
                            value?.data['message'] ?? "Failed to cancel event.",
                      );
                    }
                  });
                },
                title: "Warning",
                subTitle:
                    "Are you sure, you want to cancel this event request? This action cannot be undone.",
                btnText: "Cancel Event",
              );
            },
            value: 'cancel',
            child: Row(
              children: [
                Icon(
                  size: isTab() ? 30 : 24,
                  Icons.cancel,
                  color: pinkColor,
                ),
                SizedBox(
                  width: 2.w,
                ),
                CustomText(
                  text: "Cancel Event",
                  textSize: isTab() ? 4.sp : 8.sp,
                  textColor: pinkColor,
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _showDialogNewRequest(Events eventModel, int index, dynamic dialog) {
    showDialog(
      context: Get.context!,
      builder: (_) => EventDialogNewRequest(
          eventModel: eventModel, index: index, dialog: dialog),
    );
  }

  void _showDialogActionRequest(
      EventsEstimate eventModel, int index, dynamic dialog) {
    showDialog(
      context: Get.context!,
      builder: (_) => DialogEventActionRequired(
          eventModel: eventModel, index: index, dialog: dialog),
    );
  }

  void _showDialogEvent(EventsEstimate eventModel, int index, dynamic dialog) {
    showDialog(
      context: Get.context!,
      builder: (_) => EventDialogEvent(
          eventModel: eventModel, index: index, dialog: dialog),
    );
  }
}
