import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/controllers/admin_events_controller.dart';
import 'package:showphaze/ui/admin/home/widgets/combined_filter_widget.dart';
import 'package:showphaze/ui/admin/widget/show_three_option_dialog.dart';
import 'package:showphaze/ui/admin/widget/three_dots_button.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:get/get.dart';

class AdminEventSearchScreen extends StatefulWidget {
  const AdminEventSearchScreen({super.key});

  @override
  State<AdminEventSearchScreen> createState() => _AdminEventSearchScreenState();
}

class _AdminEventSearchScreenState extends State<AdminEventSearchScreen> {
  // final adminEventsController = Get.put(SubmittedEventsController());
  final adminEventsController = Get.put(AdminEventsController());

  String? status;
  UserModel? userModel;
  late FilterPage sourceTab;
  Timer? _debounce;

  @override
  void initState() {
    userModel = Get.find<Storage>().restoreUserData();
    adminEventsController.eventSearchController.value.text = "";

    // Get the source tab from arguments and sync filters
    sourceTab = Get.arguments?['sourceTab'] ?? FilterPage.searchEvents;
    _syncFiltersFromSourceTab();

    super.initState();
  }

  void _syncFiltersFromSourceTab() {
    // Copy filters and sort settings from source tab to search tab
    if (sourceTab != FilterPage.searchEvents) {
      // Get filters from source tab
      final sourceFilters = adminEventsController.getSelectedFilters(sourceTab);
      final sourceSortMap = adminEventsController.getFilterSortMap(sourceTab);

      // Copy to search tab filters
      final searchFilters =
          adminEventsController.getSelectedFilters(FilterPage.searchEvents);
      final searchSortMap =
          adminEventsController.getFilterSortMap(FilterPage.searchEvents);

      // Clear existing search filters
      searchFilters.clear();

      // Add all filters from source tab
      searchFilters.addAll(sourceFilters);

      // Copy all sort settings
      sourceSortMap.forEach((key, value) {
        searchSortMap[key] = value;
      });

      // Copy date filters if present
      if (adminEventsController.startDateController.text.isNotEmpty ||
          adminEventsController.endDateController.text.isNotEmpty) {
        // Date filters are already in the controller, we just need to apply them later
      }
    }
  }

  void _applyFiltersAndSearch() {
    if (adminEventsController.eventSearchController.value.text.isNotEmpty) {
      adminEventsController.hitGetAllEventsAdminApi(
        eventName:
            adminEventsController.eventSearchController.value.text.trim(),
        filter: adminEventsController
            .getSelectedFilters(FilterPage.searchEvents)
            .join(','),
        subSort: _buildSubSortString(),
        startDate: adminEventsController.startDateController.text.isEmpty
            ? ""
            : DateFormat('yyyy-MM-dd').format(DateFormat('MM/dd/yyyy')
                .parse(adminEventsController.startDateController.text)),
        endDate: adminEventsController.endDateController.text.isEmpty
            ? ""
            : DateFormat('yyyy-MM-dd').format(DateFormat('MM/dd/yyyy')
                .parse(adminEventsController.endDateController.text)),
      );
    } else {
      adminEventsController.allSearchEventModel.clear();
    }
  }

  String _buildSubSortString() {
    final filters =
        adminEventsController.getSelectedFilters(FilterPage.searchEvents);
    final sortMap =
        adminEventsController.getFilterSortMap(FilterPage.searchEvents);

    // Build the subSort string with only the sort directions (e.g., 'asc,asc')
    final sorts = filters.map((f) => sortMap[f] ?? 'asc').join(',');
    return sorts.isEmpty ? 'asc' : sorts; // Default to 'asc' if no filters
  }

  @override
  void dispose() {
    _debounce?.cancel();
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
              SizedBox(height: 2.h),
              const Center(
                child: CustomText(
                  text: "Search Event",
                  textColor: whiteColor,
                ),
              ),
              SizedBox(height: 1.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller:
                          adminEventsController.eventSearchController.value,
                      onChanged: (value) {
                        if (_debounce?.isActive ?? false) _debounce!.cancel();

                        _debounce =
                            Timer(const Duration(milliseconds: 500), () {
                          if ((value ?? "").isNotEmpty) {
                            _applyFiltersAndSearch();
                          } else {
                            adminEventsController.allSearchEventModel.clear();
                          }
                        });
                        return null;
                      },
                      onSumbit: (value) {
                        _debounce?.cancel();
                        _applyFiltersAndSearch();
                        return null;
                      },
                      maxLines: 1,
                      iscrossbtn: true,
                      hintText: "Search here",
                      prefixIcon: "assets/images/ic_search.png",
                      suffixIcons: CombinedFilterWidget(
                        page: FilterPage.searchEvents,
                        onCalendarFilterApplied: () {
                          _applyFiltersAndSearch();
                        },
                        onCalendarFilterCleared: () {
                          adminEventsController.allSearchEventModel.clear();
                        },
                      ),
                    ),
                  ),
                  SizedBox(width: 2.w),
                  InkWell(
                    onTap: () {
                      Get.toNamed(Routes.adminNewEventScreen);
                    },
                    child: Container(
                      height: 48, // Fixed height in logical pixels
                      width: 48,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF00FF), Color(0xFF8F00FF)],
                          begin: FractionalOffset(0.0, 0.0),
                          end: FractionalOffset(1.0, 0.0),
                          stops: [0.0, 1.0],
                          tileMode: TileMode.clamp,
                        ),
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
                ],
              ),
              // SizedBox(height: 1.h),

              // // Filter status indicators
              // Obx(() {
              //   final filters = adminEventsController
              //       .getSelectedFilters(FilterPage.searchEvents);
              //   final hasDateFilter = adminEventsController
              //           .startDateController.text.isNotEmpty ||
              //       adminEventsController.endDateController.text.isNotEmpty;

              //   return filters.isNotEmpty || hasDateFilter
              //       ? Container(
              //           width: double.infinity,
              //           padding: const EdgeInsets.symmetric(
              //               horizontal: 10, vertical: 5),
              //           decoration: BoxDecoration(
              //             color: whiteColor.withOpacity(0.1),
              //             borderRadius: BorderRadius.circular(5),
              //           ),
              //           child: Wrap(
              //             spacing: 8.0,
              //             runSpacing: 4.0,
              //             children: [
              //               ...filters.map((filter) => Chip(
              //                     label: Text(
              //                       filter.capitalizeFirst ?? filter,
              //                       style: TextStyle(
              //                           color: whiteColor, fontSize: 10.sp),
              //                     ),
              //                     backgroundColor: pinkColor.withOpacity(0.4),
              //                     deleteIconColor: whiteColor,
              //                     onDeleted: () {
              //                       adminEventsController
              //                           .getSelectedFilters(
              //                               FilterPage.searchEvents)
              //                           .remove(filter);
              //                       _applyFiltersAndSearch();
              //                     },
              //                   )),
              //               if (hasDateFilter)
              //                 Chip(
              //                   label: Text(
              //                     'Date Filter',
              //                     style: TextStyle(
              //                         color: whiteColor, fontSize: 10.sp),
              //                   ),
              //                   backgroundColor: pinkColor.withOpacity(0.4),
              //                   deleteIconColor: whiteColor,
              //                   onDeleted: () {
              //                     adminEventsController.startDateController
              //                         .clear();
              //                     adminEventsController.endDateController
              //                         .clear();
              //                     _applyFiltersAndSearch();
              //                   },
              //                 ),
              //             ],
              //           ),
              //         )
              //       : SizedBox.shrink();
              // }),

              SizedBox(height: 1.h),
              Expanded(
                child: Obx(() {
                  return ListView.builder(
                    controller: adminEventsController.eventSearchScroll,
                    shrinkWrap: true,
                    itemCount:
                        adminEventsController.allSearchEventModel.length + 1,
                    physics: const ScrollPhysics(),
                    itemBuilder: (context, index) {
                      if (index ==
                          adminEventsController.allSearchEventModel.length) {
                        return adminEventsController.isLoadingMore.value
                            ? const Center(child: CircularProgressIndicator())
                            : const SizedBox.shrink();
                      }

                      dynamic event =
                          adminEventsController.allSearchEventModel[index];
                      bool showInNewRequest = false;
                      bool showInEstimate = false;
                      bool showInEvents = false;

                      // Determine the status and visibility
                      if (event.submitted && !event.isDeleted) {
                        if (!event.approved && !event.isEstimateGenerated) {
                          // New Request: Submitted, not deleted, not approved, no estimate
                          showInNewRequest = true;
                          status = "New Request";
                        }
                        if (!event.isRejected &&
                            event.isEstimateGenerated &&
                            !event.approved) {
                          // Estimate: Submitted, not deleted, not rejected, estimate generated, not approved
                          showInEstimate = true;
                          status = "Estimate";
                        }
                        if (!event.isRejected &&
                            event.isEstimateGenerated &&
                            event.approved) {
                          // Events: Submitted, not deleted, not rejected, estimate generated, approved
                          showInEvents = true;
                          status = "Events";
                          // Also show in Estimate tab if client has not approved (indicating additional estimates)
                          if (!event.clientApproved) {
                            showInEstimate = true;
                          }
                        }
                      }

                      // Render the appropriate tile based on user role and conditions
                      if (userModel!.userRole == "coordinator") {
                        if (showInNewRequest) {
                          return newRequestTile(event, index);
                        } else if (showInEvents) {
                          return approvedTile(event, index);
                        } else {
                          return const SizedBox.shrink();
                        }
                      } else {
                        // For non-coordinator (e.g., admin)
                        if (showInNewRequest &&
                            !showInEstimate &&
                            !showInEvents) {
                          return newRequestTile(event, index);
                        } else if (showInEstimate && !showInEvents) {
                          return estimateTile(event, index);
                        } else if (showInEvents) {
                          // Show approved tile and potentially estimate tile if client hasn't approved
                          return approvedTile(event, index);
                        } else {
                          return const SizedBox.shrink();
                        }
                      }
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget newRequestTile(dynamic event, int index) {
    return InkWell(
      onTap: () {
        Get.toNamed(Routes.eventDetailScreen, arguments: event);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: event.isRejected!
              ? redColor.withAlpha(60)
              : index.isEven
                  ? whiteColor.withAlpha(30)
                  : Colors.transparent,
          border: Border.all(color: whiteColor.withAlpha(30), width: 1.5),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (adminEventsController
                .eventSearchController.value.text.isNotEmpty)
              CustomText(
                text: "Status: $status",
                textColor: pinkColor,
                textSize: 9,
              ),
            Row(
              children: [
                Expanded(
                  flex: 24,
                  child: CustomText(
                    text:
                        "${CustomWidgets.formattedStringDates(event.eventStart ?? '')}\n${CustomWidgets.formattedStringDates(event.eventEnd ?? '')}",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 9,
                    maxlines: 2,
                  ),
                ),
                Expanded(
                  flex: 38,
                  child: CustomText(
                    text: event.eventName ?? "N/A",
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 9,
                  ),
                ),
                Expanded(
                  flex: 38,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      InkWell(
                        onTapDown: (TapDownDetails details) {
                          final RenderBox overlay = Overlay.of(context)
                              .context
                              .findRenderObject() as RenderBox;
                          String? companyName;

                          companyName = event.clientDetail.companyName;

                          showMenu(
                              color: blackColor,
                              position: RelativeRect.fromRect(
                                details.globalPosition &
                                    const Size(40, 40), // position of the tap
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
                                              "${event.clientDetail?.firstName ?? ""} ${event.clientDetail?.lastName ?? ""}",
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
                                        CustomText(
                                          text:
                                              "${event.clientDetail?.email ?? ""}",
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
                                          text: "Mobile: ",
                                          textColor: pinkColor,
                                          textSize: 10,
                                        ),
                                        CustomText(
                                          text:
                                              CustomWidgets.formatMobileNumber(
                                                  event.clientDetail?.mobile),
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 10,
                                        )
                                      ],
                                    )),
                                if (companyName != null &&
                                    companyName.toString().trim().isNotEmpty)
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
                                            text:
                                                "${event.clientDetail?.companyName ?? event.clientDetail['companyName']}",
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 10,
                                          )
                                        ],
                                      )),
                              ]);
                        },
                        child: CustomText(
                          text: event.clientDetail?.companyName != null &&
                                  event.clientDetail.companyName
                                      .toString()
                                      .trim()
                                      .isNotEmpty
                              ? "Client: ${event.clientDetail.companyName}"
                              : "Client: ${event.clientDetail?.firstName ?? ""} ${event.clientDetail?.lastName ?? ""}",
                          textAlign: TextAlign.end,
                          maxlines: 1,
                          textColor: whiteColor,
                          underline: true,
                          fontWeight: FontWeight.w300,
                          textSize: 9,
                        ),
                      ),
                      CustomText(
                        text: CustomWidgets.formatEventAddress(
                          venue: event.venue ?? "",
                          venueAddressLine1: event.venueAddressLine1 ?? "",
                          venueAddressLine2: event.venueAddressLine2 ?? "",
                          venueCity: event.venueCity ?? "",
                          venueState: event.venueState ?? "",
                          venueZipCode: event.venueZipCode ?? "",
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
                SizedBox(width: 2.w),
                ThreeDotsButton(onTapDown: (tapDownDetails) {
                  showThreeOptionsDialog(
                      tapDownDetails.globalPosition, event, index, true, false);
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget estimateTile(dynamic estimate, int index) {
    return InkWell(
      onTap: () {
        Get.toNamed(Routes.estimateDetailScreen,
            arguments: {"isFromGenEvent": false, "data": estimate});
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: index.isEven ? whiteColor.withAlpha(30) : Colors.transparent,
          border: Border.all(color: whiteColor.withAlpha(30), width: 1.5),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (adminEventsController
                .eventSearchController.value.text.isNotEmpty)
              CustomText(
                text: "Status: $status",
                textColor: pinkColor,
                textSize: 9,
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  flex: 24,
                  child: CustomText(
                    text:
                        "${CustomWidgets.formattedStringDates(estimate.eventStart ?? '')}\n${CustomWidgets.formattedStringDates(estimate.eventEnd ?? '')}",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 9,
                    maxlines: 2,
                  ),
                ),
                Expanded(
                  flex: 38,
                  child: CustomText(
                    text: estimate.eventName ?? "N/A",
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 9,
                  ),
                ),
                Expanded(
                  flex: 38,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      InkWell(
                        onTapDown: (TapDownDetails details) {
                          final RenderBox overlay = Overlay.of(context)
                              .context
                              .findRenderObject() as RenderBox;
                          String? companyName;

                          companyName = estimate.clientDetail.companyName;

                          showMenu(
                              color: blackColor,
                              position: RelativeRect.fromRect(
                                details.globalPosition &
                                    const Size(40, 40), // position of the tap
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
                                              "${estimate.clientDetail?.firstName ?? ""} ${estimate.clientDetail?.lastName ?? ""}",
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
                                        CustomText(
                                          text:
                                              "${estimate.clientDetail?.email ?? ""}",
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
                                          text: "Mobile: ",
                                          textColor: pinkColor,
                                          textSize: 10,
                                        ),
                                        CustomText(
                                          text:
                                              CustomWidgets.formatMobileNumber(
                                                  estimate
                                                      .clientDetail?.mobile),
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 10,
                                        )
                                      ],
                                    )),
                                if (companyName != null &&
                                    companyName.toString().trim().isNotEmpty)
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
                                            text:
                                                "${estimate.clientDetail?.companyName ?? estimate.clientDetail['companyName']}",
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 10,
                                          )
                                        ],
                                      )),
                              ]);
                        },
                        child: CustomText(
                          text: estimate.clientDetail?.companyName != null &&
                                  estimate.clientDetail.companyName
                                      .toString()
                                      .trim()
                                      .isNotEmpty
                              ? "Client: ${estimate.clientDetail.companyName}"
                              : "Client: ${estimate.clientDetail?.firstName ?? ""} ${estimate.clientDetail?.lastName ?? ""}",
                          textAlign: TextAlign.end,
                          maxlines: 1,
                          textColor: whiteColor,
                          underline: true,
                          fontWeight: FontWeight.w300,
                          textSize: 9,
                        ),
                      ),
                      CustomText(
                        text:
                            "Estimate: ${estimate.grandTotalEstimate?.toStringAsFixed(2) ?? ""}",
                        textAlign: TextAlign.end,
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 9,
                        maxlines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      CustomText(
                        text:
                            "Profit: ${estimate.estimatedProfit?.toStringAsFixed(2) ?? ""}",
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
                SizedBox(width: 2.w),
                ThreeDotsButton(onTapDown: (tapDownDetails) {
                  showThreeOptionsDialog(tapDownDetails.globalPosition,
                      estimate, index, false, false);
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget approvedTile(dynamic event, int index) {
    return InkWell(
      onTap: () {
        Get.toNamed(Routes.approvedEventDetailScreen,
            arguments: {'event': event.sId, 'data': event});
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: index.isEven ? whiteColor.withAlpha(30) : Colors.transparent,
          border: Border.all(color: whiteColor.withAlpha(30), width: 1.5),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (adminEventsController
                .eventSearchController.value.text.isNotEmpty)
              CustomText(
                text: "Status: $status",
                textColor: pinkColor,
                textSize: 9,
              ),
            Row(
              children: [
                Expanded(
                  flex: 24,
                  child: CustomText(
                    text:
                        "${CustomWidgets.formattedStringDates(event.eventStart ?? '')}\n${CustomWidgets.formattedStringDates(event.eventEnd ?? '')}",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 9,
                    maxlines: 2,
                  ),
                ),
                Expanded(
                  flex: 38,
                  child: CustomText(
                    text: event.eventName ?? "N/A",
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 9,
                  ),
                ),
                Expanded(
                  flex: 38,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      InkWell(
                        onTapDown: (TapDownDetails details) {
                          final RenderBox overlay = Overlay.of(context)
                              .context
                              .findRenderObject() as RenderBox;
                          String? companyName;

                          companyName = event.clientDetail.companyName;

                          showMenu(
                              color: blackColor,
                              position: RelativeRect.fromRect(
                                details.globalPosition &
                                    const Size(40, 40), // position of the tap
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
                                              "${event.clientDetail?.firstName ?? ""} ${event.clientDetail?.lastName ?? ""}",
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
                                        CustomText(
                                          text:
                                              "${event.clientDetail?.email ?? ""}",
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
                                          text: "Mobile: ",
                                          textColor: pinkColor,
                                          textSize: 10,
                                        ),
                                        CustomText(
                                          text:
                                              CustomWidgets.formatMobileNumber(
                                                  event.clientDetail?.mobile),
                                          textColor: whiteColor,
                                          fontWeight: FontWeight.w300,
                                          textSize: 10,
                                        )
                                      ],
                                    )),
                                if (companyName != null &&
                                    companyName.toString().trim().isNotEmpty)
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
                                            text:
                                                "${event.clientDetail?.companyName ?? event.clientDetail['companyName']}",
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 10,
                                          )
                                        ],
                                      )),
                              ]);
                        },
                        child: CustomText(
                          text: event.clientDetail?.companyName != null &&
                                  event.clientDetail.companyName
                                      .toString()
                                      .trim()
                                      .isNotEmpty
                              ? "Client: ${event.clientDetail.companyName}"
                              : "Client: ${event.clientDetail?.firstName ?? ""} ${event.clientDetail?.lastName ?? ""}",
                          textAlign: TextAlign.end,
                          maxlines: 1,
                          textColor: whiteColor,
                          underline: true,
                          fontWeight: FontWeight.w300,
                          textSize: 9,
                        ),
                      ),
                      // CustomText(
                      //   text:
                      //       "Client: ${event.clientDetail?.firstName} ${event.clientDetail?.lastName}",
                      //   textAlign: TextAlign.end,
                      //   maxlines: 1,
                      //   textColor: whiteColor,
                      //   fontWeight: FontWeight.w300,
                      //   textSize: 9,
                      // ),
                      CustomText(
                        text: CustomWidgets.formatEventAddress(
                          venue: event.venue ?? "",
                          venueCity: event.venueCity ?? "",
                          venueState: event.venueState ?? "",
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
                SizedBox(width: 2.w),
                ThreeDotsButton(onTapDown: (tapDownDetails) {
                  showThreeOptionsDialog(
                      tapDownDetails.globalPosition, event, index, false, true);
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
