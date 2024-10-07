import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/ui/create_event/build_your_event_screen.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:sizer/sizer.dart';

import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/common_heading.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

import '../../../widgets/colors.dart';
import '../../../widgets/custom_text.dart';
import '../../client_side/edit_event/edit_event.dart';

class SuperAdminHomeScreen extends StatefulWidget {
  const SuperAdminHomeScreen({super.key});

  @override
  State<SuperAdminHomeScreen> createState() => _SuperAdminHomeScreenState();
}

class _SuperAdminHomeScreenState extends State<SuperAdminHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  final submittedEventsController = Get.put(SubmittedEventsController());
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      tabController.addListener(() {
        setState(() {});
      });
      submittedEventsController.hitNewRequestsSuperAdminApi().then((value) {
        setState(() {});
      });
    });
    super.initState();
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
                  Container(
                    height: 5.5.h,
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor, width: 2),
                        borderRadius: BorderRadius.circular(5)),
                    child: TabBar(
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelStyle: TextStyle(
                            fontSize: isTab() ? 8.sp : 10.sp,
                            fontWeight: FontWeight.w500,
                            fontFamily: "Kanit"),
                        dividerColor: pinkColor,
                        indicator: const BoxDecoration(
                          color: pinkColor,
                        ),
                        labelColor: whiteColor,
                        unselectedLabelColor: whiteColor,
                        controller: tabController,
                        tabs: const [
                          Tab(
                            text: 'New Requests',
                          ),
                          Tab(
                            text: 'Estimate ',
                          ),
                          Tab(
                            text: 'Events',
                          ),
                        ]),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Expanded(
                      child: TabBarView(
                          physics: const NeverScrollableScrollPhysics(),
                          controller: tabController,
                          children: [
                        Column(
                          children: [
                            CustomText(
                              text: "New Requests",
                              textColor: whiteColor,
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    controller: searchController,
                                    hintText: "Search here",
                                    prefixIcon: "assets/images/ic_search.png",
                                    onChanged: (value) {
                                      setState(() {});
                                      return null;
                                    },
                                    onSumbit: (value) {
                                      submittedEventsController
                                          .hitNewRequestsSuperAdminApi(
                                              eventName:
                                                  searchController.text.trim())
                                          .then((value) {
                                        setState(() {});
                                      });
                                      return null;
                                    },
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                InkWell(
                                  onTap: (){
                                    Get.toNamed(Routes.adminNewEventScreen);
                                    // Navigator.push(context, MaterialPageRoute(builder: (context) => const BuildYourEventScreen()));
                                  },
                                  child: Container(
                                    height: 5.5.h,
                                    width: 5.5.h,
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
                                )
                              ],
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Expanded(child: commonList(tabController.index)),
                          ],
                        ),
                        Column(
                          children: [
                            CustomText(
                              text: "Estimate",
                              textColor: whiteColor,
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    controller: TextEditingController(),
                                    hintText: "Search here",
                                    prefixIcon: "assets/images/ic_search.png",
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                Container(
                                  height: 5.5.h,
                                  width: 5.5.h,
                                  margin: const EdgeInsets.only(bottom: 5),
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
                                )
                              ],
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Expanded(child: commonList(tabController.index))
                          ],
                        ),


                        Column(
                          children: [
                            CustomText(
                              text: "Events",
                              textColor: whiteColor,
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    controller: TextEditingController(),
                                    hintText: "Search here",
                                    prefixIcon: "assets/images/ic_search.png",
                                  ),
                                ),
                                SizedBox(
                                  width: 2.w,
                                ),
                                Container(
                                  height: 5.5.h,
                                  width: 5.5.h,
                                  margin: const EdgeInsets.only(bottom: 5),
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
                                )
                              ],
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Expanded(child: commonList(0)),
                            commonList(tabController.index),
                          ],
                        ),
                      ]))
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget commonList(int tabIndex) {
    List<Events> list = [];
    if (tabIndex == 0) {
      list = searchController.text.isEmpty
          ? submittedEventsController.newRequestList
          : submittedEventsController.newRequestSearchList;
    } else if (tabIndex == 1) {}else if (tabIndex == 2) {}

    return ListView.builder(
        shrinkWrap: true,
        itemCount: list.length,
        itemBuilder: (context, index) {
          Events event = list[index];
          return InkWell(
            onTap: () {
              if (tabIndex == 0) {
                Get.toNamed(Routes.eventDetailScreen, arguments: event);
              } else if (tabIndex == 1) {
                Get.toNamed(Routes.estimateDetailScreen);
              }
            },
            onLongPress: () {
              submittedEventsController.eventId
                  .value = event.sId ?? "";
              _showDialogNewRequest(
                  event, index, 1);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                  color: index.isEven
                      ? whiteColor.withAlpha(30)
                      : Colors.transparent,
                  border:
                      Border.all(color: whiteColor.withAlpha(30), width: 1.5),
                  borderRadius: BorderRadius.circular(5)),
              child: Row(
                children: [
                  Expanded(
                      flex: 24,
                      child: CustomText(
                        // start date - end date
                        text:
                            "${CustomWidgets.formattedStringDates(event.eventStart ?? '')}-${CustomWidgets.formattedStringDates(event.eventEnd ?? '')}",
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 9,
                        maxlines: 2,
                      )),
                  Expanded(
                      flex: 38,
                      child: CustomText(
                        text: event.eventName ?? "N/A",
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 9,
                      )),
                  Expanded(
                    flex: 38,
                    child: CustomText(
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
                  ),
                  // SizedBox(
                  //   width: 2.w,
                  // ),
                  // GestureDetector(
                  //   onTapDown: (tapDownDetails) {
                  //     // get the position of the tap

                  //     // Open three options dialog - Edit, Delete, View
                  //     showThreeOptionsDialog(
                  //         tapDownDetails.globalPosition, event);
                  //   },
                  //   child: Container(
                  //     height: 3.h,
                  //     width: 3.h,
                  //     decoration: BoxDecoration(
                  //       gradient: const LinearGradient(
                  //           colors: [
                  //             Color(0xFFFF00FF),
                  //             Color(0xFF8F00FF),
                  //           ],
                  //           begin: FractionalOffset(0.0, 0.0),
                  //           end: FractionalOffset(1.0, 0.0),
                  //           stops: [0.0, 1.0],
                  //           tileMode: TileMode.clamp),
                  //       borderRadius: BorderRadius.circular(5),
                  //       border: Border.all(color: whiteColor),
                  //     ),
                  //     child: const Center(
                  //       child: Icon(
                  //         Icons.more_vert,
                  //         color: whiteColor,
                  //         size: 15,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          );
        });
  }

  void _showDialogNewRequest(Events eventModel, int index, dynamic dialog) {
    showDialog(
      context: Get.context!,
      builder: (_) => EventDialogNewRequest(
          eventModel: eventModel, index: index, dialog: dialog),
    );
  }
  showThreeOptionsDialog(dynamic offset, Events event) {
    showMenu(
        context: context,
        position:
            RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
        items: [
          PopupMenuItem(
            child: InkWell(
              onTap: () {
                // Edit
                Get.back();
                // _showEditDialog(model);
              },
              child: Row(
                children: [
                  const Icon(
                    Icons.edit,
                    color: pinkColor,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                    text: "Edit",
                    textColor: pinkColor,
                  ),
                ],
              ),
            ),
          ),
          PopupMenuItem(
            child: InkWell(
              onTap: () async {
                Get.back();
                // Delete
                CustomWidgets.showLoader();
                // await DioClient().patch(
                //   "${ApiUrls.deleteCoordinator}/${event.id}",
                //   {},
                // ).then((value) {
                //   Get.back();
                //   // submittedContractorsController.hitGetAllContractorsApi();
                // });
              },
              child: Row(
                children: [
                  const Icon(
                    Icons.delete,
                    color: pinkColor,
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  CustomText(
                    text: "Delete",
                    textColor: pinkColor,
                  ),
                ],
              ),
            ),
          ),
          // PopupMenuItem(
          //   child: InkWell(
          //     onTap: () {
          //       Get.back();
          //       // View
          //       Get.toNamed(Routes.adminContractorsDetailsScreen,
          //           arguments: event);
          //     },
          //     child: Row(
          //       children: [
          //         const Icon(
          //           Icons.remove_red_eye,
          //           color: pinkColor,
          //         ),
          //         SizedBox(
          //           width: 2.w,
          //         ),
          //         CustomText(
          //           text: "View",
          //           textColor: pinkColor,
          //         ),
          //       ],
          //     ),
          //   ),
          // ),
        ]);
  }
}
