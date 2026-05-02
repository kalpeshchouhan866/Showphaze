import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/storage/get_storage.dart';
// import 'package:showphaze/ui/freelance_ec/home/controller/freelance_events_controller.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';
import '../controller/freelance_events_controller.dart';

class FreelanceHomeScreen extends StatefulWidget {
  int? tabIndex;
  FreelanceHomeScreen({super.key, this.tabIndex});

  @override
  State<FreelanceHomeScreen> createState() => _FreelanceHomeScreenState();
}

class _FreelanceHomeScreenState extends State<FreelanceHomeScreen>
    with TickerProviderStateMixin {
  late TabController tabController;
  final freelanceEventsController = Get.put(FreelanceEventsController());

  UserModel? userModel;

  @override
  void initState() {
    super.initState();
    userModel = Get.find<Storage>().restoreUserData();

    // Initialize TabController with 1 tab (Approved Events)
    tabController = TabController(length: 1, vsync: this);
    tabController.addListener(() {
      setState(() {});
    });

    log('tabIndex: ${widget.tabIndex}');

    // Load data based on tab index
    if (widget.tabIndex != null) {
      tabController.index = widget.tabIndex ?? 0;
      if (widget.tabIndex == 0) {
        freelanceEventsController.hitGetApprovedEventsApi();
      }
    }
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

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
                  // Tab Bar
                  Container(
                    height: 5.5.h,
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor, width: 2),
                        borderRadius: BorderRadius.circular(5)),
                    child: TabBar(
                      onTap: (index) {
                        if (index == 0) {
                          freelanceEventsController.page.value = 1;
                          freelanceEventsController.hitGetApprovedEventsApi();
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
                            text: 'Approved Events',
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 1.h),

                  // Tab Content
                  Expanded(
                    child: TabBarView(
                      physics: const NeverScrollableScrollPhysics(),
                      controller: tabController,
                      children: [
                        _buildApprovedEventsTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Approved Events Tab Content
  Widget _buildApprovedEventsTab() {
    return RefreshIndicator(
      backgroundColor: pinkColor,
      color: whiteColor,
      onRefresh: () async {
        await freelanceEventsController.refreshData();
      },
      child: Column(
        children: [
          // Search Field
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CustomTextField(
                  controller: freelanceEventsController.searchController.value,
                  textInputAction: TextInputAction.search,
                  maxLines: 1,
                  hintText: "Type here to search an event...",
                  prefixIcon: "assets/images/ic_search.png",
                  onChanged: (value) {
                    // Debounce search
                    Future.delayed(const Duration(milliseconds: 500), () {
                      if (freelanceEventsController
                              .searchController.value.text ==
                          value) {
                        freelanceEventsController.searchEvents(value!);
                      }
                    });
                  },
                  onSumbit: (value) {
                    freelanceEventsController.searchEvents(value!);
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),

          // Events List
          Expanded(
            child: Obx(() {
              if (freelanceEventsController.isLoading.value &&
                  freelanceEventsController.approvedEventsList.isEmpty) {
                return const Center(
                  child: CupertinoActivityIndicator(
                    color: whiteColor,
                    radius: 15,
                  ),
                );
              }

              if (freelanceEventsController.approvedEventsList.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CustomText(
                        text: "No approved events found",
                        textColor: whiteColor,
                        textSize: 14,
                      ),
                      SizedBox(height: 2.h),
                      TextButton(
                        onPressed: () {
                          freelanceEventsController.refreshData();
                        },
                        child: const CustomText(
                          text: "Refresh",
                          textColor: pinkColor,
                          textSize: 14,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                controller: freelanceEventsController.approvedEventsScroll,
                physics: const AlwaysScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: freelanceEventsController.approvedEventsList.length +
                    (freelanceEventsController.isLoadingMore.value ? 1 : 0),
                itemBuilder: (context, index) {
                  // Loading indicator at the bottom
                  if (index ==
                      freelanceEventsController.approvedEventsList.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CupertinoActivityIndicator(
                          color: whiteColor,
                          radius: 15,
                        ),
                      ),
                    );
                  }

                  var model =
                      freelanceEventsController.approvedEventsList[index];

                  return InkWell(
                    onTap: () {
//  Get.toNamed(Routes.approvedEventDetailScreen,
//                           arguments: {'event': model.sId, 'data': model});

                      Get.toNamed(
                        Routes.freelanceEventDetailScreen,
                        arguments: {
                          "eventId": model.sId,
                          "eventData": model, // Pass the full event model
                          "index": 0,
                        },
                      );
                      log("Event tapped: ${model.eventName}");
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: index.isOdd
                            ? whiteColor.withAlpha(30)
                            : Colors.transparent,
                        border: Border.all(
                            color: whiteColor.withAlpha(30), width: 1.5),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        children: [
                          // Date Range
                          Expanded(
                            flex: 40,
                            child: CustomText(
                              text:
                                  "${CustomWidgets.formattedStringDates(model.eventStart ?? '')}\n${CustomWidgets.formattedStringDates(model.eventEnd ?? '')}",
                              textColor: whiteColor,
                              fontWeight: FontWeight.w400,
                              textSize: 9,
                              maxlines: 2,
                            ),
                          ),

                          // Event Name
                          Expanded(
                            flex: 38,
                            child: CustomText(
                              text: model.eventName ?? "N/A",
                              textAlign: TextAlign.center,
                              textColor: whiteColor,
                              fontWeight: FontWeight.w400,
                              textSize: 9,
                            ),
                          ),

                          // Location/Venue
                          Expanded(
                            flex: 38,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                CustomText(
                                  text: CustomWidgets.formatEventAddress(
                                    venue: model.venue ?? "",
                                    venueAddressLine1:
                                        model.venueAddressLine1 ?? "",
                                    venueAddressLine2:
                                        model.venueAddressLine2 ?? "",
                                    venueCity: model.venueCity ?? "",
                                    venueState: model.venueState ?? "",
                                    venueZipCode: model.venueZipCode ?? "",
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
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          SizedBox(height: 1.h),
        ],
      ),
    );
  }
}
