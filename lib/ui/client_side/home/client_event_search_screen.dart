import 'dart:async';
import 'package:flutter/material.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:get/get.dart';

class ClientEventSearchScreen extends StatefulWidget {
  const ClientEventSearchScreen({super.key});

  @override
  State<ClientEventSearchScreen> createState() =>
      _ClientEventSearchScreenState();
}

class _ClientEventSearchScreenState extends State<ClientEventSearchScreen> {
  final submittedEventsController = Get.put(SubmittedEventsController());
  String? status;
  Timer? _debounce;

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
                  SizedBox(
                    height: 2.h,
                  ),
                  const Center(
                    child: CustomText(
                      text: "Search Event",
                      textColor: whiteColor,
                    ),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Obx(() {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: submittedEventsController
                                .eventSearchClientController.value,
                            onChanged: (value) {
                              if (_debounce?.isActive ?? false)
                                _debounce!.cancel();

                              _debounce =
                                  Timer(const Duration(milliseconds: 500), () {
                                if ((value ?? "").isNotEmpty) {
                                  submittedEventsController
                                      .hitGetAllEventsClientApi(
                                          eventName: submittedEventsController
                                              .eventSearchClientController
                                              .value
                                              .text
                                              .trim());
                                } else {
                                  submittedEventsController
                                      .allClientSearchEventModel
                                      .clear();
                                }
                              });
                              return null;
                            },
                            onSumbit: (value) {
                              _debounce?.cancel();
                              if ((value ?? "").isNotEmpty) {
                                // submittedEventsController
                                //     .isAdminSearchEnable.value = true;

                                submittedEventsController
                                    .hitGetAllEventsClientApi(
                                        eventName: submittedEventsController
                                            .eventSearchClientController
                                            .value
                                            .text
                                            .trim());
                              } else {
                                submittedEventsController
                                    .allClientSearchEventModel
                                    .clear();
                                // submittedEventsController
                                //     .isAdminSearchEnable.value = false;
                              }
                              return null;
                            },
                            maxLines: 1,
                            iscrossbtn: true,
                            hintText: "Search here",
                            prefixIcon: "assets/images/ic_search.png",
                          ),
                        ),
                        SizedBox(
                          width: 2.w,
                        ),
                        InkWell(
                          onTap: () {
                            Get.toNamed(Routes.buildYourEventScreen,
                                arguments: {'isCreatingEvent': true});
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
                        )
                      ],
                    );
                  }),
                  SizedBox(
                    height: 2.h,
                  ),
                  Expanded(
                    child: Obx(() {
                      return ListView.builder(
                          controller:
                              submittedEventsController.clientEventSearchScroll,
                          shrinkWrap: true,
                          itemCount: submittedEventsController
                                  .allClientSearchEventModel.length +
                              1,
                          physics: const ScrollPhysics(),
                          itemBuilder: (context, index) {
                            if (index ==
                                submittedEventsController
                                    .allClientSearchEventModel.length) {
                              return submittedEventsController
                                      .isLoadingMore.value
                                  ? const Center(
                                      child: CircularProgressIndicator())
                                  : const SizedBox.shrink();
                            }

                            dynamic event = submittedEventsController
                                .allClientSearchEventModel[index];
                            if (event.submitted &&
                                !event.isDeleted &&
                                !event.approved &&
                                !event.isEstimateGenerated) {
                              status = "New Request";
                            } else if (event.submitted &&
                                !event.isDeleted &&
                                !event.isRejected &&
                                event.isEstimateGenerated &&
                                !event.approved) {
                              status = "Action required";
                            } else if (event.submitted &&
                                !event.isDeleted &&
                                !event.isRejected &&
                                event.isEstimateGenerated &&
                                event.clientApproved &&
                                event.approved) {
                              status = "Events";
                            }
                            return InkWell(
                                onTap: () {
                                  if (submittedEventsController
                                      .searchClientController
                                      .value
                                      .text
                                      .isNotEmpty) {
                                    if (event.submitted &&
                                        !event.isDeleted &&
                                        !event.approved &&
                                        !event.isEstimateGenerated) {
                                      submittedEventsController.eventId.value =
                                          event.sId ?? "";
                                      Get.toNamed(
                                          Routes.submittedEventDetailScreen);
                                    } else if (event.submitted &&
                                        !event.isDeleted &&
                                        !event.isRejected &&
                                        event.isEstimateGenerated &&
                                        !event.approved) {
                                      submittedEventsController.eventId.value =
                                          event.sId ?? "";

                                      Get.toNamed(
                                          Routes.actionRequireDetailScreen,
                                          arguments: event.sId ?? "");
                                    } else if (event.submitted &&
                                        !event.isDeleted &&
                                        !event.isRejected &&
                                        event.isEstimateGenerated &&
                                        event.clientApproved &&
                                        event.approved) {
                                      submittedEventsController.eventId.value =
                                          event.sId ?? "";
                                      Get.toNamed(
                                          Routes.clientEventDetailScreen,
                                          arguments: event.sId);
                                    }
                                  } else {
                                    submittedEventsController.eventId.value =
                                        event.sId ?? "";
                                    Get.toNamed(Routes.clientEventDetailScreen,
                                        arguments: event.sId);
                                  }
                                },
                                // onLongPress: () {
                                //   submittedEventsController.eventId
                                //       .value = event.sId ?? "";
                                //   _showDialogNewRequest(
                                //       event, index, 1);
                                // },
                                child: event.submitted &&
                                        !event.isDeleted &&
                                        !event.approved &&
                                        !event.isEstimateGenerated
                                    ? newRequestTile(event, index)
                                    : event.submitted &&
                                            !event.isDeleted &&
                                            !event.isRejected &&
                                            event.isEstimateGenerated &&
                                            !event.approved
                                        ? estimateTile(event, index)
                                        : event.submitted &&
                                                !event.isDeleted &&
                                                !event.isRejected &&
                                                event.isEstimateGenerated &&
                                                event.clientApproved &&
                                                event.approved
                                            ? approvedTile(event, index)
                                            : Container());
                          });
                    }),
                  ),
                ],
              )),
        ));
  }

  Widget newRequestTile(dynamic event, int index) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
          color: event.isRejected!
              ? redColor.withAlpha(60)
              : index.isEven
                  ? whiteColor.withAlpha(30)
                  : Colors.transparent,
          border: Border.all(color: whiteColor.withAlpha(30), width: 1.5),
          borderRadius: BorderRadius.circular(5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (submittedEventsController
              .eventSearchClientController.value.text.isNotEmpty)
            CustomText(
              text: "Status: $status",
              textColor: pinkColor,
              textSize: 9,
            ),
          Row(
            children: [
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: event.eventName ?? "",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w400,
                    textSize: 12,
                  ),
                  CustomText(
                    text: event.venue ?? "",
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
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      CustomText(
                        text:
                            CustomWidgets.formattedStringDateTimeWithFormatIOS(
                          event.eventStart ?? "",
                          "E MM/dd/yyyy",
                        ),
                        textColor: whiteColor,
                        fontWeight: FontWeight.w500,
                        textSize: 10,
                      ),
                      CustomText(
                        text:
                            CustomWidgets.formattedStringDateTimeWithFormatIOS(
                          event.eventEnd ?? "",
                          "E MM/dd/yyyy",
                        ),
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
        ],
      ),
    );
  }

  Widget estimateTile(dynamic estimate, int index) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
          color: index.isEven ? whiteColor.withAlpha(30) : Colors.transparent,
          border: Border.all(color: whiteColor.withAlpha(30), width: 1.5),
          borderRadius: BorderRadius.circular(5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (submittedEventsController
              .eventSearchClientController.value.text.isNotEmpty)
            CustomText(
              text: "Status: $status",
              textColor: pinkColor,
              textSize: 9,
            ),
          Row(
            children: [
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: estimate.eventName ?? "",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 12,
                  ),
                  CustomText(
                    text: estimate.venue ?? "",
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
                        textSize: 8,
                      ),
                      CustomText(
                        text: "End Date:",
                        textColor: whiteColor,
                        fontWeight: FontWeight.w300,
                        textSize: 8,
                      ),
                    ],
                  ),
                  SizedBox(
                    width: 2.w,
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      CustomText(
                        text:
                            CustomWidgets.formattedStringDateTimeWithFormatIOS(
                          estimate.eventStart ?? "",
                          "E MM/dd/yyyy",
                        ),
                        textColor: whiteColor,
                        fontWeight: FontWeight.w500,
                        textSize: 10,
                      ),
                      CustomText(
                        text:
                            CustomWidgets.formattedStringDateTimeWithFormatIOS(
                          estimate.eventEnd ?? "",
                          "E MM/dd/yyyy",
                        ),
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
          SizedBox(
            height: 1.h,
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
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
                text: "Review & Approve Estimate",
                textColor: whiteColor,
                fontWeight: FontWeight.w400,
                textSize: 11,
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget approvedTile(dynamic event, int index) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
          color: index.isEven ? whiteColor.withAlpha(30) : Colors.transparent,
          border: Border.all(color: whiteColor.withAlpha(30), width: 1.5),
          borderRadius: BorderRadius.circular(5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (submittedEventsController
              .eventSearchClientController.value.text.isNotEmpty)
            CustomText(
              text: "Status: $status",
              textColor: pinkColor,
              textSize: 9,
            ),
          Row(
            children: [
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: event.eventName ?? "",
                    textColor: whiteColor,
                    fontWeight: FontWeight.w300,
                    textSize: 12,
                  ),
                  CustomText(
                    text: event.venue ?? "",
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
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      CustomText(
                        text:
                            CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                event.eventStart ?? "", "E MM/dd/yyyy"),
                        textColor: whiteColor,
                        fontWeight: FontWeight.w500,
                        textSize: 10,
                      ),
                      CustomText(
                        text:
                            CustomWidgets.formattedStringDateTimeWithFormatIOS(
                                event.eventEnd ?? "", "E MM/dd/yyyy"),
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
        ],
      ),
    );
  }
}
