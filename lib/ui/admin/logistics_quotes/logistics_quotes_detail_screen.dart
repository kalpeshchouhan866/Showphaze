import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/logistics_quotes_model.dart';
import 'package:showphaze/ui/admin/logistics_quotes/controller/logistics_quotes_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class LogisticsQuotesDetailScreen extends StatefulWidget {
  const LogisticsQuotesDetailScreen({super.key});

  @override
  State<LogisticsQuotesDetailScreen> createState() =>
      _LogisticsQuotesDetailScreenState();
}

class _LogisticsQuotesDetailScreenState
    extends State<LogisticsQuotesDetailScreen> {
  Map<String, dynamic> arguments = Get.arguments;
  final logisticsController = Get.put(LogisticsQuotesController());

  @override
  void initState() {
    logisticsController.logisticsQuotesModel.value = LogisticsQuotesModel();
    logisticsController.logisticsQuotesModel.value =
        arguments['logisticsQuotes'] as LogisticsQuotesModel;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: CustomBackgroundContainer(
        child: Obx(
          () => SingleChildScrollView(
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
                      text: "Requested Quote",
                      textColor: whiteColor,
                    ),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  // Padding(
                  //   padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  //   child: Row(
                  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //     children: [
                  //       Column(
                  //         crossAxisAlignment: CrossAxisAlignment.start,
                  //         children: [
                  //           CustomText(
                  //             text: logisticsController.logisticsQuotesModel.value. ?? "",
                  //             textAlign: TextAlign.center,
                  //             textColor: whiteColor,
                  //             fontWeight: FontWeight.w300,
                  //             textSize: 12,
                  //             maxlines: 1,
                  //           ),
                  //           // Added on
                  //           CustomText(
                  //             text:
                  //                 "Added on: ${CustomWidgets.formattedStringDateTimeWithFormatIOS(
                  //               positions.createdAt ?? "",
                  //               "E MM/dd/yyyy",
                  //             )}",
                  //             textAlign: TextAlign.center,
                  //             textColor: whiteColor,
                  //             fontWeight: FontWeight.w300,
                  //             textSize: 11,
                  //             maxlines: 1,
                  //           ),
                  //         ],
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  SizedBox(
                    height: 2.h,
                  ),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(5)),
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CustomText(
                          text: "Contact Information",
                          textSize: 12,
                          textColor: whiteColor,
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: customTitleWidget(
                                  title: "First Name: ",
                                  value: logisticsController
                                          .logisticsQuotesModel
                                          .value
                                          .contactInformation
                                          ?.firstName ??
                                      ""),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: customTitleWidget(
                                  title: "Last Name: ",
                                  value: logisticsController
                                          .logisticsQuotesModel
                                          .value
                                          .contactInformation
                                          ?.lastName ??
                                      ""),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        customTitleWidget(
                            title: "Company Name: ",
                            value: logisticsController.logisticsQuotesModel
                                    .value.contactInformation?.companyName ??
                                ""),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: customTitleWidget(
                                  title: "E-Mail: ",
                                  value: logisticsController
                                          .logisticsQuotesModel
                                          .value
                                          .contactInformation
                                          ?.email ??
                                      ""),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: customTitleWidget(
                                  title: "Phone: ",
                                  value: CustomWidgets.formatMobileNumber(
                                          logisticsController
                                              .logisticsQuotesModel
                                              .value
                                              .contactInformation
                                              ?.mobile) ??
                                      ""),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        customTitleWidget(
                            title: "Message: ",
                            value: logisticsController.logisticsQuotesModel
                                    .value.contactInformation?.message ??
                                ""),
                        const Divider(
                          color: pinkColor,
                          // height: 20,
                        ),
                        const CustomText(
                          text: "Origin",
                          textSize: 12,
                          textColor: whiteColor,
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: customTitleWidget(
                                  title: "Pick-up Date: ",
                                  value: CustomWidgets.formattedStringDates(
                                      logisticsController.logisticsQuotesModel
                                              .value.origin?.pickUpDate ??
                                          "")),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: customTitleWidget(
                                  title: "Pick-up Time: ",
                                  value: CustomWidgets.formattedStringTime(
                                          logisticsController
                                                  .logisticsQuotesModel
                                                  .value
                                                  .origin
                                                  ?.pickUpTime ??
                                              "") ??
                                      ""),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        customTitleWidget(
                            title: "Pick-up Location: ",
                            value: logisticsController.logisticsQuotesModel
                                    .value.origin?.pickUpLocation ??
                                ""),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        const CustomText(
                          text: "Destination",
                          textSize: 12,
                          textColor: whiteColor,
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: customTitleWidget(
                                  title: "Pick-up Date: ",
                                  value: CustomWidgets.formattedStringDates(
                                      logisticsController.logisticsQuotesModel
                                              .value.destination?.pickUpDate ??
                                          "")),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: customTitleWidget(
                                  title: "Pick-up Time: ",
                                  value: CustomWidgets.formattedStringTime(
                                          logisticsController
                                                  .logisticsQuotesModel
                                                  .value
                                                  .destination
                                                  ?.pickUpTime ??
                                              "") ??
                                      ""),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        customTitleWidget(
                            title: "Pick-up Location: ",
                            value: logisticsController.logisticsQuotesModel
                                    .value.destination?.pickUpLocation ??
                                ""),
                        Divider(
                          color: pinkColor,
                          height: 2.h,
                        ),
                        const CustomText(
                          text: "Shipment Information",
                          textSize: 12,
                          textColor: whiteColor,
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: customTitleWidget(
                                  title: "Number Of Pieces: ",
                                  value: logisticsController
                                          .logisticsQuotesModel
                                          .value
                                          .shipmentInformation
                                          ?.numberOfPieces
                                          .toString() ??
                                      ""),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: customTitleWidget(
                                  title: "Total Shipment Weight: ",
                                  value:
                                      "${logisticsController.logisticsQuotesModel.value.shipmentInformation?.totalShipmentWeight} lbs"),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        customTitleWidget(
                            title: "Dimentions (in inch): ",
                            value:
                                "${logisticsController.logisticsQuotesModel.value.shipmentInformation?.dimensions?.length} * ${logisticsController.logisticsQuotesModel.value.shipmentInformation?.dimensions?.breadth} * ${logisticsController.logisticsQuotesModel.value.shipmentInformation?.dimensions?.height}"),
                        SizedBox(
                          height: 1.h,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: customTitleWidget(
                                  title: "Commodity: ",
                                  value: logisticsController
                                          .logisticsQuotesModel
                                          .value
                                          .shipmentInformation
                                          ?.commodity ??
                                      ""),
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: customTitleWidget(
                                  title: "Packaging Type: ",
                                  value:
                                      "${logisticsController.logisticsQuotesModel.value.shipmentInformation?.packingType}"),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        customTitleWidget(
                            title: "Notes: ",
                            value: logisticsController.logisticsQuotesModel
                                    .value.shipmentInformation?.notes ??
                                ""),
                        if (logisticsController
                                .logisticsQuotesModel.value.requestQuoteReply ==
                            null)
                          SizedBox(
                            height: 2.h,
                          ),
                        logisticsController.logisticsQuotesModel.value
                                    .requestQuoteReply !=
                                null
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Divider(
                                    color: pinkColor,
                                    height: 2.h,
                                  ),
                                  const CustomText(
                                    text: "Reply",
                                    textSize: 12,
                                    textColor: whiteColor,
                                  ),
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: customTitleWidget(
                                            title: "Name: ",
                                            value: logisticsController
                                                    .logisticsQuotesModel
                                                    .value
                                                    .requestQuoteReply
                                                    ?.name ??
                                                ""),
                                      ),
                                      SizedBox(width: 2.w),
                                      Expanded(
                                        child: customTitleWidget(
                                            title: "Email: ",
                                            value: logisticsController
                                                    .logisticsQuotesModel
                                                    .value
                                                    .requestQuoteReply
                                                    ?.toEmail ??
                                                ""),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 1.h,
                                  ),
                                  customTitleWidget(
                                      title: "Message: ",
                                      value: logisticsController
                                              .logisticsQuotesModel
                                              .value
                                              .requestQuoteReply
                                              ?.content ??
                                          ""),
                                ],
                              )
                            : CustomButton(
                                onTap: () {
                                  final TextEditingController
                                      messageController =
                                      TextEditingController();
                                  final TextEditingController
                                      toEmailController = TextEditingController(
                                          text: logisticsController
                                                  .logisticsQuotesModel
                                                  .value
                                                  .contactInformation
                                                  ?.email ??
                                              "");
                                  final TextEditingController
                                      fromEmailController =
                                      TextEditingController(
                                          text: "no-reply@showphaze.com");
                                  showDialog(
                                      context: Get.context!,
                                      builder: (context) {
                                        return Dialog(
                                          insetPadding:
                                              const EdgeInsets.all(12),
                                          child: Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: blackColor,
                                              border:
                                                  Border.all(color: pinkColor),
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const CustomText(
                                                  text: "Send Message",
                                                  textColor: whiteColor,
                                                  textSize: 14,
                                                ),
                                                SizedBox(
                                                  height: 2.h,
                                                ),
                                                CustomTextField(
                                                  enabled: false,
                                                  controller: toEmailController,
                                                  heading: "To:",
                                                  hintText: "Type here",
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                CustomTextField(
                                                  enabled: false,
                                                  controller:
                                                      fromEmailController,
                                                  heading: "From:",
                                                  hintText: "Type here",
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                CustomTextField(
                                                  controller: messageController,
                                                  heading: "Message:",
                                                  maxLines: 6,
                                                  hintText: "Type here",
                                                ),
                                                SizedBox(
                                                  height: 2.h,
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: CustomStrokeBtn(
                                                        onTap: () {
                                                          Get.back();
                                                        },
                                                        title: "Cancel",
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 2.w,
                                                    ),
                                                    Expanded(
                                                      child: CustomButton(
                                                        onTap: () {
                                                          Get.back();
                                                          if (messageController
                                                              .text.isEmpty) {
                                                            CustomWidgets
                                                                .errorSnackBar(
                                                                    content:
                                                                        "Please enter a message");
                                                            return;
                                                          }
                                                          if (toEmailController
                                                              .text.isEmpty) {
                                                            CustomWidgets
                                                                .errorSnackBar(
                                                                    content:
                                                                        "Please enter a to email");
                                                            return;
                                                          }
                                                          if (fromEmailController
                                                              .text.isEmpty) {
                                                            CustomWidgets
                                                                .errorSnackBar(
                                                                    content:
                                                                        "Please enter a from email");
                                                            return;
                                                          }
                                                          final payload = {
                                                            "fromEmail":
                                                                fromEmailController
                                                                    .text,
                                                            "toEmail":
                                                                toEmailController
                                                                    .text,
                                                            "name":
                                                                "${logisticsController.logisticsQuotesModel.value.contactInformation?.firstName} ${logisticsController.logisticsQuotesModel.value.contactInformation?.lastName}",
                                                            "content":
                                                                messageController
                                                                    .text,
                                                          };
                                                          logisticsController
                                                              .hitSendQuoteRequestApi(
                                                                  quoteId:
                                                                      logisticsController
                                                                          .logisticsQuotesModel
                                                                          .value
                                                                          .id!,
                                                                  payload:
                                                                      payload);
                                                        },
                                                        color: pinkColor,
                                                        title: "Send",
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      });
                                },
                                color: pinkColor,
                                title: "Send Message"),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 3.h,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget customTitleWidget({required String title, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: title,
          textColor: pinkColor,
          textSize: 10,
        ),
        CustomText(
          text: value,
          textColor: whiteColor,
          textSize: 11,
        ),
      ],
    );
  }
}
