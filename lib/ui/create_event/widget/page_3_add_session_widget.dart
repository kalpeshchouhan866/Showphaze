import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_model_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

class Page3AddSessionWidget extends StatelessWidget {
  final PageController scrollController;
  final BuildYourEventController buildYourEventController;
  final PageController pageController;
  final Function hitSkipSessionApi;
  final Function hitAddSessionApi;
  final Function hitAddPositionApi;
  final TextEditingController sessionNameController;
  final TextEditingController sessionStartDateController;
  final TextEditingController sessionEndDateController;
  final TextEditingController sessionPointOfContact;
  final TextEditingController sessionContactPhoneController;
  final TextEditingController sessionCheckInLocation;
  final TextEditingController positionStartDateController;
  final TextEditingController additionalCommentController;
  final TextEditingController timeInController;
  final TextEditingController quantityController;
  final TextEditingController timeEndController;
  final OnboardingController onboardingController;
  final BuildContext context;
  final Function showDeleteSessionDialog;
  final Function showEditSessionDialog;
  final Function viewAllPositionsWidget;
  final Function viewAllPositionsForSessionWidget;
  final Future<void> Function(BuildContext context, bool fromDate)
      selectDateSession;
  final Future<void> Function(BuildContext context, bool fromDate) selectTime;

  final Future<void> Function(BuildContext context, bool fromDate)
      selectDatePosition;
  const Page3AddSessionWidget(
      {super.key,
      required this.scrollController,
      required this.buildYourEventController,
      required this.pageController,
      required this.sessionNameController,
      required this.sessionStartDateController,
      required this.sessionEndDateController,
      required this.sessionPointOfContact,
      required this.sessionContactPhoneController,
      required this.sessionCheckInLocation,
      required this.hitSkipSessionApi,
      required this.hitAddSessionApi,
      required this.hitAddPositionApi,
      required this.positionStartDateController,
      required this.additionalCommentController,
      required this.timeInController,
      required this.quantityController,
      required this.timeEndController,
      required this.selectDateSession,
      required this.onboardingController,
      required this.showDeleteSessionDialog,
      required this.selectTime,
      required this.selectDatePosition,
      required this.context,
      required this.showEditSessionDialog,
      required this.viewAllPositionsWidget,
      required this.viewAllPositionsForSessionWidget});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return SingleChildScrollView(
        controller: scrollController,
        child: Column(
          children: [
            buildYourEventController.sessionIndex.value == 0
                ? addSessionWidget()
                : buildYourEventController.sessionIndex.value == 1
                    ? viewAllSessionWidget()
                    : buildYourEventController.sessionIndex.value == 2
                        ? addPositionWidget()
                        : buildYourEventController.sessionIndex.value == 3
                            ? viewAllPositionsWidget()
                            : buildYourEventController.sessionIndex.value == 4
                                ? viewAllPositionsForSessionWidget()
                                : Container(),
            SizedBox(
              height: 1.h,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      onTap: () {
                        pageController.jumpToPage(1);
                      },
                      color: whiteColor,
                      title: 'Back',
                      textColor: pinkColor,
                    ),
                  ),
                  SizedBox(
                    width: 4.w,
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        hitAddSessionApi();
                        // if (buildYourEventController.sessionsList.isEmpty) {
                        //   hitAddSessionApi();
                        //   CustomWidgets.errorSnackBar(
                        //       content: "Please add session first to continue");
                        //   return;
                        // }
                        // pageController.jumpToPage(3);
                      },
                      child: SizedBox(
                        height: 5.5.h,
                        child: Container(
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(
                                  "assets/images/ic_gredient_btn.png"),
                              fit: BoxFit.fill,
                            ),
                          ),
                          child: const Center(
                            child: CustomText(
                              text: "Next",
                              textColor: whiteColor,
                              textSize: 12,
                              fontWeight: FontWeight.w400,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 1.h,
            )
          ],
        ),
      );
    });
  }

  addSessionWidget() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            children: [
              SizedBox(
                height: 0.5.h,
              ),
              const CustomText(
                text: "Sessions",
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.center,
                textColor: whiteColor,
                textSize: 14,
              ),
              SizedBox(
                height: 1.5.h,
              ),
              Row(
                children: [
                  buildYourEventController.sessionsList.isEmpty
                      ? Container()
                      : Expanded(
                          child: CustomButton(
                          onTap: () async {
                            await buildYourEventController.hitGetSessionsApi();
                            buildYourEventController.sessionIndex.value = 1;
                          },
                          color: pinkColor,
                          textSize: 10,
                          title: 'View All Sessions',
                        )),
                  SizedBox(
                    width:
                        buildYourEventController.sessionsList.isEmpty ? 0 : 3.w,
                  ),
                  Expanded(
                      child: CustomStrokeBtn(
                    onTap: () {
                      hitSkipSessionApi();
                    },
                    textSize: 10,
                    title: 'Skip Sessions',
                  ))
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              CustomTextField(
                controller: sessionNameController,
                heading: "Session name",
                hintText: "Type here...",
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(
                height: 1.h,
              ),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        selectDateSession(context, true);
                      },
                      child: CustomTextField(
                        heading: "Session Start  ",
                        controller: sessionStartDateController,
                        hintText: "Type here...",
                        suffixIcon: 'assets/images/ic_calender.png',
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        enabled: false,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 1.5.h,
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        selectDateSession(context, false);
                      },
                      child: CustomTextField(
                        heading: "Session End ",
                        controller: sessionEndDateController,
                        hintText: "Type here...",
                        suffixIcon: 'assets/images/ic_calender.png',
                        textInputType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        enabled: false,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: sessionPointOfContact,
                heading: "Session Point Of Contact",
                hintText: "Type here...",
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
                maxLines: 1,
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: sessionContactPhoneController,
                heading: "Contact Phone",
                hintText: "Optional",
                textInputType: TextInputType.number,
                textInputAction: TextInputAction.next,
                maxLength: 12,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  PhoneNumberFormatter(),
                ],
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: sessionCheckInLocation,
                heading: "Meeting Location",
                hintText: "Type here...",
                textInputType: TextInputType.text,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(
                height: 2.h,
              ),
              // SizedBox(
              //   width: 50.w,
              //   child: Center(
              //     child: CustomButton(
              //       onTap: () {
              //         hitAddSessionApi();
              //       },
              //       color: pinkColor,
              //       title: 'Continue',
              //       textColor: whiteColor,
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
        SizedBox(
          height: 4.h,
        ),
        SizedBox(
          height: 1.h,
        )
      ],
    );
  }

  viewAllSessionWidget() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 0.5.h,
              ),
              Stack(
                children: [
                  const Center(
                    child: CustomText(
                      text: "Sessions",
                      fontWeight: FontWeight.w400,
                      textAlign: TextAlign.center,
                      textColor: whiteColor,
                      textSize: 14,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      buildYourEventController.sessionIndex.value = 0;
                    },
                    child: Image(
                      image: const AssetImage("assets/images/ic_back.png"),
                      height: 4.h,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              SizedBox(
                height: 52.h,
                child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: buildYourEventController.sessionsList.length,
                    itemBuilder: (context, index) {
                      SessionInfoModel model =
                          buildYourEventController.sessionsList[index];
                      int positionCount = 0;

                      for (SessionPosition position in model.position ?? []) {
                        positionCount += (position.positionData ?? []).length;
                      }

                      return InkWell(
                        onTap: () {
                          buildYourEventController.sessionInfoModel.value =
                              model;
                          buildYourEventController.positionDataList.clear();
                          for (SessionPosition position
                              in model.position ?? []) {
                            buildYourEventController.positionDataList
                                .addAll(position.positionData ?? []);
                          }
                          buildYourEventController.sessionIndex.value = 4;
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(15),
                          margin: const EdgeInsets.only(bottom: 15),
                          decoration: BoxDecoration(
                              border: Border.all(color: pinkColor),
                              borderRadius: BorderRadius.circular(5)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Flexible(
                                    child: CustomText(
                                      text: model.sessionName ?? "",
                                      textColor: whiteColor,
                                      textSize: 13,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Image(
                                      image: const AssetImage(
                                          "assets/images/ic_star.png"),
                                      height: 2.h,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 2.w,
                                  ),
                                  CustomText(
                                    text: "$positionCount Positions",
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
                                    "Start from ${model.sessionStart ?? ""} - Ends at ${model.sessionEnd ?? ""}",
                                textColor: whiteColor,
                                fontWeight: FontWeight.w300,
                                textSize: 10,
                              ),
                              SizedBox(
                                height: 1.5.h,
                              ),
                              Row(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      showEditSessionDialog(model);
                                    },
                                    child: Image(
                                      image: const AssetImage(
                                          "assets/images/ic_edit_admin.png"),
                                      height: 4.25.h,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 4.w,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      showDeleteSessionDialog(model, index);
                                    },
                                    child: Image(
                                      image: const AssetImage(
                                          "assets/images/ic_delete_admin.png"),
                                      height: 4.2.h,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
              ),
              SizedBox(
                height: 1.5.h,
              ),
              Center(
                child: SizedBox(
                  width: 50.w,
                  child: CustomButton(
                    onTap: () {
                      buildYourEventController.sessionIndex.value = 0;
                      sessionNameController.text = "";
                      sessionStartDateController.text = "";
                      sessionEndDateController.text = "";
                      sessionPointOfContact.text = "";
                      sessionContactPhoneController.text = "";
                      sessionCheckInLocation.text = "";
                    },
                    color: pinkColor,
                    title: 'Add New Session',
                    textColor: whiteColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 4.h,
        ),
      ],
    );
  }

  addPositionWidget() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              border: Border.all(color: const Color(0xffD175B6)),
              borderRadius: BorderRadius.circular(5)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 0.5.h,
              ),
              Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 50),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Center(
                          child: CustomText(
                            text: "Sessions",
                            fontWeight: FontWeight.w400,
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            textSize: 14,
                          ),
                        ),
                        Container(
                          color: pinkColor,
                          height: 3.h,
                          width: 2,
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        Flexible(
                          child: Column(
                            children: [
                              CustomText(
                                text: buildYourEventController
                                        .sessionInfoModel.value.sessionName ??
                                    "",
                                fontWeight: FontWeight.w300,
                                textAlign: TextAlign.center,
                                textColor: whiteColor,
                                textSize: 11,
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      buildYourEventController.sessionIndex.value = 1;
                    },
                    child: Image(
                      image: const AssetImage("assets/images/ic_back.png"),
                      height: 4.h,
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 1.5.h,
              ),
              SizedBox(
                width: double.infinity,
                child: CustomSearchableDropdown(
                  items: onboardingController.positionsList,
                  onChanged: (value) {
                    buildYourEventController.selectedPositions.value = value;
                  },
                ),
              ),
              SizedBox(
                height: 0.5.h,
              ),
              InkWell(
                onTap: () {
                  selectDatePosition(context, true);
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
                      selectTime(context, true);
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
                      selectTime(context, false);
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
                      buildYourEventController.complexity.value = value ?? "";
                    },
                    heading: "Complexity",
                    selectedValue: buildYourEventController.complexity.value,
                  )),
                ],
              ),
              SizedBox(
                height: 0.5.h,
              ),
              const CustomText(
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
                            text: "  Meal Provided",
                            textSize: 12,
                            fontWeight: FontWeight.w300,
                            textColor:
                                buildYourEventController.radioOption.value == 0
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
                            textColor:
                                buildYourEventController.radioOption.value == 1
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
                suggestion: 'Select Attire',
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
              SizedBox(
                height: 5.h,
                child: Row(
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          const Image(
                            image: AssetImage("assets/images/bg_build_btn.png"),
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.fill,
                          ),
                          Positioned.fill(
                            child: Center(
                              child: InkWell(
                                onTap: () {
                                  hitAddPositionApi();
                                },
                                child: const CustomText(
                                  text: "Add Position",
                                  textColor: whiteColor,
                                  textSize: 12,
                                  fontWeight: FontWeight.w400,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 3.w,
                    ),
                    Expanded(
                      child: CustomStrokeBtn(
                        onTap: () {
                          buildYourEventController.sessionIndex.value = 3;
                        },
                        title: 'View All Positions',
                        textSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 1.5.h,
              ),
              // Center(
              //   child: SizedBox(
              //     width: 50.w,
              //     height: 5.h,
              //     child: CustomButton(
              //       onTap: () async {
              //         await buildYourEventController
              //             .hitGetSessionsApi();
              //         buildYourEventController
              //             .sessionIndex.value = 1;
              //       },
              //       color: pinkColor,
              //       title: 'Continue',
              //     ),
              //   ),
              // )
            ],
          ),
        ),
        SizedBox(
          height: 3.h,
        ),
      ],
    );
  }
}
