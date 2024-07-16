import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';
import '../../../../widgets/colors.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/custom_storke_btn.dart';
import '../../../../widgets/custom_text_field.dart';

class ClientEventDetailScreen extends StatefulWidget {
  const ClientEventDetailScreen({super.key});

  @override
  State<ClientEventDetailScreen> createState() =>
      _ClientEventDetailScreenState();
}

class _ClientEventDetailScreenState extends State<ClientEventDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  final submittedEventsController = Get.put(SubmittedEventsController());

  @override
  void initState() {
    tabController = TabController(length: 4, vsync: this);
    tabController.addListener(() {
      final String sId = Get.arguments as String;
      submittedEventsController.hitGetActionRequiredDetailApi(sId);
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 2.h,
              ),
              Obx(() {
                NewRequestDetailModel model =
                    submittedEventsController.newRequestDetailModel.value;

                final sessionsEstimate =
                    model.eventData?.sessionsEstimate ?? [];

                double totalEstimate = sessionsEstimate.fold(0.0,
                        (sum, session) => sum + (session.estimateSession ?? 0.0));
                num vatPercentage = model.eventData?.tax?.taxValue ?? 0.0;
                double vatAmount = (totalEstimate * vatPercentage) / 100;
                double grandTotal = totalEstimate + vatAmount;
                return submittedEventsController.isLoading.value
                    ? CustomWidgets.showScreenLoader()
                    : Expanded(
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
                                fontSize: isTab() ? 8.sp : 8.5.sp,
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
                              Tab(
                                text: 'Event Detail',
                              ),
                              Tab(
                                text: 'Approved \nEstimate',
                              ),
                              Tab(
                                text: 'Sessions',
                              ),
                              Tab(
                                text: 'Event logs',
                              ),
                            ]),
                      ),
                      SizedBox(
                        height: 2.h,
                      ),
                      Expanded(
                          child: TabBarView(
                              physics: const NeverScrollableScrollPhysics(),
                              controller: tabController,
                              children: [
                                SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: "Event Information",
                                        textColor: whiteColor,
                                        textSize: 15,
                                      ),
                                      SizedBox(
                                        height: 0.5.h,
                                      ),
                                      Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                            border: Border.all(color: pinkColor),
                                            borderRadius: BorderRadius.circular(5)),
                                        padding: const EdgeInsets.all(15),
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            CustomText(
                                              text: "Event Name:",
                                              textColor: pinkColor,
                                              textSize: 11,
                                            ),
                                            CustomText(
                                              text: model
                                                  .eventData?.eventName ??
                                                  "",
                                              textColor: whiteColor,
                                              textSize: 12,
                                            ),
                                            SizedBox(
                                              height: 0.5.h,
                                            ),
                                            CustomText(
                                              text: "Venue Address: ",
                                              textColor: pinkColor,
                                              textSize: 11,
                                            ),
                                            CustomText(
                                              text: model.eventData
                                                  ?.location ??
                                                  "",
                                              textColor: whiteColor,
                                              textSize: 12,
                                            ),
                                            SizedBox(
                                              height: 0.5.h,
                                            ),
                                            Divider(
                                              color: pinkColor,
                                              height: 2.h,
                                            ),
                                            Row(
                                              children: [
                                                Expanded(
                                                    child: Row(
                                                      children: [
                                                        CustomText(
                                                          text: "Start: ",
                                                          textColor: pinkColor,
                                                          textSize: 11,
                                                        ),
                                                        CustomText(
                                                          text: CustomWidgets.formattedStringDates(model.eventData
                                                              ?.eventStart ??
                                                              ""),
                                                          textColor: whiteColor,
                                                          textSize: 12,
                                                        ),
                                                      ],
                                                    )),
                                                Expanded(
                                                    child: Row(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                      children: [
                                                        CustomText(
                                                          text: "Ends: ",
                                                          textColor: pinkColor,
                                                          textSize: 11,
                                                        ),
                                                        CustomText(
                                                          text: CustomWidgets.formattedStringDates(model.eventData
                                                              ?.eventEnd ??
                                                              ""),
                                                          textColor: whiteColor,
                                                          textSize: 12,
                                                        ),
                                                      ],
                                                    ))
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1.h,
                                      ),
                                      CustomText(
                                        text: "Contact Information",
                                        textColor: whiteColor,
                                        textSize: 15,
                                      ),
                                      SizedBox(
                                        height: 0.5.h,
                                      ),
                                      Container(
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                              border: Border.all(color: pinkColor),
                                              borderRadius: BorderRadius.circular(5)),
                                          padding: const EdgeInsets.all(15),
                                          child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                CustomText(
                                                  text: "First Name:",
                                                  textColor: pinkColor,
                                                  textSize: 11,
                                                ),
                                                CustomText(
                                                  text: model.contactInformationData
                                                      ?.firstName ??
                                                      "N/A",
                                                  textColor: whiteColor,
                                                  textSize: 12,
                                                ),
                                                SizedBox(
                                                  height: 0.5.h,
                                                ),
                                                CustomText(
                                                  text: "Last Name:",
                                                  textColor: pinkColor,
                                                  textSize: 11,
                                                ),
                                                CustomText(
                                                  text: model.contactInformationData
                                                      ?.lastName ??
                                                      "N/A",
                                                  textColor: whiteColor,
                                                  textSize: 12,
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                        child: Row(
                                                          children: [
                                                            CustomText(
                                                              text: "Start: ",
                                                              textColor: pinkColor,
                                                              textSize: 11,
                                                            ),
                                                            CustomText(
                                                              text: CustomWidgets.formattedStringDates(model.eventData
                                                                  ?.eventStart ??
                                                                  ""),
                                                              textColor: whiteColor,
                                                              textSize: 12,
                                                            ),
                                                          ],
                                                        )),
                                                    Expanded(
                                                        child: Row(
                                                          mainAxisAlignment:
                                                          MainAxisAlignment.start,
                                                          children: [
                                                            CustomText(
                                                              text: "Ends: ",
                                                              textColor: pinkColor,
                                                              textSize: 11,
                                                            ),
                                                            CustomText(
                                                              text: CustomWidgets.formattedStringDates(model.eventData
                                                                  ?.eventEnd ??
                                                                  ""),
                                                              textColor: whiteColor,
                                                              textSize: 12,
                                                            ),
                                                          ],
                                                        ))
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                CustomText(
                                                  text: "Company Name: ",
                                                  textColor: pinkColor,
                                                  textSize: 11,
                                                ),
                                                CustomText(
                                                  text:model.contactInformationData
                                                      ?.company ??
                                                      "N/A",
                                                  textColor: whiteColor,
                                                  textSize: 12,
                                                ),
                                              ])),
                                      SizedBox(
                                        height: 1.h,
                                      ),
                                    ],
                                  ),
                                ),
                                SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: "Event Information",
                                        textColor: whiteColor,
                                        textSize: 15,
                                      ),
                                      SizedBox(
                                        height: 0.5.h,
                                      ),
                                      Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                            border: Border.all(color: pinkColor),
                                            borderRadius: BorderRadius.circular(5)),
                                        padding: const EdgeInsets.all(15),
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            CustomText(
                                              text: "Event Name:",
                                              textColor: pinkColor,
                                              textSize: 11,
                                            ),
                                            CustomText(
                                              text: model
                                                  .eventData?.eventName ??
                                                  "",
                                              textColor: whiteColor,
                                              textSize: 12,
                                            ),
                                            SizedBox(
                                              height: 0.5.h,
                                            ),
                                            CustomText(
                                              text: "Venue Address: ",
                                              textColor: pinkColor,
                                              textSize: 11,
                                            ),
                                            CustomText(
                                              text:model
                                                  .eventData?.location ??
                                                  "",
                                              textColor: whiteColor,
                                              textSize: 12,
                                            ),
                                            SizedBox(
                                              height: 0.5.h,
                                            ),
                                            Divider(
                                              color: pinkColor,
                                              height: 2.h,
                                            ),
                                            Row(
                                              children: [
                                                Expanded(
                                                    child: Row(
                                                      children: [
                                                        CustomText(
                                                          text: "Start: ",
                                                          textColor: pinkColor,
                                                          textSize: 11,
                                                        ),
                                                        CustomText(
                                                          text: CustomWidgets.formattedStringDates(model.eventData
                                                              ?.eventStart ??
                                                              ""),
                                                          textColor: whiteColor,
                                                          textSize: 12,
                                                        ),
                                                      ],
                                                    )),
                                                Expanded(
                                                    child: Row(
                                                      mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                      children: [
                                                        CustomText(
                                                          text: "Ends: ",
                                                          textColor: pinkColor,
                                                          textSize: 11,
                                                        ),
                                                        CustomText(
                                                          text: CustomWidgets.formattedStringDates(model.eventData
                                                              ?.eventEnd ??
                                                              ""),
                                                          textColor: whiteColor,
                                                          textSize: 12,
                                                        ),
                                                      ],
                                                    ))
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 1.h,
                                      ),
                                      CustomText(
                                        text: "Contact Information",
                                        textColor: whiteColor,
                                        textSize: 15,
                                      ),
                                      SizedBox(
                                        height: 0.5.h,
                                      ),
                                      Container(
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                              border: Border.all(color: pinkColor),
                                              borderRadius: BorderRadius.circular(5)),
                                          padding: const EdgeInsets.all(15),
                                          child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                CustomText(
                                                  text: "First Name:",
                                                  textColor: pinkColor,
                                                  textSize: 11,
                                                ),
                                                CustomText(
                                                  text: model.contactInformationData
                                                      ?.firstName ??
                                                      "N/A",
                                                  textColor: whiteColor,
                                                  textSize: 12,
                                                ),
                                                SizedBox(
                                                  height: 0.5.h,
                                                ),
                                                CustomText(
                                                  text: "Last Name:",
                                                  textColor: pinkColor,
                                                  textSize: 11,
                                                ),
                                                CustomText(
                                                  text: model.contactInformationData
                                                      ?.lastName ??
                                                      "N/A",
                                                  textColor: whiteColor,
                                                  textSize: 12,
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                        child: Row(
                                                          children: [
                                                            CustomText(
                                                              text: "Start: ",
                                                              textColor: pinkColor,
                                                              textSize: 11,
                                                            ),
                                                            CustomText(
                                                              text: CustomWidgets.formattedStringDates(model.eventData
                                                                  ?.eventStart ??
                                                                  ""),
                                                              textColor: whiteColor,
                                                              textSize: 12,
                                                            ),
                                                          ],
                                                        )),
                                                    Expanded(
                                                        child: Row(
                                                          mainAxisAlignment:
                                                          MainAxisAlignment.start,
                                                          children: [
                                                            CustomText(
                                                              text: "Ends: ",
                                                              textColor: pinkColor,
                                                              textSize: 11,
                                                            ),
                                                            CustomText(
                                                              text: CustomWidgets.formattedStringDates(model.eventData
                                                                  ?.eventEnd ??
                                                                  ""),
                                                              textColor: whiteColor,
                                                              textSize: 12,
                                                            ),
                                                          ],
                                                        ))
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                CustomText(
                                                  text: "Company Name: ",
                                                  textColor: pinkColor,
                                                  textSize: 11,
                                                ),
                                                CustomText(
                                                  text:model.contactInformationData
                                                      ?.company ??
                                                      "N/A",
                                                  textColor: whiteColor,
                                                  textSize: 12,
                                                ),
                                              ])),
                                      SizedBox(
                                        height: 1.h,
                                      ),
                                      CustomText(
                                        text: "Sessions",
                                        textColor: whiteColor,
                                        textSize: 15,
                                      ),
                                      SizedBox(
                                        height: 0.5.h,
                                      ),
                                      ListView.builder(
                                          shrinkWrap: true,
                                          physics: const NeverScrollableScrollPhysics(),
                                          itemCount: 3,
                                          itemBuilder: (context, index) {
                                            return InkWell(
                                              onTap: () {
                                                // Get.toNamed(Routes.clientSessionInfoScreen);
                                              },
                                              child: Container(
                                                width: double.infinity,
                                                padding: const EdgeInsets.all(15),
                                                margin: const EdgeInsets.only(bottom: 5),
                                                decoration: BoxDecoration(
                                                    border:
                                                    Border.all(color: pinkColor),
                                                    borderRadius:
                                                    BorderRadius.circular(5)),
                                                child: Column(
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        CustomText(
                                                          text: "Meeting Room 1",
                                                          textColor: whiteColor,
                                                          textSize: 13,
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
                                                          text: "12 Positions",
                                                          textColor: pinkColor,
                                                          fontWeight: FontWeight.w300,
                                                          textSize: 12,
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: 1.h,
                                                    ),
                                                    CustomText(
                                                      text:
                                                      "Start from 12 Jan, 2023 - Ends at 15 Jan, 2023",
                                                      textColor: whiteColor,
                                                      fontWeight: FontWeight.w300,
                                                      textSize: 10,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          }),
                                      SizedBox(
                                        height: 1.h,
                                      ),
                                      Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(10),
                                          margin: const EdgeInsets.only(bottom: 15),
                                          decoration: BoxDecoration(
                                              color: whiteColor.withAlpha(30),
                                              borderRadius: BorderRadius.circular(5)),
                                          child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: CustomText(
                                                        text: "Half day hours:",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text: "4 Hours",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: CustomText(
                                                        text: "Full day hours:",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text: "4 Hours",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: CustomText(
                                                        text:
                                                        "Overtime hours (after full day):",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text: "4 Hours",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: CustomText(
                                                        text: "Double time hours:",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text: "4 Hours",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ])),
                                      Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(10),
                                          margin: const EdgeInsets.only(bottom: 15),
                                          decoration: BoxDecoration(
                                              color: whiteColor.withAlpha(30),
                                              borderRadius: BorderRadius.circular(5)),
                                          child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: CustomText(
                                                        text:
                                                        "Meeting Room 1 (sub total):",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text: "+ \$20,000.00",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: CustomText(
                                                        text:
                                                        "Meeting Room 2 (sub total):",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text: "+ \$20,000.00",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: CustomText(
                                                        text:
                                                        "Meeting Room 3 (sub total):",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text: "+ \$20,000.00",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                Align(
                                                  alignment: Alignment.centerRight,
                                                  child: SizedBox(
                                                      width: 30.w, child: const Divider()),
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: CustomText(
                                                        text: "Total:",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text: "+ \$60,000.00",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: CustomText(
                                                        text: "VAT (tax):",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text: "+ 10%(\$ 600.00)",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 10,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      flex: 2,
                                                      child: CustomText(
                                                        text: "Grand Total:",
                                                        textColor: whiteColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 15,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 1.w,
                                                    ),
                                                    Expanded(
                                                      child: CustomText(
                                                        text: "\$60,600.00",
                                                        textColor: pinkColor,
                                                        textAlign: TextAlign.end,
                                                        textSize: 15,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ])),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomText(
                                      text: "Sessions",
                                      textColor: whiteColor,
                                      textSize: 15,
                                    ),
                                    SizedBox(
                                      height: 0.5.h,
                                    ),
                                    Expanded(
                                      child: ListView.builder(
                                          shrinkWrap: true,
                                          physics: const NeverScrollableScrollPhysics(),
                                          itemCount: 3,
                                          itemBuilder: (context, index) {
                                            return InkWell(
                                              onTap: () {
                                                Get.toNamed(
                                                    Routes.clientSessionInfoScreen);
                                              },
                                              child: Container(
                                                width: double.infinity,
                                                padding: const EdgeInsets.all(5),
                                                margin: const EdgeInsets.only(bottom: 15),
                                                decoration: BoxDecoration(
                                                    border:
                                                    Border.all(color: pinkColor),
                                                    borderRadius:
                                                    BorderRadius.circular(5)),
                                                child: Column(
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        CustomText(
                                                          text: "Meeting Room 1",
                                                          textColor: whiteColor,
                                                          textSize: 13,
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
                                                          text: "12 Positions",
                                                          textColor: pinkColor,
                                                          fontWeight: FontWeight.w300,
                                                          textSize: 12,
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: 1.h,
                                                    ),
                                                    CustomText(
                                                      text:
                                                      "Start from 12 Jan, 2023 - Ends at 15 Jan, 2023",
                                                      textColor: whiteColor,
                                                      fontWeight: FontWeight.w300,
                                                      textSize: 10,
                                                    ),
                                                    SizedBox(
                                                      height: 0.5.h,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          }),
                                    ),
                                  ],
                                ),
                                Expanded(
                                  child: ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: 4,
                                      itemBuilder: (context, index) {
                                        return InkWell(
                                          onTap: () {},
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 5, vertical: 5),
                                            margin: const EdgeInsets.only(bottom: 10),
                                            decoration: BoxDecoration(
                                                color: index.isEven
                                                    ? whiteColor.withAlpha(30)
                                                    : Colors.transparent,
                                                border: Border.all(
                                                    color: whiteColor.withAlpha(30),
                                                    width: 1.5),
                                                borderRadius:
                                                BorderRadius.circular(5)),
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [
                                                CustomText(
                                                  text: 'Log Title Here',
                                                  textColor: whiteColor,
                                                  fontWeight: FontWeight.w300,
                                                  textSize: 10,
                                                ),
                                                CustomText(
                                                  text:
                                                  "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Phasellus sed libero sit amet urna hendrerit sollicitudin.",
                                                  textColor: whiteColor,
                                                  fontWeight: FontWeight.w300,
                                                  textSize: 9,
                                                ),
                                                SizedBox(
                                                  height: 1.h,
                                                ),
                                                Row(
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                                  children: [
                                                    CustomText(
                                                      text: 'Muhammad Asad:  ',
                                                      textColor: greenColor,
                                                      fontWeight: FontWeight.w300,
                                                      textSize: 9,
                                                    ),
                                                    SizedBox(
                                                      width: 9.w,
                                                    ),
                                                    Row(
                                                      children: [
                                                        CustomText(
                                                          text: 'Activity Time::  ',
                                                          textColor: whiteColor
                                                              .withAlpha(90),
                                                          fontWeight: FontWeight.w300,
                                                          textSize: 9,
                                                        ),
                                                        CustomText(
                                                          text:
                                                          '10:12 am jan 20, 2024',
                                                          textAlign: TextAlign.end,
                                                          textColor: whiteColor,
                                                          fontWeight: FontWeight.w300,
                                                          textSize: 9,
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                )
                                              ],
                                            ),
                                          ),
                                        );
                                      }),
                                )
                              ]))
                    ],
                  ),
                );
              })
            ],
          ),
        ),
      ),
    );
  }

  void _showDialog() {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 24.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              CustomText(
                text: "Delete",
                textColor: whiteColor,
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomText(
                text: "Are you sure you want to delete this position?",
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
                          onTap: () {}, color: redColor, title: "Delete")),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(onTap: () {}, title: "Cancel"))
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showEditDialog() {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          height: 66.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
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
                controller: TextEditingController(),
                hintText: "Type here",
                heading: "Session name",
              ),
              SizedBox(
                height: 0.5.h,
              ),
              Row(
                children: [
                  Expanded(
                      child: CustomTextField(
                          controller: TextEditingController(),
                          heading: "Session Start",
                          hintText: "Select Date",
                          suffixIcon: "assets/images/ic_calender.png")),
                  SizedBox(
                    width: 3.w,
                  ),
                  Expanded(
                      child: CustomTextField(
                          controller: TextEditingController(),
                          heading: "Session End",
                          hintText: "Select Date",
                          suffixIcon: "assets/images/ic_calender.png")),
                ],
              ),
              SizedBox(
                height: 0.5.h,
              ),
              CustomTextField(
                controller: TextEditingController(),
                heading: "Session Point Of Contact",
                hintText: "Type here",
                textInputAction: TextInputAction.next,
                maxLength: 10,
              ),
              SizedBox(
                height: 0.5.h,
              ),
              CustomTextField(
                controller: TextEditingController(),
                heading: "Contact Phone",
                hintText: "Type here",
                textInputAction: TextInputAction.next,
                maxLength: 10,
              ),
              SizedBox(
                height: 0.5.h,
              ),
              CustomTextField(
                controller: TextEditingController(),
                heading: "Session Check-In Location",
                hintText: "Type here",
                textInputAction: TextInputAction.next,
                maxLength: 10,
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
                        onTap: () {},
                        color: pinkColor,
                        title: 'Edit',
                      ),
                    ),
                    SizedBox(
                      width: 2.w,
                    ),
                    Expanded(
                        child: CustomStrokeBtn(
                      onTap: () {},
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
  }
}
