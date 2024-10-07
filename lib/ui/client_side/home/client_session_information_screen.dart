import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/get_specific_position.dart';
import 'package:showphaze/network/model/position_info_model.dart';
import 'package:showphaze/network/model/positions_model.dart';
import 'package:showphaze/network/model/schedule_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_model_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../widgets/custom_dropdown.dart';
import '../../../../widgets/custom_text_field.dart';
import 'controller/submitted_event_controller.dart';
import 'dart:math' as math;

class ClientSessionInfoScreen extends StatefulWidget {
  const ClientSessionInfoScreen({super.key});

  @override
  State<ClientSessionInfoScreen> createState() =>
      _ClientSessionInfoScreenState();
}

class _ClientSessionInfoScreenState extends State<ClientSessionInfoScreen> {
  final submittedEventsController = Get.put(SubmittedEventsController());
  int? number;

  final buildYourEventController = Get.put(BuildYourEventController());

  final onboardingController = Get.put(OnboardingController());

  /// Position TextController
  final positionStartDateController = TextEditingController();
  final timeInController = TextEditingController();
  final timeEndController = TextEditingController();
  final quantityController = TextEditingController();
  final attireController = TextEditingController();
  final additionalCommentController = TextEditingController();

  /// Position EditTextController
  final positionStartDateEditController = TextEditingController();
  final timeInEditController = TextEditingController();
  final timeEndEditController = TextEditingController();
  final quantityEditController = TextEditingController();
  final attireEditController = TextEditingController();
  final additionalEditCommentController = TextEditingController();

  String? startDate;
  String? endDates;

  @override
  void initState() {
    number = Get.arguments['number'];
    log('Number: $number');
    submittedEventsController.hitGetSpecificEventApi();
    super.initState();
    // Retrieve and parse arguments
    final arguments = Get.arguments;
    number = arguments['number'] as int?;
    startDate = arguments['startDate'] as String?;
    endDates = arguments['endDate'] as String?;

    // Example usage: calling API or other methods
    submittedEventsController.hitGetSpecificEventApi();
    onboardingController.hitGetPositionsApi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage("assets/images/ic_loginbg.png"),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.7),
              BlendMode.darken,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 2.h,
              ),
              Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 150, // Adjust the width according to your design
                        child: CustomText(
                          text: _truncateText(
                              submittedEventsController.eventName.value, 40),
                          textColor: whiteColor,
                          overflow: TextOverflow.ellipsis,
                          textSize: 12.sp,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      SizedBox(
                        width: 150, // Adjust the width according to your design
                        child: CustomText(
                          text:
                              "(${_truncateText(submittedEventsController.sessionName.value, 40)})",
                          fontWeight: FontWeight.w300,
                          textColor: greenColor,
                          overflow: TextOverflow.ellipsis,
                          textSize: 10.sp,
                        ),
                      ),
                    ],
                  )),
              SizedBox(
                height: 1.h,
              ),
              (number != 2 && number != 3 && number != 4)
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomText(
                          text: "Session Estimate: ",
                          textColor: whiteColor,
                          textSize: 12.sp,
                        ),
                        Obx(() {
                          double totalEstimate = submittedEventsController
                              .specificPosition
                              .map((e) {
                            double timeDiff =
                                e.timeIn != null && e.timeOut != null
                                    ? calculateTimeDiff(
                                        e.timeIn ?? "", e.timeOut ?? "")
                                    : 0;
                            double estimate =
                                calcEstimate(e.terms, e.defaultRate, timeDiff);
                            return estimate;
                          }).fold(
                                  0,
                                  (previousValue, element) =>
                                      previousValue + element);
                          return CustomText(
                            text: "\$${totalEstimate.toStringAsFixed(2)}",
                            textColor: whiteColor,
                            textSize: 12.sp,
                          );
                        })
                      ],
                    )
                  : const SizedBox.shrink(),
              (submittedEventsController.specificPosition.isNotEmpty ||
                      number == 2)
                  ? Row(
                      children: [
                        CustomText(
                          text: "Positions",
                          textColor: whiteColor,
                          textSize: 15,
                        ),
                        const Spacer(),
                        (number == 3 || number == 4)
                            ? const SizedBox()
                            : InkWell(
                                onTap: () {
                                  _addPositionDialog(startDate, endDates);
                                },
                                child: Container(
                                  height: 5.h,
                                  width: 5.h,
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
                                ),
                              )
                      ],
                    )
                  : const SizedBox.shrink(),
              SizedBox(
                height: 1.h,
              ),
              SizedBox(
                height: 1.h,
              ),
              Expanded(
                child: Obx(() {
                  return ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount:
                        submittedEventsController.specificPosition.length,
                    itemBuilder: (context, index) {
                      PositionData? model =
                          submittedEventsController.specificPosition[index];

                      dynamic appliedRate = model.defaultRate;
                      log('Applied Rate: $appliedRate ');
                      double timeDiff =
                          model.timeIn != null && model.timeOut != null
                              ? calculateTimeDiff(
                                  model.timeIn ?? "", model.timeOut ?? "")
                              : 0;

                      double estimate =
                          calcEstimate(model.terms, appliedRate, timeDiff);
                      double vatAmounts =
                          (model.defaultRate ?? 0).toDouble() * 10;
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: whiteColor),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Column(
                          children: [
                            /*InkWell(
                              onTap: () {
                                bool isExpand = model.isExpand ?? false;
                                isExpand = !isExpand;
                                model.isExpand = isExpand;
                                submittedEventsController.specificPosition.refresh();
                              },
                              child:*/
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: model.positionName ?? "N/a",
                                        textColor: whiteColor,
                                        textSize: 10,
                                      ),
                                      CustomText(
                                        text:
                                            CustomWidgets.formattedStringDates(
                                                model.startDate ?? ""),
                                        textColor: whiteColor,
                                        textSize: 8,
                                      ),
                                      CustomText(
                                        text:
                                            "${CustomWidgets.formattedStringTime(model.timeIn ?? "N/A")} - ${CustomWidgets.formattedStringTime(model.timeOut ?? "N/a")}",
                                        textColor: whiteColor,
                                        textSize: 8,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      (number == 2 ||
                                              number == 3 ||
                                              number == 4)
                                          ? Column(
                                              children: [
                                                if (number == 4)
                                                  Row(
                                                    children: [
                                                      CustomText(
                                                        text: "Complexity: ",
                                                        textColor: whiteColor
                                                            .withAlpha(90),
                                                        textSize: 8,
                                                      ),
                                                      CustomText(
                                                        text: model.complexity
                                                                ?.capitalizeFirst ??
                                                            "",
                                                        textColor: whiteColor,
                                                        textSize: 8,
                                                      ),
                                                    ],
                                                  ),
                                                if (number == 4)
                                                  Row(
                                                    children: [
                                                      CustomText(
                                                        text: "Attire: ",
                                                        textColor: whiteColor
                                                            .withAlpha(90),
                                                        textSize: 8,
                                                      ),
                                                      CustomText(
                                                        text: model.attire
                                                                ?.capitalizeFirst ??
                                                            "",
                                                        textColor: whiteColor,
                                                        textSize: 8,
                                                      ),
                                                    ],
                                                  ),
                                                Row(
                                                  children: [
                                                    CustomText(
                                                      text: "Info: ",
                                                      textColor: whiteColor
                                                          .withAlpha(90),
                                                      textSize: 8,
                                                    ),
                                                    CustomText(
                                                      text: model.selectOption
                                                              ?.capitalizeFirst ??
                                                          "",
                                                      textColor: whiteColor,
                                                      textSize: 8,
                                                    ),
                                                  ],
                                                ),
                                                if (number != 4)
                                                  Row(
                                                    children: [
                                                      CustomText(
                                                        text: "Quantity: ",
                                                        textColor: whiteColor
                                                            .withAlpha(90),
                                                        textSize: 8,
                                                      ),
                                                      CustomText(
                                                        text: model.quantity
                                                            .toString(),
                                                        textColor: whiteColor,
                                                        textSize: 8,
                                                      ),
                                                    ],
                                                  ),
                                              ],
                                            )
                                          : Column(
                                              children: [
                                                Row(
                                                  children: [
                                                    CustomText(
                                                      text: "Complexity: ",
                                                      textColor: whiteColor
                                                          .withAlpha(90),
                                                      textSize: 8,
                                                    ),
                                                    CustomText(
                                                      text: model.complexity
                                                              ?.capitalizeFirst ??
                                                          "",
                                                      textColor: whiteColor,
                                                      textSize: 8,
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    CustomText(
                                                      text: "Attire: ",
                                                      textColor: whiteColor
                                                          .withAlpha(90),
                                                      textSize: 8,
                                                    ),
                                                    CustomText(
                                                      text: model.attire ?? "",
                                                      textColor: whiteColor,
                                                      textSize: 8,
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    CustomText(
                                                      text: "Info: ",
                                                      textColor: whiteColor
                                                          .withAlpha(90),
                                                      textSize: 8,
                                                    ),
                                                    CustomText(
                                                      text: model.selectOption
                                                              ?.capitalizeFirst ??
                                                          "",
                                                      textColor: whiteColor,
                                                      textSize: 8,
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                      /* SizedBox(
                                          width: 2.w,
                                        ),
                                        Transform.rotate(
                                          angle: (model.isExpand ?? false) ? -80 * math.pi / 80 : 0,
                                          child: Image(
                                            image: const AssetImage('assets/images/ic_arrow_down.png'),
                                            height: 3.h,
                                          ),
                                        ),*/
                                    ],
                                  ),
                                ),
                                if (number != 3 && number != 4)
                                  SizedBox(
                                    width: 4.w,
                                  ),
                                if (number != 3 && number != 4)
                                  Row(
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          _showUpdatePositionDialog(
                                              model, index);
                                        },
                                        child: Image(
                                          image: const AssetImage(
                                              "assets/images/ic_edit_admin.png"),
                                          height: 4.25.h,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            (number != 2 && number != 4)
                                ? Column(
                                    children: [
                                      Divider(
                                        color: pinkColor,
                                        height: 2.h,
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          RichText(
                                            text: TextSpan(
                                              children: [
                                                const TextSpan(
                                                  text: 'Rate: ',
                                                  style: TextStyle(
                                                    color: pinkColor,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text:
                                                      "\$${model.defaultRate.toString()}",
                                                  style: const TextStyle(
                                                    color:
                                                        whiteColor, // Set white color for the rest of the text
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            maxLines: 5,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          RichText(
                                            text: TextSpan(
                                              children: [
                                                const TextSpan(
                                                  text: 'Estimate: ',
                                                  style: TextStyle(
                                                    color: pinkColor,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: "\$$estimate",
                                                  style: const TextStyle(
                                                    color:
                                                        whiteColor, // Set white color for the rest of the text
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            maxLines: 5,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      )
                                    ],
                                  )
                                : number == 2 || number == 4
                                    ? const SizedBox.shrink()
                                    : Column(
                                        children: [
                                          Divider(
                                            color: pinkColor,
                                            height: 2.h,
                                          ),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: RichText(
                                                  text: TextSpan(
                                                    children: [
                                                      const TextSpan(
                                                        text: 'Comments: ',
                                                        style: TextStyle(
                                                          color: pinkColor,
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ),
                                                      TextSpan(
                                                        text: model
                                                                .additionalComments ??
                                                            "N/A",
                                                        style: const TextStyle(
                                                          color:
                                                              whiteColor, // Set white color for the rest of the text
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  maxLines: 5,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                            /*  ),*/
                            /* Visibility(
                              visible: model.isExpand ?? false,
                              child: Column(
                                children: [
                                  Divider(
                                    color: pinkColor,
                                    height: 2.h,
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: RichText(
                                          text: TextSpan(
                                            children: [
                                              const TextSpan(
                                                text: 'Comments: ',
                                                style: TextStyle(
                                                  color: pinkColor,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                              TextSpan(
                                                text: model.positionDescription ?? "N/A",
                                                style: const TextStyle(
                                                  color: whiteColor, // Set white color for the rest of the text
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                            ],
                                          ),
                                          maxLines: 5,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),*/
                            (number == 4)
                                ? Column(
                                    children: [
                                      Divider(
                                        color: pinkColor,
                                        height: 3.h,
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text: "Actual Start: ",
                                                  textColor: greenColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: model.actualStart !=
                                                          null
                                                      ? CustomWidgets
                                                          .formattedStringDateTimeWithFormatIOSNotification(
                                                              model.actualStart ??
                                                                  "",
                                                              "hh:mm a")
                                                      : "N/A",
                                                  textColor: whiteColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text: "Actual End: ",
                                                  textColor: greenColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: model.actualEnd != null
                                                      ? CustomWidgets
                                                          .formattedStringDateTimeWithFormatIOSNotification(
                                                              model.actualEnd ??
                                                                  "",
                                                              "hh:mm a")
                                                      : "N/A",
                                                  textColor: whiteColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      Divider(
                                        color: pinkColor,
                                        height: 3.h,
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              CustomText(
                                                text: "OT: ",
                                                textColor: pinkColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text:
                                                    "${model.oT ?? "N/A"} Hours",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              CustomText(
                                                text: "DT: ",
                                                textColor: pinkColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text:
                                                    "${model.dT ?? "N/A"} Hours",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              CustomText(
                                                text: "Meal Penalty: ",
                                                textColor: pinkColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                              CustomText(
                                                text:
                                                    model.mealPenalty ?? "N/A",
                                                textColor: whiteColor,
                                                textSize: 11,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      Divider(
                                        color: pinkColor,
                                        height: 3.h,
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text: "1st Break: ",
                                                  textColor: pinkColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text:
                                                      // HH:mm a
                                                      CustomWidgets
                                                          .formattedStringDateTimeWithFormatIOSNotification(
                                                              model.firstBreak ??
                                                                  "",
                                                              "hh:mm a"),
                                                  textColor: whiteColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text: "In: ",
                                                  textColor: pinkColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text:
                                                      // HH:mm a
                                                      CustomWidgets
                                                          .formattedStringDateTimeWithFormatIOSNotification(
                                                              model.afterFirstBreakIn ??
                                                                  "",
                                                              "hh:mm a"),
                                                  textColor: whiteColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      Divider(
                                        color: pinkColor,
                                        height: 3.h,
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text: "2nd Break: ",
                                                  textColor: pinkColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: // HH:mm a
                                                      CustomWidgets
                                                          .formattedStringDateTimeWithFormatIOSNotification(
                                                              model.secondBreak ??
                                                                  "",
                                                              "hh:mm a"),
                                                  textColor: whiteColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text: "In: ",
                                                  textColor: pinkColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: // HH:mm a
                                                      CustomWidgets
                                                          .formattedStringDateTimeWithFormatIOSNotification(
                                                              model.afterSecondBreakIn ??
                                                                  "",
                                                              "hh:mm a"),
                                                  textColor: whiteColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      Divider(
                                        color: pinkColor,
                                        height: 3.h,
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                CustomText(
                                                  text: "Notes: ",
                                                  textColor: greenColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                CustomText(
                                                  text: model.notes ?? "N/A",
                                                  textColor: whiteColor,
                                                  textSize: 11,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  )
                                : const SizedBox(),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ),
              SizedBox(
                height: 2.h,
              ),
              // CustomButton(
              //     onTap: () {
              //       _showAddPositionDialog();
              //     },
              //     color: pinkColor,
              //     title: "Add Position")
            ],
          ),
        ),
      ),
    );
  }

  void _showAddPositionDialog() {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 85.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Center(
                    child: CustomText(
                      text: "Add Position",
                      fontWeight: FontWeight.w400,
                      textAlign: TextAlign.center,
                      textColor: whiteColor,
                      textSize: 14,
                    ),
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  CustomTextField(
                    controller: TextEditingController(),
                    hintText: "Type here to search position...",
                    borderColor: pinkColor,
                    prefixIcon: "assets/images/ic_search.png",
                    surfixIconColor: pinkColor,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomDropdownButton(
                    items: [],
                    onChanged: (onChanged) {},
                    selectedValue: "Select date",
                    heading: "Start Date",
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: CustomTextField(
                              controller: TextEditingController(),
                              heading: "Time In ",
                              hintText: "Select Time",
                              suffixIcon: "assets/images/ic_white_clock.png")),
                      SizedBox(
                        width: 3.w,
                      ),
                      Expanded(
                          child: CustomTextField(
                              controller: TextEditingController(),
                              heading: "Time End ",
                              hintText: "Select Time",
                              suffixIcon: "assets/images/ic_white_clock.png")),
                    ],
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: CustomDropdownButton(
                        items: [],
                        onChanged: (value) {},
                        heading: "Quantity",
                        selectedValue: "0",
                      )),
                      SizedBox(
                        width: 3.w,
                      ),
                      Expanded(
                          child: CustomDropdownButton(
                        items: [],
                        onChanged: (value) {},
                        heading: "Complexity",
                        selectedValue: "None",
                      )),
                    ],
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  CustomText(
                    text: "Select An Option",
                    textSize: 12,
                    fontWeight: FontWeight.w300,
                    textColor: whiteColor,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            submittedEventsController.radioOption.value = 0;
                          },
                          child: Row(
                            children: [
                              Container(
                                  height: 2.2.h,
                                  width: 2.2.h,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: whiteColor, width: 1.5)),
                                  child: Container(
                                    height: 2.h,
                                    width: 2.h,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: submittedEventsController
                                                    .radioOption.value ==
                                                0
                                            ? pinkColor
                                            : Colors.transparent),
                                  )),
                              CustomText(
                                text: "  Launch Provided",
                                textSize: 12,
                                fontWeight: FontWeight.w300,
                                textColor: submittedEventsController
                                            .radioOption.value ==
                                        0
                                    ? pinkColor
                                    : whiteColor,
                              )
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            submittedEventsController.radioOption.value = 1;
                          },
                          child: Row(
                            children: [
                              Container(
                                  height: 2.2.h,
                                  width: 2.2.h,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: whiteColor, width: 1.5)),
                                  child: Container(
                                    height: 2.h,
                                    width: 2.h,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: submittedEventsController
                                                    .radioOption.value ==
                                                1
                                            ? pinkColor
                                            : Colors.transparent),
                                  )),
                              CustomText(
                                text: "  1 Hour Walkaway",
                                textSize: 12,
                                fontWeight: FontWeight.w300,
                                textColor: submittedEventsController
                                            .radioOption.value ==
                                        1
                                    ? pinkColor
                                    : whiteColor,
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    controller: TextEditingController(),
                    heading: "Attire",
                    hintText: "Type here...",
                    textInputAction: TextInputAction.next,
                    maxLength: 10,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    controller: TextEditingController(),
                    heading: "Additional Comment",
                    hintText: "Type here...",
                    textInputAction: TextInputAction.next,
                    maxLength: 10,
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: CustomButton(
                              onTap: () {},
                              color: pinkColor,
                              title: "Add Position")),
                      SizedBox(
                        width: 4.w,
                      ),
                      Expanded(
                          child: CustomStrokeBtn(onTap: () {}, title: "Cancel"))
                    ],
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Position Logic
  void _addPositionDialog(startDate, endDates) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Obx(() {
          return Container(
            width: double.infinity,
            height: 68.h,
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
                  CustomText(
                    text: "Position",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 14,
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: CustomSearchableDropdown(
                      items: onboardingController.positionsList,
                      onChanged: (value) {
                        buildYourEventController.positionData.value = value;
                      },
                    ),
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  InkWell(
                    onTap: () {
                      _selectDatePosition(context, true, startDate, endDates);
                    },
                    child: CustomTextField(
                      heading: "Start Date  ",
                      controller: positionStartDateController,
                      hintText: "Type here...",
                      suffixIcon: 'assets/images/ic_calender.png',
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      enabled: false,
                    ),
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: InkWell(
                        onTap: () {
                          _selectTime(context, true);
                        },
                        child: CustomTextField(
                            controller: timeInController,
                            enabled: false,
                            heading: "Time In ",
                            hintText: "Select Time",
                            suffixIcon: "assets/images/ic_white_clock.png"),
                      )),
                      SizedBox(
                        width: 3.w,
                      ),
                      Expanded(
                          child: InkWell(
                        onTap: () {
                          _selectTime(context, false);
                        },
                        child: CustomTextField(
                            controller: timeEndController,
                            heading: "Time End ",
                            enabled: false,
                            hintText: "Select Time",
                            suffixIcon: "assets/images/ic_white_clock.png"),
                      )),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: CustomTextField(
                        controller: quantityController,
                        heading: "Quantity",
                        textInputType: TextInputType.number,
                        hintText: "0",
                      )),
                      SizedBox(
                        width: 3.w,
                      ),
                      Expanded(
                          child: CustomDropdownButton(
                        items: const ["None", "Low", "Medium", "High"],
                        onChanged: (value) {
                          buildYourEventController.complexity.value =
                              value ?? "";
                        },
                        heading: "Complexity",
                        selectedValue:
                            buildYourEventController.complexity.value,
                      )),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomText(
                    text: "Select An Option",
                    textSize: 12,
                    fontWeight: FontWeight.w300,
                    textColor: whiteColor,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            buildYourEventController.radioOption.value = 0;
                          },
                          child: Row(
                            children: [
                              Container(
                                  height: 2.2.h,
                                  width: 2.2.h,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: whiteColor, width: 1.5)),
                                  child: Container(
                                    height: 2.h,
                                    width: 2.h,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: buildYourEventController
                                                    .radioOption.value ==
                                                0
                                            ? pinkColor
                                            : Colors.transparent),
                                  )),
                              CustomText(
                                text: "  Lunch Provided",
                                textSize: 12,
                                fontWeight: FontWeight.w300,
                                textColor: buildYourEventController
                                            .radioOption.value ==
                                        0
                                    ? pinkColor
                                    : whiteColor,
                              )
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 1.h,
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            buildYourEventController.radioOption.value = 1;
                          },
                          child: Row(
                            children: [
                              Container(
                                  height: 2.2.h,
                                  width: 2.2.h,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: whiteColor, width: 1.5)),
                                  child: Container(
                                    height: 2.h,
                                    width: 2.h,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: buildYourEventController
                                                    .radioOption.value ==
                                                1
                                            ? pinkColor
                                            : Colors.transparent),
                                  )),
                              CustomText(
                                text: "  1 Hour Walkaway",
                                textSize: 12,
                                fontWeight: FontWeight.w300,
                                textColor: buildYourEventController
                                            .radioOption.value ==
                                        1
                                    ? pinkColor
                                    : whiteColor,
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomDropdownButton(
                    items: const [
                      "Blacks (Shorts OK)",
                      "Tech Blacks",
                      "Dress Blacks",
                      "Show Blacks"
                    ],
                    onChanged: (value) {
                      buildYourEventController.attire.value = value ?? "";
                    },
                    heading: "Attire",
                    selectedValue: buildYourEventController.attire.value,
                    suggestion: "Select Attire",
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  CustomTextField(
                    controller: additionalCommentController,
                    heading: "Additional Comment",
                    hintText: "Type here...",
                    textInputAction: TextInputAction.next,
                    maxLength: 100,
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: CustomButton(
                              onTap: () {
                                hitAddPositionApi();
                              },
                              color: pinkColor,
                              title: "Add Position")),
                      SizedBox(
                        width: 4.w,
                      ),
                      Expanded(
                          child: CustomStrokeBtn(
                              onTap: () {
                                Get.back();
                              },
                              title: "Cancel"))
                    ],
                  )
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  DateTime selectedDate = DateTime.now();

  parseDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return null; // Return null if the input is null or empty
    }

    try {
      return DateTime.parse(dateTimeString);
    } catch (e) {
      // Handle parsing errors, e.g., log the error or return null
      print('Error parsing date: $e');
      return null;
    }
  }

  DateTime selectedDatePosition = DateTime.now();

  Future<void> _selectDatePosition(
      BuildContext context, bool fromDate, startDate, endDates) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(startDate.toString()),
        lastDate: parseDateTime(endDates.toString()));
    if (picked != null) {
      setState(() {
        selectedDatePosition = picked;
        if (fromDate) {
          positionStartDateController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePosition.toIso8601String());
        } else {
          positionStartDateController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePosition.toIso8601String());
        }
      });
    }
  }

  DateTime selectedDatePositionEdit = DateTime.now();

  Future<void> _selectDatePositionEdit(
      BuildContext context, bool fromDate, startDate, endDates) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(startDate.toString()),
        lastDate: parseDateTime(endDates.toString()));
    if (picked != null && picked != selectedDatePositionEdit) {
      setState(() {
        selectedDatePositionEdit = picked;
        if (fromDate) {
          positionStartDateEditController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePositionEdit.toIso8601String());
        } else {
          positionStartDateEditController.text =
              CustomWidgets.formattedStringDateYy(
                  selectedDatePositionEdit.toIso8601String());
        }
      });
    }
  }

  TimeOfDay selectedTime = TimeOfDay.now();

  Future<void> _selectTime(BuildContext context, bool isFromIn) async {
    final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: selectedTime,
        builder: (BuildContext? context, Widget? child) {
          return MediaQuery(
            data:
                MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
            child: child!,
          );
        });

    if (pickedTime != null) {
      setState(() {
        selectedTime = pickedTime;

        if (isFromIn) {
          timeInController.text = _formatTimeOfDay(selectedTime);
        } else {
          timeEndController.text = _formatTimeOfDay(selectedTime);
        }
      });
    }
  }

  TimeOfDay selectedTimeEdit = TimeOfDay.now();

  Future<void> _selectTimeEdit(BuildContext context, bool isFromIn) async {
    final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: selectedTimeEdit,
        builder: (BuildContext? context, Widget? child) {
          return MediaQuery(
            data:
                MediaQuery.of(context!).copyWith(alwaysUse24HourFormat: false),
            child: child!,
          );
        });
    if (pickedTime != null) {
      setState(() {
        selectedTimeEdit = pickedTime;

        if (isFromIn) {
          timeInEditController.text = _formatTimeOfDay(selectedTimeEdit);
        } else {
          timeEndEditController.text = _formatTimeOfDay(selectedTimeEdit);
        }
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    final format = MaterialLocalizations.of(context).formatTimeOfDay;
    return format(time);
  }

  hitAddPositionApi() async {
    if ((buildYourEventController.positionData.value.sId ?? "").isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select position");
      return;
    }
    if (positionStartDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (timeInController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select time in");
      return;
    }
    if (timeEndController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select time end");
      return;
    }
    if (quantityController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter quantity");
      return;
    }
    // if (additionalCommentController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter additional comment");
    //   return;
    // }
    String startDate = DateFormat('yyyy-MM-dd').format(DateFormat('MM/dd/yyyy')
        .parse(positionStartDateController.text.trim()));
    String timeIn = CustomWidgets.combineDateAndTime(
        startDate, timeInController.text.toString());
    String timeOut = CustomWidgets.combineDateAndTime(
        startDate, timeEndController.text.toString());

    var map = {
      "positionId": buildYourEventController.positionData.value.sId ?? "",
      "positionName":
          buildYourEventController.positionData.value.positionName ?? "",
      "startDate": startDate,
      "timeIn": timeIn,
      "timeOut": timeOut,
      "quantity": int.parse(quantityController.text.trim()),
      "complexity": buildYourEventController.complexity.value.toLowerCase(),
      "selectOption": buildYourEventController.radioOption.value == 0
          ? "lunch provided"
          : "1 hour walk away",
      "additionalComments": additionalCommentController.text.trim(),
      "attire": buildYourEventController.attire.value
    };

    CustomWidgets.showLoader();

    await DioClient()
        .put(
            "${ApiUrls.addPosition}/${submittedEventsController.sessionsList.first.sId ?? ""}",
            map)
        .then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<PositionsInfoModel>.fromJson(
          value.data,
          (json) => PositionsInfoModel.fromJson(json),
        );
        if ((response.message ?? "") == "Positions added successfully") {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          await DioClient().put(
              "${ApiUrls.addLog}/${submittedEventsController.eventId.value}", {
            "actionById": userModel.id,
            "positionId": buildYourEventController.positionData.value.sId,
            "description":
                "${buildYourEventController.positionData.value.positionName} position is added"
          });
          Get.back();
          positionStartDateController.text = "";
          timeInController.text = "";
          timeEndController.text = "";
          quantityController.text = "";
          attireController.text = "";
          additionalCommentController.text = "";
          buildYourEventController.positionData.value =
              Positions(positionName: "");

          CustomWidgets.successSnackBar(content: "Position Added");
          buildYourEventController.positionDataList.clear();
          buildYourEventController.attire.value = "";
          for (Position positionData
              in (response.data?.session?.position ?? [])) {
            buildYourEventController.positionDataList
                .addAll(positionData.positionData ?? []);
          }
          submittedEventsController.hitGetSessionsApi();
          submittedEventsController.specificPosition.refresh();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  /// Edit position
  void _showUpdatePositionDialog(PositionData model, int index) {
    positionStartDateEditController.text =
        CustomWidgets.formattedStringDateYy(model.startDate ?? "");
    timeInEditController.text =
        CustomWidgets.formattedStringTime(model.timeIn ?? "");
    timeEndEditController.text =
        CustomWidgets.formattedStringTime(model.timeOut ?? "");
    quantityEditController.text = (model.quantity ?? 0).toString();
    buildYourEventController.complexityEdit.value = model.complexity ?? "";

    print(model.selectOption ?? "");

    if ((model.selectOption ?? "").contains("lunch") ||
        (model.selectOption ?? "").contains("Lunch")) {
      buildYourEventController.radioOptionEdit.value = 0;
    } else {
      buildYourEventController.radioOptionEdit.value = 1;
    }
    buildYourEventController.attireEdit.value = model.attire ?? "";
    additionalEditCommentController.text = model.additionalComments ?? "";

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
          contentPadding: EdgeInsets.zero,
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          content: Obx(() {
            return Container(
              width: double.infinity,
              height: 68.h,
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
                    CustomText(
                      text: "Edit Position",
                      fontWeight: FontWeight.w400,
                      textAlign: TextAlign.center,
                      textColor: whiteColor,
                      textSize: 14,
                    ),
                    /* SizedBox(
                  height: 1.5.h,
                ),
                SizedBox(
                  width: double.infinity,
                  child: CustomSearchableDropdown(
                    items: onboardingController.positionsList,
                    onChanged: (value) {
                      buildYourEventController.positionData.value = value;
                    },
                  ),
                ),*/
                    SizedBox(
                      height: 0.5.h,
                    ),
                    InkWell(
                      onTap: () {
                        _selectDatePositionEdit(
                            context, true, startDate, endDates);
                      },
                      child: CustomTextField(
                        heading: "Start Date  ",
                        controller: positionStartDateEditController,
                        hintText: "Type here...",
                        suffixIcon: 'assets/images/ic_calender.png',
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        enabled: false,
                      ),
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: InkWell(
                          onTap: () {
                            _selectTimeEdit(context, true);
                          },
                          child: CustomTextField(
                              controller: timeInEditController,
                              enabled: false,
                              heading: "Time In ",
                              hintText: "Select Time",
                              suffixIcon: "assets/images/ic_white_clock.png"),
                        )),
                        SizedBox(
                          width: 3.w,
                        ),
                        Expanded(
                            child: InkWell(
                          onTap: () {
                            _selectTimeEdit(context, false);
                          },
                          child: CustomTextField(
                              controller: timeEndEditController,
                              heading: "Time End ",
                              enabled: false,
                              hintText: "Select Time",
                              suffixIcon: "assets/images/ic_white_clock.png"),
                        )),
                      ],
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    Row(
                      children: [
                        /* Expanded(
                        child: CustomTextField(
                          controller: quantityEditController,
                          heading: "Quantity",
                          textInputType: TextInputType.number,
                          hintText: "0",
                        )),
                    SizedBox(
                      width: 3.w,
                    ),*/
                        Expanded(
                            child: CustomDropdownButton(
                          items: const ["None", "Low", "Medium", "High"],
                          onChanged: (value) {
                            buildYourEventController.complexityEdit.value =
                                value ?? "";
                          },
                          heading: "Complexity",
                          selectedValue:
                              buildYourEventController.complexityEdit.value,
                        )),
                      ],
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    CustomText(
                      text: "Select An Option",
                      textSize: 12,
                      fontWeight: FontWeight.w300,
                      textColor: whiteColor,
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              buildYourEventController.radioOptionEdit.value =
                                  0;
                            },
                            child: Row(
                              children: [
                                Container(
                                    height: 2.2.h,
                                    width: 2.2.h,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: whiteColor, width: 1.5)),
                                    child: Container(
                                      height: 2.h,
                                      width: 2.h,
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: buildYourEventController
                                                      .radioOptionEdit.value ==
                                                  0
                                              ? pinkColor
                                              : Colors.transparent),
                                    )),
                                CustomText(
                                  text: "  Lunch Provided",
                                  textSize: 12,
                                  fontWeight: FontWeight.w300,
                                  textColor: buildYourEventController
                                              .radioOptionEdit.value ==
                                          0
                                      ? pinkColor
                                      : whiteColor,
                                )
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              buildYourEventController.radioOptionEdit.value =
                                  1;
                            },
                            child: Row(
                              children: [
                                Container(
                                    height: 2.2.h,
                                    width: 2.2.h,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: whiteColor, width: 1.5)),
                                    child: Container(
                                      height: 2.h,
                                      width: 2.h,
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: buildYourEventController
                                                      .radioOptionEdit.value ==
                                                  1
                                              ? pinkColor
                                              : Colors.transparent),
                                    )),
                                CustomText(
                                  text: "  1 Hour Walkaway",
                                  textSize: 12,
                                  fontWeight: FontWeight.w300,
                                  textColor: buildYourEventController
                                              .radioOptionEdit.value ==
                                          1
                                      ? pinkColor
                                      : whiteColor,
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    CustomDropdownButton(
                      items: const [
                        "Blacks (Shorts OK)",
                        "Tech Blacks",
                        "Dress Blacks",
                        "Show Blacks"
                      ],
                      onChanged: (value) {
                        log("$value");
                        buildYourEventController.attireEdit.value = value ?? "";
                      },
                      heading: "Attire",
                      selectedValue: buildYourEventController.attireEdit.value,
                      suggestion: "Select Attire",
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    CustomTextField(
                      controller: additionalEditCommentController,
                      heading: "Additional Comment",
                      hintText: "Type here...",
                      textInputAction: TextInputAction.next,
                      maxLength: 100,
                    ),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: CustomButton(
                          onTap: () {
                            Get.back();
                            hitUpdatePositionApi(model, model.sId ?? "",
                                model.positionName ?? "", index);
                          },
                          color: pinkColor,
                          title: "Update",
                          textSize: 12,
                        )),
                        SizedBox(
                          width: 4.w,
                        ),
                        Expanded(
                            child: CustomStrokeBtn(
                                onTap: () {
                                  Get.back();
                                },
                                title: "Cancel"))
                      ],
                    ),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    Divider(
                      color: pinkColor,
                      height: 2.h,
                    ),
                    SizedBox(
                      height: 1.5.h,
                    ),
                    CustomButton(
                        onTap: () {
                          Get.back();
                          _showDeletePositionDialog(model, index);
                        },
                        color: pinkColor,
                        title: "Delete")
                  ],
                ),
              ),
            );
          })),
    );
  }

  hitUpdatePositionApi(PositionData model, String positionId,
      String positionName, int index) async {
    /// On Update Time this should be not required.
    /* if ((buildYourEventController.positionData.value.sId ?? "").isEmpty) {
      print("Position id :: ${buildYourEventController.positionData.value.sId ?? ""}");
      CustomWidgets.errorSnackBar(content: "Please select position");
      return;
    }*/
    if (positionStartDateEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (timeInEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select time in");
      return;
    }
    if (timeEndEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select time end");
      return;
    }
    if (quantityEditController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter quantity");
      return;
    }
    // if (additionalEditCommentController.text.trim().isEmpty) {
    //   CustomWidgets.errorSnackBar(content: "Please enter additional comment");
    //   return;
    // }

    String startDate = positionStartDateEditController.text.trim();
    String timeIn = CustomWidgets.combineDateAndTime(
        startDate, timeInEditController.text.toString());
    String timeOut = CustomWidgets.combineDateAndTime(
        startDate, timeEndEditController.text.toString());
    startDate = DateFormat('yyyy-MM-dd')
        .format(DateFormat('MM/dd/yyyy').parse(startDate));

    var map = {
      "id": model.sId ?? "",
      "positionId": model.positionId ?? "",
      "positionName": model.positionName ?? "",
      "startDate": startDate,
      "timeIn": timeIn,
      "timeOut": timeOut,
      "quantity": int.parse(quantityEditController.text.trim()),
      "complexity": buildYourEventController.complexityEdit.value.toLowerCase(),
      "selectOption": buildYourEventController.radioOptionEdit.value == 0
          ? "lunch provided"
          : "1 hour walk away",
      "additionalComments": additionalEditCommentController.text.trim(),
      "attire": buildYourEventController.attireEdit.value
    };

    CustomWidgets.showLoader();
    await DioClient()
        .put(
            "${ApiUrls.updatePosition}/${submittedEventsController.sessionId.value}",
            map)
        .then((value) async {
      Get.back();
      if (value != null) {
        UserModel userModel = Get.find<Storage>().restoreUserData();
        Map previousValues = {};
        Map updatedValues = {};

        if (model.startDate != startDate) {
          previousValues["startDate"] = model.startDate;
          updatedValues["startDate"] = startDate;
        }
        if (model.timeIn != timeIn) {
          previousValues["timeIn"] = model.timeIn;
          updatedValues["timeIn"] = timeIn;
        }
        if (model.timeOut != timeOut) {
          previousValues["timeOut"] = model.timeOut;
          updatedValues["timeOut"] = timeOut;
        }
        if (model.quantity != int.parse(quantityEditController.text.trim())) {
          previousValues["quantity"] = model.quantity;
          updatedValues["quantity"] =
              int.parse(quantityEditController.text.trim());
        }
        if (model.complexity !=
            buildYourEventController.complexityEdit.value.toLowerCase()) {
          previousValues["complexity"] = model.complexity;
          updatedValues["complexity"] =
              buildYourEventController.complexityEdit.value.toLowerCase();
        }
        if (model.selectOption !=
            (buildYourEventController.radioOptionEdit.value == 0
                ? "lunch provided"
                : "1 hour walk away")) {
          previousValues["selectOption"] = model.selectOption;
          updatedValues["selectOption"] =
              buildYourEventController.radioOptionEdit.value == 0
                  ? "lunch provided"
                  : "1 hour walk away";
        }
        if (model.additionalComments !=
            additionalEditCommentController.text.trim()) {
          previousValues["additionalComments"] = model.additionalComments;
          updatedValues["additionalComments"] =
              additionalEditCommentController.text.trim();
        }
        if (model.attire != buildYourEventController.attireEdit.value) {
          previousValues["attire"] = model.attire;
          updatedValues["attire"] = buildYourEventController.attireEdit.value;
        }

        log("previousValues: $previousValues");
        log("updatedValues: $updatedValues");
        if (previousValues.isNotEmpty && updatedValues.isNotEmpty) {
          await DioClient().put(
              "${ApiUrls.addLog}/${submittedEventsController.eventId.value}", {
            "actionById": userModel.id,
            "sessionId": submittedEventsController.sessionId.value,
            "positionId": model.sId,
            "description": "${model.positionName} position is edited",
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
        buildYourEventController.attireEdit.value = "";
        CustomWidgets.successSnackBar(content: "Position updated");
        submittedEventsController.specificPosition.refresh();
        submittedEventsController.hitGetSpecificEventApi2(hideLoader: true);
      }
    });
  }

  void _showDeletePositionDialog(PositionData model, int index) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: blackColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: pinkColor, width: 1),
          ),
          padding: const EdgeInsets.all(15),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomText(
                  text: "Delete",
                  textColor: whiteColor,
                ),
                SizedBox(
                  height: 2.h,
                ),
                CustomText(
                  text: "Are you sure you want to delete this session?",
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
                        onTap: () async {
                          Get.back();
                          CustomWidgets.showLoader();
                          await DioClient().patch(
                            "${ApiUrls.deletePosition}/?sessionId=${submittedEventsController.sessionId.value}&id=${model.sId ?? ""}",
                            {},
                          ).then((value) async {
                            // Delete log
                            UserModel userModel =
                                Get.find<Storage>().restoreUserData();
                            await DioClient().put(
                                "${ApiUrls.addLog}/${submittedEventsController.eventId.value}",
                                {
                                  "actionById": userModel.id,
                                  "positionId": model.sId,
                                  "description":
                                      "${model.positionName} position is deleted"
                                });
                            Get.back();
                            if (value != null) {
                              if (value.statusCode == 200) {
                                var map = {
                                  "isEventEditedAfterEstimate": true,
                                };
                                await DioClient()
                                    .patch(
                                        "${ApiUrls.isEventEditedAfterEstimate}/${submittedEventsController.eventId.value}",
                                        map)
                                    .then((value) {});
                                submittedEventsController.specificPosition
                                    .removeAt(index);
                                submittedEventsController.specificPosition
                                    .refresh();
                                submittedEventsController
                                    .hitGetSpecificEventApi2(hideLoader: true);
                              }
                            }
                          });
                        },
                        color: redColor,
                        title: "Delete",
                      ),
                    ),
                    SizedBox(
                      width: 4.w,
                    ),
                    Expanded(
                      child: CustomStrokeBtn(
                        onTap: () {
                          Get.back();
                        },
                        title: "Cancel",
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 2.5.h,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

double calcEstimate(Terms terms, dynamic appliedRate, double timeDiff) {
  double halfDay = terms.halfDayHours.toDouble();
  double fullDay = terms.fullDayHours.toDouble();
  double overTime = terms.overTimeHours.toDouble();

  double estimate = 0;

  timeDiff = timeDiff / 60;

  if (timeDiff == 0) {
    timeDiff = fullDay.toDouble();
  }

  if (halfDay == 0 || fullDay == 0 || overTime == 0) {
    return 0;
  }

  if (timeDiff <= halfDay) {
    estimate = appliedRate * halfDay;
  } else if (timeDiff <= fullDay) {
    estimate = appliedRate * fullDay;
  } else if (timeDiff <= (fullDay + overTime)) {
    estimate =
        (appliedRate * fullDay) + ((timeDiff - fullDay) * (appliedRate * 1.5));
  } else {
    estimate = (appliedRate * fullDay) +
        overTime * (appliedRate * 1.5) +
        (timeDiff - fullDay - overTime) * (appliedRate * 2);
  }
  log('Estimate: $estimate');
  return estimate;
}

double calculateTimeDiff(String timeIn, String timeOut) {
  DateTime inTime = DateTime.tryParse(timeIn) ?? DateTime.now();
  DateTime outTime = DateTime.tryParse(timeOut) ?? DateTime.now();
  double timeDiff = outTime.difference(inTime).inMinutes.toDouble().abs();
  log('Time Diff: ${timeDiff / 60}');
  return timeDiff;
}

String _truncateText(String text, int wordLimit) {
  List<String> words = text.split(' ');
  if (words.length > wordLimit) {
    return '${words.sublist(0, wordLimit).join(' ')}...';
  }
  return text;
}
