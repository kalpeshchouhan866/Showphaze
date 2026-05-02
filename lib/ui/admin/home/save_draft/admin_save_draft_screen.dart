import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_saved_draft_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/admin/home/save_draft/controller/admin_save_draft_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/three_dots_button.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_calendar.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:get/get.dart';

class AdminSaveDraftScreen extends StatefulWidget {
  const AdminSaveDraftScreen({super.key});

  @override
  State<AdminSaveDraftScreen> createState() => _AdminSaveDraftScreenState();
}

class _AdminSaveDraftScreenState extends State<AdminSaveDraftScreen> {
  final savedDraftController = Get.put(AdminSaveDraftController());
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      savedDraftController.hitAdminSavedDraftApi();
    });
  }

  @override
  void dispose() {
    savedDraftController.isFromClient.value = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomWidgets.noAppBar(),
        backgroundColor: Colors.transparent,
        body: CustomBackgroundContainer(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Column(
              children: [
                CommonToolBar(),
                SizedBox(
                  height: 2.h,
                ),
                const CustomText(
                  text: "Saved Drafts",
                  textColor: whiteColor,
                ),
                SizedBox(
                  height: 1.h,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: TextEditingController(),
                        onSumbit: (value) {
                          if ((value ?? "").isNotEmpty) {
                            savedDraftController.savedDraftSearchEnable.value =
                                true;

                            savedDraftController.page.value = 1;
                            savedDraftController.hitAdminSavedDraftApi(
                              eventName: value ?? "",
                            );
                          } else {
                            savedDraftController.savedDraftSearchEnable.value =
                                false;
                          }
                          return null;
                        },
                        onChanged: (value) {
                          if ((value ?? "").isNotEmpty) {
                          } else {
                            savedDraftController.savedDraftSearchEnable.value =
                                false;
                          }
                          return null;
                        },
                        maxLines: 1,
                        hintText: "Search here",
                        prefixIcon: "assets/images/ic_search.png",
                      ),
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    InkWell(
                      onTap: () {
                        // setState(() {
                        //   isCreateEvent = true;
                        // });
                        if (savedDraftController.isFromClient.value == true) {
                          Get.toNamed(Routes.buildYourEventScreen,
                              arguments: {'isCreatingEvent': true});
                        } else {
                          Get.toNamed(Routes.adminNewEventScreen);
                        }
                      },
                      child: Container(
                        height: 48, // Fixed height in logical pixels
                        width: 48,
                        // margin: const EdgeInsets.only(bottom: 5),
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
                    ),
                    SizedBox(
                      width: 1.5.w,
                    ),
                    InkWell(
                      onTapDown: (tapDownDetails) {
                        _showSessionCalenderFilterOption(
                          tapDownDetails.globalPosition,
                          () {
                            savedDraftController.hitAdminSavedDraftApi(
                              startDate: savedDraftController
                                      .startDateController.text.isEmpty
                                  ? ""
                                  : DateFormat('yyyy-MM-dd').format(
                                      DateFormat('E MM/dd/yyyy').parse(
                                          savedDraftController
                                              .startDateController.text)),
                              endDate: savedDraftController
                                      .endDateController.text.isEmpty
                                  ? ""
                                  : DateFormat('yyyy-MM-dd').format(
                                      DateFormat('E MM/dd/yyyy').parse(
                                          savedDraftController
                                              .endDateController.text)),
                            );
                          },
                          () {
                            savedDraftController.hitAdminSavedDraftApi();
                          },
                        );
                      },
                      child: Container(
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
                      ),
                    )
                  ],
                ),
                SizedBox(
                  height: 2.h,
                ),
                Expanded(
                  child: Obx(() {
                    List<SavedDraftModel> list = [];
                    list = savedDraftController.savedDraftSearchEnable.value
                        ? savedDraftController.savedDraftSearchList
                        : savedDraftController.savedDraftList;
                    return RefreshIndicator(
                      backgroundColor: pinkColor,
                      color: whiteColor,
                      onRefresh: () async {
                        savedDraftController.page.value = 1;
                        await savedDraftController.hitAdminSavedDraftApi();
                      },
                      child: ListView.builder(
                          controller: savedDraftController.saveDraftScroll,
                          itemCount: list.length + 1,
                          shrinkWrap: true,
                          itemBuilder: (BuildContext context, int index) {
                            if (index == list.length) {
                              return savedDraftController.isLoadingMore.value
                                  ? const Center(
                                      child: CircularProgressIndicator())
                                  : const SizedBox.shrink();
                            }
                            SavedDraftModel event = list[index];

                            return InkWell(
                              onTap: () {
                                if (savedDraftController.isFromClient.value) {
                                  Get.toNamed(Routes.buildYourEventScreen,
                                      arguments: {
                                        'isCreatingEvent': true,
                                        "contactInfo":
                                            event.contactInformationId,
                                        "eventInfo": event,
                                        "isFromSavedDraft": true,
                                        "eventId": event.id
                                      });
                                } else {
                                  Get.toNamed(Routes.adminNewEventScreen,
                                      arguments: {
                                        "contactInfo":
                                            event.contactInformationId,
                                        "eventInfo": event,
                                        "isFromSavedDraft": true,
                                        "eventId": event.id
                                        // "sessionInfo":event.
                                      });
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                    color: Colors.transparent,
                                    border: Border.all(
                                        color: whiteColor.withAlpha(30),
                                        width: 1.5),
                                    borderRadius: BorderRadius.circular(5)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                            flex: 40,
                                            child: CustomText(
                                              // start date - end date
                                              text:
                                                  "${CustomWidgets.formattedStringDates(event.eventStart ?? '')}\n${CustomWidgets.formattedStringDates(event.eventEnd ?? '')}",
                                              textColor: whiteColor,
                                              fontWeight: FontWeight.w300,
                                              textSize: 9,
                                              maxlines: 2,
                                            )),
                                        Expanded(
                                            flex: 38,
                                            child: CustomText(
                                              text: event.eventName ?? "",
                                              // text: event.eventName ?? "N/A",
                                              textAlign: TextAlign.center,
                                              textColor: whiteColor,
                                              fontWeight: FontWeight.w300,
                                              textSize: 9,
                                            )),
                                        Expanded(
                                          flex: 38,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              InkWell(
                                                onTapDown:
                                                    (TapDownDetails details) {
                                                  final RenderBox overlay =
                                                      Overlay.of(context)
                                                              .context
                                                              .findRenderObject()
                                                          as RenderBox;

                                                  // Get company name properly
                                                  String? companyName =
                                                      event.userId?.companyName;

                                                  showMenu(
                                                      color: blackColor,
                                                      position:
                                                          RelativeRect.fromRect(
                                                        details.globalPosition &
                                                            const Size(40,
                                                                40), // position of the tap
                                                        Offset.zero &
                                                            overlay
                                                                .size, // area of the screen
                                                      ),
                                                      context: context,
                                                      items: [
                                                        PopupMenuItem(
                                                            height: 0,
                                                            child: Row(
                                                              children: [
                                                                const CustomText(
                                                                  text:
                                                                      "Name: ",
                                                                  textColor:
                                                                      pinkColor,
                                                                  textSize: 10,
                                                                ),
                                                                CustomText(
                                                                  text:
                                                                      "${event.userId?.firstName ?? ""} ${event.userId?.lastName ?? "N/A"}",
                                                                  textColor:
                                                                      whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w300,
                                                                  textSize: 10,
                                                                )
                                                              ],
                                                            )),
                                                        PopupMenuItem(
                                                            height: 0,
                                                            child: Row(
                                                              children: [
                                                                const CustomText(
                                                                  text:
                                                                      "Email: ",
                                                                  textColor:
                                                                      pinkColor,
                                                                  textSize: 10,
                                                                ),
                                                                CustomText(
                                                                  text: event
                                                                          .userId
                                                                          ?.email ??
                                                                      "",
                                                                  textColor:
                                                                      whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w300,
                                                                  textSize: 10,
                                                                )
                                                              ],
                                                            )),
                                                        PopupMenuItem(
                                                            height: 0,
                                                            child: Row(
                                                              children: [
                                                                const CustomText(
                                                                  text:
                                                                      "Mobile: ",
                                                                  textColor:
                                                                      pinkColor,
                                                                  textSize: 10,
                                                                ),
                                                                CustomText(
                                                                  text: CustomWidgets
                                                                      .formatMobileNumber(
                                                                          event.userId?.mobile ??
                                                                              ""),
                                                                  textColor:
                                                                      whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w300,
                                                                  textSize: 10,
                                                                )
                                                              ],
                                                            )),
                                                        if (companyName !=
                                                                null &&
                                                            companyName
                                                                .toString()
                                                                .trim()
                                                                .isNotEmpty)
                                                          PopupMenuItem(
                                                              height: 0,
                                                              child: Row(
                                                                children: [
                                                                  const CustomText(
                                                                    text:
                                                                        "Company: ",
                                                                    textColor:
                                                                        pinkColor,
                                                                    textSize:
                                                                        10,
                                                                  ),
                                                                  CustomText(
                                                                    text:
                                                                        companyName,
                                                                    textColor:
                                                                        whiteColor,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w300,
                                                                    textSize:
                                                                        10,
                                                                  )
                                                                ],
                                                              )),
                                                      ]);
                                                },
                                                child: CustomText(
                                                  text:
                                                      "Client: ${event.userId?.companyName?.isNotEmpty == true ? event.userId?.companyName : "${event.userId?.firstName ?? ""} ${event.userId?.lastName ?? "N/A"}"}",
                                                  textAlign: TextAlign.end,
                                                  underline: true,
                                                  maxlines: 1,
                                                  textColor: whiteColor,
                                                  fontWeight: FontWeight.w300,
                                                  textSize: 9,
                                                ),
                                              ),
                                              CustomText(
                                                text: CustomWidgets
                                                    .formatEventAddress(
                                                  venue: event.venue ?? "",
                                                  venueAddressLine1:
                                                      event.venueAddressLine1 ??
                                                          "",
                                                  venueAddressLine2:
                                                      event.venueAddressLine2 ??
                                                          "",
                                                  venueCity:
                                                      event.venueCity ?? "",
                                                  venueState:
                                                      event.venueState ?? "",
                                                  venueZipCode:
                                                      event.venueZipCode ?? "",
                                                ),
                                                textAlign: TextAlign.end,
                                                textColor: whiteColor,
                                                fontWeight: FontWeight.w300,
                                                textSize: 9,
                                                maxlines: 3,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          width: 2.w,
                                        ),
                                        ThreeDotsButton(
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
                                                    if (savedDraftController
                                                        .isFromClient.value) {
                                                      Get.toNamed(
                                                          Routes
                                                              .buildYourEventScreen,
                                                          arguments: {
                                                            'isCreatingEvent':
                                                                true,
                                                            "contactInfo": event
                                                                .contactInformationId,
                                                            "eventInfo": event,
                                                            "isFromSavedDraft":
                                                                true,
                                                            "eventId": event.id
                                                          });
                                                    } else {
                                                      Get.toNamed(
                                                          Routes
                                                              .adminNewEventScreen,
                                                          arguments: {
                                                            "contactInfo": event
                                                                .contactInformationId,
                                                            "eventInfo": event,
                                                            "isFromSavedDraft":
                                                                true,
                                                            "eventId": event.id
                                                            // "sessionInfo":event.
                                                          });
                                                    }
                                                    // Edit
                                                    // Get.back();
                                                  },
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
                                                        textSize: isTab()
                                                            ? 4.sp
                                                            : 8.sp,
                                                        textColor: pinkColor,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                PopupMenuItem(
                                                  onTap: () async {
                                                    CustomAlertDialog
                                                        .showAlertDialog(
                                                            onTap: () async {
                                                              CustomWidgets
                                                                  .showLoader();
                                                              await DioClient()
                                                                  .patch(
                                                                "${ApiUrls.deletePartialEvent}?eventId=${event.id}",
                                                                {},
                                                              ).then((value) {
                                                                Get.back();
                                                                Get.back();
                                                                if (value !=
                                                                    null) {
                                                                  if (value.data[
                                                                          "success"] ??
                                                                      false) {
                                                                    WidgetsBinding
                                                                        .instance
                                                                        .addPostFrameCallback(
                                                                            (timeStamp) {
                                                                      savedDraftController
                                                                          .hitAdminSavedDraftApi();

                                                                      // submittedUserAdminController.hitGetAllClientApi();
                                                                      Get.back();
                                                                      CustomWidgets.successSnackBar(
                                                                          content:
                                                                              value.data["message"]);
                                                                    });
                                                                  } else {
                                                                    CustomWidgets.errorSnackBar(
                                                                        content:
                                                                            value.data["message"]);
                                                                  }
                                                                } else {
                                                                  CustomWidgets
                                                                      .errorSnackBar(
                                                                          content:
                                                                              value!.statusMessage!);
                                                                }
                                                              });
                                                            },
                                                            title:
                                                                "Delete draft",
                                                            subTitle:
                                                                "Are you sure you want to delete this draft?");
                                                  },
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        size: isTab() ? 30 : 24,
                                                        Icons.delete,
                                                        color: pinkColor,
                                                      ),
                                                      SizedBox(
                                                        width: 2.w,
                                                      ),
                                                      CustomText(
                                                        text: "Delete",
                                                        textSize: isTab()
                                                            ? 4.sp
                                                            : 8.sp,
                                                        textColor: pinkColor,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ]);
                                        }),
                                        SizedBox(
                                          width: 1.w,
                                        ),
                                      ],
                                    ),
                                    CustomText(
                                      text:
                                          "Generated by: ${event.eventCreatedBy?.fullName ?? "Guest user"}${event.eventCreatedBy?.companyName != null && event.eventCreatedBy!.companyName!.isNotEmpty ? " (${event.eventCreatedBy!.companyName})" : ""} ",
                                      textAlign: TextAlign.center,
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w300,
                                      textSize: 10,
                                    )
                                  ],
                                ),
                              ),
                            );
                          }),
                    );
                  }),
                )
              ],
            ),
          ),
        ));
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
                  controller.text = DateFormat('E MM/dd/yyyy').format(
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
                        savedDraftController.startDateController,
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
                      controller: savedDraftController.startDateController,
                      hintText: "MM/DD/YYYY",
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
                        savedDraftController.endDateController,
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
                      controller: savedDraftController.endDateController,
                      hintText: "MM/DD/YYYY",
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
                        if (savedDraftController
                                .startDateController.text.isNotEmpty ||
                            savedDraftController
                                .endDateController.text.isNotEmpty) {
                          onClear();
                        }

                        savedDraftController.startDateController.clear();

                        savedDraftController.endDateController.clear();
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
  //                         savedDraftController.startDateController,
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
  //                       controller: savedDraftController.startDateController,
  //                       hintText: "MM/DD/YYYY",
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
  //                         savedDraftController.endDateController,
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
  //                       controller: savedDraftController.endDateController,
  //                       hintText: "MM/DD/YYYY",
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
}
