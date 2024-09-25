import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/event.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/new_request_event_model.dart';
import 'package:showphaze/routes/Routes.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../widgets/custom_dropdown.dart';
import '../../../../widgets/custom_text_field.dart';

class AdminPositionScreen extends StatefulWidget {
  const AdminPositionScreen({super.key});

  @override
  State<AdminPositionScreen> createState() => _AdminPositionScreenState();
}

class _AdminPositionScreenState extends State<AdminPositionScreen> {
  final submittedEventsController = Get.put(SubmittedEventsController());
  Map<String, dynamic> arguments = Get.arguments;
  String? startDate;
  String? endDates;
  String? id;

  @override
  void initState() {
    super.initState();
    startDate = arguments['startDate'] as String?;
    endDates = arguments['endDate'] as String?;
    id = arguments['id'] as String?;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      submittedEventsController.hitGetSessionPositions(id ?? '');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      EventData eventData =
          submittedEventsController.newRequestDetailModel.value.eventData ??
              EventData();
      SessionData sessionData = submittedEventsController
              .newRequestDetailModel.value.sessionData
              ?.where((element) => element.sId == id)
              .first ??
          SessionData();
      List<PositionsDetails> positionsDetailsList =
          submittedEventsController.newRequestPositionDetailsList;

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
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonToolBar(),
                SizedBox(
                  height: 2.h,
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: eventData.eventName ?? "",
                      textColor: whiteColor,
                    ),
                    CustomText(
                      text: "(${sessionData.sessionName})",
                      fontWeight: FontWeight.w300,
                      textColor: greenColor,
                    )
                  ],
                ),
                ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: positionsDetailsList.length,
                    itemBuilder: (context, index) {
                      PositionsDetails positionsDetails =
                          positionsDetailsList[index];
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                            border: Border.all(color: whiteColor),
                            borderRadius: BorderRadius.circular(5)),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                    child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomText(
                                      text: positionsDetails.positionName ?? "",
                                      textColor: whiteColor,
                                      textSize: 10,
                                    ),
                                    CustomText(
                                      text:
                                          "${CustomWidgets.formattedStringDates(positionsDetails.startDate ?? "")} ${CustomWidgets.formattedStringTime(positionsDetails.timeIn ?? "")} - ${CustomWidgets.formattedStringTime(positionsDetails.timeOut ?? "")}",
                                      textColor: whiteColor,
                                      textSize: 8,
                                    )
                                  ],
                                )),
                                Expanded(
                                    child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Column(
                                      children: [
                                        Row(
                                          children: [
                                            CustomText(
                                              text: "Complexity: ",
                                              textColor:
                                                  whiteColor.withAlpha(90),
                                              textSize: 8,
                                            ),
                                            CustomText(
                                              text:
                                                  positionsDetails.complexity ??
                                                      "",
                                              textColor: whiteColor,
                                              textSize: 8,
                                            )
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            CustomText(
                                              text: "Quantity: ",
                                              textColor:
                                                  whiteColor.withAlpha(90),
                                              textSize: 8,
                                            ),
                                            CustomText(
                                              text:
                                                  "${positionsDetails.quantity} Seats",
                                              textColor: whiteColor,
                                              textSize: 8,
                                            )
                                          ],
                                        ),
                                      ],
                                    ),
                                    // SizedBox(
                                    //   width: 2.w,
                                    // ),
                                    // Image(
                                    //   image: const AssetImage(
                                    //       'assets/images/ic_arrow_down.png'),
                                    //   height: 3.h,
                                    // )
                                  ],
                                )),
                              ],
                            ),
                            Column(
                              children: [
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
                                            text: "Attire: ",
                                            textColor: pinkColor,
                                            textSize: 10,
                                            fontWeight: FontWeight.w400,
                                          ),
                                          CustomText(
                                            text: positionsDetails.attire ?? "",
                                            textColor: whiteColor,
                                            textSize: 10,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              _showEditDialog();
                                            },
                                            child: Image(
                                              image: const AssetImage(
                                                  "assets/images/ic_edit_admin.png"),
                                              height: 3.h,
                                            ),
                                          ),
                                          SizedBox(
                                            width: 2.w,
                                          ),
                                          InkWell(
                                            onTap: () {
                                              _showDialog();
                                            },
                                            child: Image(
                                              image: const AssetImage(
                                                  "assets/images/ic_delete_admin.png"),
                                              height: 3.h,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                Divider(
                                  color: pinkColor,
                                  height: 2.h,
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomText(
                                      text: "Comment: ",
                                      textColor: pinkColor,
                                      textSize: 10,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    Expanded(
                                      child: CustomText(
                                        text: positionsDetails
                                                .additionalComments ??
                                            "",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 1.h,
                                ),
                                SizedBox(
                                  height: 5.h,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: CustomButton(
                                          onTap: () {
                                            Get.toNamed(
                                                Routes
                                                    .adminSendOppurtunityScreen,
                                                arguments: {
                                                  'positionId':
                                                      positionsDetails.sId,
                                                  'sessionId': id
                                                });
                                          },
                                          color: const Color(0xffFF00FF),
                                          title: 'Send Opportunity',
                                          textSize: 10,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 2.w,
                                      ),
                                      Expanded(
                                          child: CustomStrokeBtn(
                                        onTap: () {
                                          Get.toNamed(
                                              Routes.adminViewOppurtunityScreen,
                                              arguments: {
                                                'positionId':
                                                    positionsDetails.sId,
                                                'sessionId': id
                                              });
                                        },
                                        title: 'View Opportunity',
                                        textSize: 10,
                                      ))
                                    ],
                                  ),
                                )
                              ],
                            )
                          ],
                        ),
                      );
                    }),
              ],
            ),
          ),
        ),
      );
    });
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
          height: 68.h,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: pinkColor, width: 1)),
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                controller: TextEditingController(),
                hintText: "Type here to search position...",
                // borderColor: pinkColor,
                prefixIcon: "assets/images/ic_search.png",
                surfixIconColor: pinkColor,
              ),
              SizedBox(
                height: 0.5.h,
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomDropdownButton(
                      items: [],
                      onChanged: (onChanged) {},
                      selectedValue: "Select date",
                      heading: "Start Date",
                    ),
                  ),
                  SizedBox(
                    width: 3.w,
                  ),
                  Expanded(
                      child: CustomDropdownButton(
                    items: [],
                    onChanged: (value) {},
                    heading: "Complexity",
                    selectedValue: "Select Option",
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
                      child: CustomTextField(
                    onChanged: (value) {},
                    prefixIcon: "assets/images/ic_minus.png",
                    suffixIcon: "assets/images/ic_plus.png",
                    heading: "Quantity",
                    controller: TextEditingController(text: "0"),
                    textAlign: TextAlign.center,
                  )),
                  SizedBox(
                    width: 3.w,
                  ),
                  Expanded(
                      child: CustomDropdownButton(
                    items: [],
                    onChanged: (value) {},
                    heading: "Attire",
                    selectedValue: "Select Option",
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
                        // contactInfoController
                        //     .radioOption.value = 0;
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
                                decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.transparent),
                              )),
                          CustomText(
                            text: "  Launch Provided",
                            textSize: 12,
                            fontWeight: FontWeight.w300,
                            textColor: whiteColor,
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
                        // contactInfoController
                        //     .radioOption.value = 1;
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
                                decoration: const BoxDecoration(
                                    shape: BoxShape.circle, color: pinkColor),
                              )),
                          CustomText(
                            text: "  1 Hour Walkaway",
                            textSize: 12,
                            fontWeight: FontWeight.w300,
                            textColor: pinkColor,
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 2.h,
              ),
              CustomTextField(
                controller: TextEditingController(),
                heading: "Additional Comment",
                hintText: "Type here...",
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
