import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/utils/get_state_short_name.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

void showCreateEventPreviewDialog(
  TextEditingController sessionNameEditController,
  TextEditingController sessionStartDateEditController,
  TextEditingController sessionEndDateEditController,
  TextEditingController sessionPointOfContactEditController,
  TextEditingController poNumberController,
  TextEditingController sessionContactPhoneEditController,
  TextEditingController sessionCheckInLocationEditController,
  TextEditingController startDateController,
  TextEditingController endDateController,
  TextEditingController address1EditController,
  TextEditingController address2EditController,
  TextEditingController cityEditController,
  TextEditingController stateEditController,
  TextEditingController zipCodeEditController,
  PageController pageController,
  dynamic eventInfo,
  dynamic contactInfo,
  dynamic sessionInfo,
) {
  final buildYourEventController = Get.put(BuildYourEventController());
  showDialog(
    context: Get.context!,
    builder: (_) => StatefulBuilder(builder: (context, setState) {
      DateTime selectedDate = sessionInfo?.sessionStart != null
          ? DateTime.parse(sessionInfo?.sessionStart ?? '')
          : DateTime.now();
      DateTime endDate = sessionInfo?.sessionEnd != null
          ? DateTime.parse(sessionInfo?.sessionEnd ?? '')
          : DateTime.now();

      Future<void> selectDateEditSession(
          BuildContext context, bool fromDate) async {
        final DateTime? picked = await showDatePicker(
            context: context,
            initialDate: selectedDate,
            firstDate: selectedDate,
            lastDate: endDate);
        if (picked != null && picked != selectedDateEditSession) {
          setState(() {
            selectedDateEditSession = picked;
            if (fromDate) {
              sessionStartDateEditController.text =
                  CustomWidgets.formattedStringDateYy(
                      selectedDateEditSession.toIso8601String());
            } else {
              sessionEndDateEditController.text =
                  CustomWidgets.formattedStringDateYy(
                      selectedDateEditSession.toIso8601String());
            }
          });
        }
      }

      void showEditSessionDialog(SessionInfoModel model) {
        sessionNameEditController.text =
            model.sessionName ?? sessionInfo?.sessionName ?? "";
        sessionStartDateEditController.text =
            CustomWidgets.formattedStringDateYy(
                model.sessionStart ?? sessionInfo?.sessionStart ?? "");
        sessionEndDateEditController.text = CustomWidgets.formattedStringDateYy(
            model.sessionEnd ?? sessionInfo?.sessionEnd ?? "");
        sessionPointOfContactEditController.text =
            model.sessionContactPoint ?? sessionInfo?.sessionContactPoint ?? "";
        sessionContactPhoneEditController.text =
            model.mobile ?? sessionInfo?.mobile ?? "";
        sessionCheckInLocationEditController.text =
            model.meetingLocation ?? sessionInfo?.meetingLocation ?? "";

        address1EditController.text = model.venueAddressLine1 ?? "";
        address2EditController.text = model.venueAddressLine2 ?? "";
        cityEditController.text = model.venueCity ?? "";
        stateEditController.text = model.venueState ?? "";
        zipCodeEditController.text = model.venueZipCode ?? "";
        poNumberController.text = model.poNumber ?? "";
        showDialog(
          context: Get.context!,
          builder: (_) => AlertDialog(
            contentPadding: EdgeInsets.zero,
            insetPadding: EdgeInsets.zero,
            backgroundColor: Colors.black,
            content: Container(
              width: double.infinity,
              // height: 66.h,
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
                    const Center(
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
                      controller: sessionNameEditController,
                      hintText: "Type here",
                      heading: "Session name",
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    Row(
                      children: [
                        Expanded(
                            child: InkWell(
                          onTap: () {
                            selectDateEditSession(context, true);
                          },
                          child: CustomTextField(
                              enabled: false,
                              controller: sessionStartDateEditController,
                              heading: "Session Start",
                              hintText: "Select Date",
                              suffixIcon: "assets/images/ic_calender.png"),
                        )),
                        SizedBox(
                          width: 3.w,
                        ),
                        Expanded(
                            child: InkWell(
                          onTap: () {
                            selectDateEditSession(context, false);
                          },
                          child: CustomTextField(
                              enabled: false,
                              controller: sessionEndDateEditController,
                              heading: "Session End",
                              hintText: "Select Date",
                              suffixIcon: "assets/images/ic_calender.png"),
                        )),
                      ],
                    ),
                    SizedBox(
                      height: .5.h,
                    ),
                    CustomTextField(
                      controller: poNumberController,
                      heading: "PO Number",
                      focusNode: null,
                      showOptional: true,
                      hintText: "Type here...",
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      maxLength: 10,
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    CustomTextField(
                      controller: sessionPointOfContactEditController,
                      heading: "Session Point Of Contact",
                      hintText: "Type here",
                      textInputAction: TextInputAction.next,
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    CustomTextField(
                      controller: sessionContactPhoneEditController,
                      heading: "Contact Phone",
                      hintText: "Type here",
                      textInputAction: TextInputAction.next,
                      maxLength: 12,
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    CustomTextField(
                      controller: sessionCheckInLocationEditController,
                      heading: "Meeting Location",
                      hintText: "Type here",
                      textInputAction: TextInputAction.done,
                    ),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    Text(
                      "Address Line 1",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w300,
                        fontSize: 12.sp,
                      ),
                    ),
                    SizedBox(height: .5.h),
                    GooglePlaceAutoCompleteTextField(
                      boxDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: whiteColor),
                      ),
                      isCrossBtnShown: false,
                      textEditingController: address1EditController,
                      googleAPIKey: ApiUrls.googleBaseUrl,
                      inputDecoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: "Type here...",
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontSize: isTab() ? 8.sp : 12.sp,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      containerHorizontalPadding: 15,
                      textStyle: TextStyle(
                        color: Colors.white,
                        fontSize: isTab() ? 8.sp : 12.sp,
                        fontWeight: FontWeight.w400,
                      ),

                      debounceTime: 800,
                      // default 600 ms,
                      isLatLngRequired: true,
                      getPlaceDetailWithLatLng: (Prediction prediction) async {
                        // log("placeDetails$prediction");
                        buildYourEventController.lat.value =
                            prediction.lat ?? "";
                        buildYourEventController.long.value =
                            prediction.lng ?? "";
                        List<Placemark> p = await placemarkFromCoordinates(
                            double.parse(buildYourEventController.lat.value),
                            double.parse(buildYourEventController.long.value));

                        if (p.isNotEmpty) {
                          Placemark place = p[0];
                          cityEditController.text =
                              place.locality ?? place.administrativeArea ?? "";
                          if (place.country == 'Saudi Arabia') {
                            cityEditController.text = 'Riyadh';
                          }
                          String? shortState =
                              await getStateShortName(prediction.placeId!);

                          stateEditController.text =
                              shortState ?? place.administrativeArea ?? "";
                          zipCodeEditController.text = place.postalCode ?? "";
                        }
                      },
                      // itemClick: (Prediction prediction) async {
                      //   address1EditController.text = prediction.description ?? "";
                      //   address1EditController.selection =
                      //       TextSelection.fromPosition(TextPosition(
                      //           offset: (prediction.description ?? "").length));
                      // },
                      itemClick: (Prediction prediction) async {
                        List<Placemark> p = await placemarkFromCoordinates(
                            double.parse(buildYourEventController.lat.value),
                            double.parse(buildYourEventController.long.value));
                        Placemark place = p[0];
                        final fullAddress = prediction.description ?? "";
                        final parts = fullAddress.split(',');

                        // Set Address Line 1 to the first part of the address.
                        address1EditController.text =
                            parts.isNotEmpty ? parts[0].trim() : "";

                        // If there are additional parts, combine them for Address Line 2.
                        if (parts.length > 1) {
                          List<String> addressParts =
                              parts.sublist(1).map((p) => p.trim()).toList();

                          List<String> excludeKeywords = [
                            "County",
                            "City",
                            "State",
                            "Province",
                            "${place.country}"
                          ];

                          addressParts.removeWhere((part) => excludeKeywords
                              .any((keyword) => part.contains(keyword)));

                          address2EditController.text =
                              addressParts.join(', ').trim();
                        } else {
                          address2EditController.text = "";
                        }

                        // Optionally, update the selection of the text in Address Line 1.
                        address1EditController.selection =
                            TextSelection.fromPosition(
                          TextPosition(
                              offset: address1EditController.text.length),
                        );
                      },
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    CustomTextField(
                      controller: address2EditController,
                      heading: "Address Line 2",
                      hintText: "Type here...",
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    CustomTextField(
                      controller: cityEditController,
                      heading: "City",
                      hintText: "Type here...",
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                    ),
                    SizedBox(
                      height: 1.h,
                    ),
                    CustomTextField(
                      heading: "State ",
                      controller: stateEditController,
                      hintText: "Type here...",
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                    ),
                    SizedBox(
                      width: 1.5.h,
                    ),
                    CustomTextField(
                      heading: "Zip Code",
                      controller: zipCodeEditController,
                      hintText: "Type here...",
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.done,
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
                              onTap: () {
                                Get.back();
                                hitUpdateSessionApi(
                                    model: model,
                                    sessionNameEditController:
                                        sessionNameEditController,
                                    sessionStartDateEditController:
                                        sessionStartDateEditController,
                                    sessionEndDateEditController:
                                        sessionEndDateEditController,
                                    sessionPointOfContactEditController:
                                        sessionPointOfContactEditController,
                                    sessionContactPhoneEditController:
                                        sessionContactPhoneEditController,
                                    sessionCheckInLocationEditController:
                                        sessionCheckInLocationEditController,
                                    stateEditController: stateEditController,
                                    address1EditController:
                                        address1EditController,
                                    address2EditController:
                                        address2EditController,
                                    cityEditController: cityEditController,
                                    zipCodeEditController:
                                        zipCodeEditController,
                                    poNumberController: poNumberController);
                              },
                              color: pinkColor,
                              title: 'Edit',
                            ),
                          ),
                          SizedBox(
                            width: 2.w,
                          ),
                          Expanded(
                              child: CustomStrokeBtn(
                            onTap: () {
                              Get.back();
                            },
                            title: 'Cancel',
                          ))
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        );
      }

      return AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
            width: double.infinity,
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
                  const CustomText(
                    text: "Event Information",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 13,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xffD175B6)),
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const CustomText(
                              text: "Event Name: ",
                              textColor: pinkColor,
                              textSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                            CustomText(
                              text: buildYourEventController
                                      .eventInfoModel.value.eventName ??
                                  eventInfo?.eventName ??
                                  "",
                              textColor: whiteColor,
                              textSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                            SizedBox(
                              height: 0.5.h,
                            ),
                            const CustomText(
                              text: "Venue Address: ",
                              textColor: pinkColor,
                              textSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                            CustomText(
                              text:
                                  "${buildYourEventController.eventInfoModel.value.venue ?? eventInfo?.venue ?? ""}, ${buildYourEventController.eventInfoModel.value.venueAddressLine1 ?? eventInfo?.venueAddressLine1 ?? ""}",
                              textColor: whiteColor,
                              textSize: 10,
                              fontWeight: FontWeight.w400,
                            ),
                            SizedBox(
                              height: 0.5.h,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const CustomText(
                                        text: "Start Date: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text:
                                            CustomWidgets.formattedStringDateYy(
                                                buildYourEventController
                                                        .eventInfoModel
                                                        .value
                                                        .eventStart ??
                                                    eventInfo?.eventStart ??
                                                    ""),
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const CustomText(
                                        text: "End Date: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text:
                                            CustomWidgets.formattedStringDateYy(
                                                buildYourEventController
                                                        .eventInfoModel
                                                        .value
                                                        .eventEnd ??
                                                    eventInfo?.eventEnd ??
                                                    ""),
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ])),
                  SizedBox(
                    height: 2.h,
                  ),
                  const CustomText(
                    text: "Contact Information",
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                    textColor: whiteColor,
                    textSize: 13,
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xffD175B6)),
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const CustomText(
                                        text: "Name: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text:
                                            "${buildYourEventController.contactInfoModel.value.firstName ?? contactInfo?.firstName ?? ""} ${buildYourEventController.contactInfoModel.value.lastName ?? contactInfo?.lastName ?? ""}",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const CustomText(
                                        text: "Email: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text: buildYourEventController
                                                .contactInfoModel.value.email ??
                                            contactInfo?.email ??
                                            "",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 0.5.h,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const CustomText(
                                        text: "Phone: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text: buildYourEventController
                                                .contactInfoModel
                                                .value
                                                .mobile ??
                                            contactInfo?.mobile ??
                                            "",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const CustomText(
                                        text: "Company Name: ",
                                        textColor: pinkColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      CustomText(
                                        text: buildYourEventController
                                                .contactInfoModel
                                                .value
                                                .company ??
                                            contactInfo?.company ??
                                            "",
                                        textColor: whiteColor,
                                        textSize: 10,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ])),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CustomText(
                        text: "Session",
                        fontWeight: FontWeight.w400,
                        textAlign: TextAlign.center,
                        textColor: whiteColor,
                        textSize: 13,
                      ),
                      InkWell(
                        onTap: () {
                          setState(() {
                            buildYourEventController.isAllSessionEnable.value =
                                !buildYourEventController
                                    .isAllSessionEnable.value;
                          });
                        },
                        child: Center(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              (buildYourEventController
                                      .isAllSessionEnable.value)
                                  ? Image(
                                      image: const AssetImage(
                                          "assets/images/ic_pink_check_box.png"),
                                      height: 2.h,
                                    )
                                  : Container(
                                      height: 2.h,
                                      width: 2.h,
                                      decoration: BoxDecoration(
                                          border: Border.all(color: pinkColor),
                                          borderRadius:
                                              BorderRadius.circular(4)),
                                    ),
                              SizedBox(
                                width: 2.w,
                              ),
                              const CustomText(
                                text: "All session",
                                textColor: whiteColor,
                                textSize: 12,
                                fontWeight: FontWeight.w300,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(
                      buildYourEventController.sessionsList.length,
                      (index) {
                        final model =
                            buildYourEventController.sessionsList[index];
                        num positionCount = 0;

                        for (SessionPosition position in model.position ?? []) {
                          positionCount += (position.positionData ??
                                  sessionInfo?.position ??
                                  [])
                              .length!;
                        }

                        return InkWell(
                          onTap: () {
                            if (buildYourEventController
                                .isAllSessionEnable.value) {
                              buildYourEventController.positionDataList.clear();

                              for (final session
                                  in buildYourEventController.sessionsList) {
                                for (SessionPosition position
                                    in session.position ?? []) {
                                  buildYourEventController.positionDataList
                                      .addAll(position.positionData ?? []);
                                }
                              }
                            } else {
                              buildYourEventController.sessionInfoModel.value =
                                  model;
                              buildYourEventController.positionDataList.clear();
                              for (SessionPosition position
                                  in model.position ?? []) {
                                buildYourEventController.positionDataList
                                    .addAll(position.positionData ?? []);
                              }
                            }
                            Get.back();
                            buildYourEventController.sessionIndex.value = 5;
                            buildYourEventController
                                .isPreviewEventEnable.value = true;
                            pageController.jumpToPage(3);
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: buildYourEventController
                                      .isAllSessionEnable.value
                                  ? pinkColor
                                  : null,
                              border: Border.all(color: pinkColor),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Flexible(
                                      child: CustomText(
                                        text: model.sessionName ??
                                            sessionInfo?.sessionName ??
                                            "",
                                        textColor: whiteColor,
                                        textSize: 13,
                                      ),
                                    ),
                                    SizedBox(width: 2.w),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Image(
                                        image: const AssetImage(
                                            "assets/images/ic_star.png"),
                                        height: 2.h,
                                      ),
                                    ),
                                    SizedBox(width: 2.w),
                                    CustomText(
                                      text:
                                          "${model.positionsCount} Positions | ${model.shiftCount} Shifts",
                                      textColor: buildYourEventController
                                              .isAllSessionEnable.value
                                          ? whiteColor
                                          : pinkColor,
                                      fontWeight: FontWeight.w300,
                                      textSize: 12,
                                    ),
                                  ],
                                ),
                                SizedBox(height: 0.5.h),
                                CustomText(
                                  text:
                                      "Start from ${CustomWidgets.formattedStringDateYy((model.sessionStart ?? sessionInfo?.sessionStart) ?? '')} - Ends at ${CustomWidgets.formattedStringDateYy((model.sessionEnd ?? sessionInfo?.sessionEnd) ?? '')}",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w300,
                                  textSize: 9,
                                ),
                                SizedBox(height: 1.5.h),
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        showEditSessionDialog(model);
                                      },
                                      child: Image(
                                        image: const AssetImage(
                                            "assets/images/ic_edit_admin.png"),
                                        height: 3.5.h,
                                      ),
                                    ),
                                    SizedBox(width: 2.w),
                                    InkWell(
                                      onTap: () {
                                        _showDeleteSessionDialog(model, index);
                                      },
                                      child: Image(
                                        image: const AssetImage(
                                            "assets/images/ic_delete_admin.png"),
                                        height: 3.5.h,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    height: 2.5.h,
                  ),
                  CustomStrokeBtn(
                      onTap: () {
                        Get.back();
                      },
                      title: "Cancel")
                ],
              ),
            )),
      );
    }),
  );
}

void _showDeleteSessionDialog(SessionInfoModel model, int index) {
  final buildYourEventController = Get.put(BuildYourEventController());

  showDialog(
    context: Get.context!,
    builder: (_) => AlertDialog(
      contentPadding: EdgeInsets.zero,
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.black,
      content: Container(
        width: double.infinity,
        height: 23.h,
        margin: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: blackColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: pinkColor, width: 1)),
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            const CustomText(
              text: "Delete",
              textColor: whiteColor,
            ),
            SizedBox(
              height: 2.h,
            ),
            const CustomText(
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
                              "${ApiUrls.deleteSession}/${model.sId ?? ""}",
                              {}).then((value) async {
                            // Get.back();
                            CustomWidgets.hideLoader();
                            if (value != null) {
                              if (value.statusCode == 200) {
                                buildYourEventController.sessionsList
                                    .removeAt(index);
                                buildYourEventController.sessionsList.refresh();
                                buildYourEventController.hitGetSessionsApi(
                                    hideLoader: true);
                              }
                            }
                          });
                        },
                        color: redColor,
                        title: "Delete")),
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
    ),
  );
}

hitUpdateSessionApi({
  required SessionInfoModel model,
  required TextEditingController sessionNameEditController,
  required TextEditingController sessionStartDateEditController,
  required TextEditingController sessionEndDateEditController,
  required TextEditingController sessionPointOfContactEditController,
  required TextEditingController sessionContactPhoneEditController,
  required TextEditingController sessionCheckInLocationEditController,
  required TextEditingController address1EditController,
  required TextEditingController address2EditController,
  required TextEditingController cityEditController,
  required TextEditingController stateEditController,
  required TextEditingController zipCodeEditController,
  TextEditingController? poNumberController,
}) async {
  final buildYourEventController = Get.put(BuildYourEventController());

  if (sessionNameEditController.text.trim().isEmpty) {
    CustomWidgets.errorSnackBar(content: "Please enter session name");
    return;
  }
  if (sessionStartDateEditController.text.trim().isEmpty) {
    CustomWidgets.errorSnackBar(content: "Please select start date");
    return;
  }
  if (sessionEndDateEditController.text.trim().isEmpty) {
    CustomWidgets.errorSnackBar(content: "Please select end date");
    return;
  }
  if (sessionPointOfContactEditController.text.trim().isEmpty) {
    CustomWidgets.errorSnackBar(
        content: "Please enter session point of contact");
    return;
  }
  if (sessionContactPhoneEditController.text.trim().isNotEmpty) {
    if (sessionContactPhoneEditController.text
            .replaceAll("-", "")
            .trim()
            .length <
        10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid contact phone");
      return;
    }
  }
  if (sessionCheckInLocationEditController.text.trim().isEmpty) {
    CustomWidgets.errorSnackBar(content: "Please enter meeting location");
    return;
  }
  // if (address1EditController.text.trim().isEmpty) {
  //   CustomWidgets.errorSnackBar(content: "Please enter venue");
  //   return;
  // }
  if (address1EditController.text.trim().isEmpty) {
    CustomWidgets.errorSnackBar(content: "Please enter venue address 1");
    return;
  }
  if (cityEditController.text.trim().isEmpty) {
    CustomWidgets.errorSnackBar(content: "Please enter venue city");
    return;
  }
  if (stateEditController.text.trim().isEmpty) {
    CustomWidgets.errorSnackBar(content: "Please enter venue state");
    return;
  }
  if (zipCodeEditController.text.trim().isEmpty) {
    CustomWidgets.errorSnackBar(content: "Please enter venue zip code");
    return;
  }

  String startDate = DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
      .parse(sessionStartDateEditController.text.trim()));
  String endDate = DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
      .parse(sessionEndDateEditController.text.trim()));

  var map = {
    "sessionName": sessionNameEditController.text.trim(),
    "sessionStart": startDate.replaceAll("/", "-"),
    "sessionEnd": endDate.replaceAll("/", "-"),
    "sessionContactPoint": sessionPointOfContactEditController.text.trim(),
    "mobile": sessionContactPhoneEditController.text.replaceAll("-", "").trim(),
    "meetingLocation": sessionCheckInLocationEditController.text.trim()
  };

  if (poNumberController != null && poNumberController.text.trim().isNotEmpty) {
    map["poNumber"] = poNumberController.text.trim();
  }
  CustomWidgets.showLoader();
  await DioClient()
      .put("${ApiUrls.updateSessionData}/${model.sId ?? ""}", map)
      .then((value) async {
    Get.back();
    if (value != null) {
      var response = SingleResponse<SessionInfoModel>.fromJson(
        value.data,
        (json) => SessionInfoModel.fromJson(json),
      );
      if (response.success ?? false) {
        Get.back();
        buildYourEventController.hitGetSessionsApi();
      } else {
        CustomWidgets.errorSnackBar(content: response.message.toString());
      }
    }
  });
}

DateTime selectedDateEditSession = DateTime.now();
