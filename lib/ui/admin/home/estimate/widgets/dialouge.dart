import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/base_response.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/invoice_submitted_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/session_info_model.dart';
import 'package:showphaze/network/model/submitted_estimate_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/services/api_service.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/admin_create_invoice_dialog.dart';
import 'package:showphaze/ui/admin/home/estimate/controller/estimateController.dart';
import 'package:showphaze/ui/admin/widget/admin_estimate_print.dart';
import 'package:showphaze/ui/client_side/home/widgets/generate_invoice_pdf.dart';
import 'package:showphaze/ui/create_event/controller/build_your_event_controller.dart';
import 'package:showphaze/utils/get_state_short_name.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

class EstimateBoxes {
  final estimateController = Get.find<Estimatecontroller>();
  void showAddSessionDialog(
      startDate, endDates, FocusNode sessionNameFocusNode) {
    //    estimateController.sessionNameController.text = model.sessionName ?? "";
    // estimateController.  sessionStartDateController.text =
    //       CustomWidgets.formattedStringDateYy(model.sessionStart ?? "");
    //  estimateController. sessionEndDateController.text =
    //       CustomWidgets.formattedStringDateYy(model.sessionEnd ?? "");
    //  estimateController. sessionPointOfContact.text = model.sessionContactPoint ?? "";
    //  estimateController. sessionContactPhoneController.text = model.mobile ?? "";
    // estimateController.  sessionCheckInLocation.text = model.meetingLocation ?? "";
    final buildYourEventController = Get.put(BuildYourEventController());

    for (var session in estimateController.sessionsList) {
      buildYourEventController.addSessionPointOfContact(
          session.sessionContactPoint ?? "", session.mobile ?? "");
    }
    buildYourEventController.addSessionPointOfContact(
        "${estimateController.contactInfo.firstName ?? ""} ${estimateController.contactInfo.lastName ?? ""}",
        estimateController.contactInfo.mobile ?? "");
    estimateController.poNumberController.clear();

    showDialog(
      context: Get.context!,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        void focusListener() {
          if (context.mounted) {
            setState(() {});
          }
        }

        sessionNameFocusNode.addListener(focusListener);
        return Dialog(
          // contentPadding: EdgeInsets.zero,
          insetPadding: EdgeInsets.zero,
          backgroundColor: Colors.black,
          child: Container(
            width: double.infinity,
            // height: 68.h,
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
                  CustomTextField(
                    controller: estimateController.sessionNameController,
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
                            estimateController.selectDateSession(
                                Get.context!, true, startDate, endDates);
                          },
                          child: CustomTextField(
                            heading: "Session Start  ",
                            controller:
                                estimateController.sessionStartDateController,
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
                            estimateController.selectDateSession(
                                Get.context!, false, startDate, endDates);
                          },
                          child: CustomTextField(
                            heading: "Session End ",
                            controller:
                                estimateController.sessionEndDateController,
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
                    controller: estimateController.poNumberController,
                    heading: "PO Number",
                    hintText: "Type here...",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    maxLength: 10,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    focusNode: sessionNameFocusNode,
                    controller: estimateController.sessionPointOfContact,
                    heading: "Session Point Of Contact",
                    hintText: "Type here...",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    maxLines: 1,
                  ),
                  if (sessionNameFocusNode.hasFocus)
                    Container(
                      // height: 20.h,
                      decoration: BoxDecoration(
                        color: blackColor,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: pinkColor),
                      ),
                      child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: buildYourEventController
                              .sessionPointOfContactList.length,
                          itemBuilder: (context, index) {
                            final name = buildYourEventController
                                .sessionPointOfContactList[index]['name'];
                            return GestureDetector(
                              onTap: () {
                                estimateController.sessionPointOfContact.text =
                                    name;
                                estimateController
                                        .sessionContactPhoneController.text =
                                    buildYourEventController
                                            .sessionPointOfContactList[index]
                                        ['phone'];
                                sessionNameFocusNode.unfocus();
                              },
                              child: ListTile(
                                title: CustomText(
                                  text: name,
                                  textSize: 11,
                                  textColor: whiteColor,
                                ),
                              ),
                            );
                          }),
                    ),
                  SizedBox(
                    height: 1.h,
                  ),
                  CustomTextField(
                    controller:
                        estimateController.sessionContactPhoneController,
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
                    controller: estimateController.sessionCheckInLocation,
                    heading: "Session Check-In Location",
                    hintText: "Type here...",
                    textInputType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Obx(
                    () => (!estimateController.isSameAddressAsEvent.value)
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 1.h,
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
                                textEditingController:
                                    estimateController.address1Controller,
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
                                getPlaceDetailWithLatLng:
                                    (Prediction prediction) async {
                                  estimateController.lat.value =
                                      prediction.lat ?? "";
                                  estimateController.long.value =
                                      prediction.lng ?? "";
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(
                                              estimateController.lat.value),
                                          double.parse(
                                              estimateController.long.value));

                                  if (p.isNotEmpty) {
                                    Placemark place = p[0];
                                    estimateController.cityController.text =
                                        place.locality ??
                                            place.administrativeArea ??
                                            "";
                                    if (place.country == 'Saudi Arabia') {
                                      estimateController.cityController.text =
                                          'Riyadh';
                                    }
                                    // estimateController.stateController.text =
                                    //     place.administrativeArea ?? "";
                                    String? shortState =
                                        await getStateShortName(
                                            prediction.placeId!);

                                    estimateController.stateController.text =
                                        shortState ??
                                            place.administrativeArea ??
                                            "";
                                    estimateController.zipCodeController.text =
                                        place.postalCode ?? "";
                                  }
                                },
                                itemClick: (Prediction prediction) async {
                                  List<Placemark> p =
                                      await placemarkFromCoordinates(
                                          double.parse(
                                              estimateController.lat.value),
                                          double.parse(
                                              estimateController.long.value));
                                  Placemark place = p[0];
                                  final fullAddress =
                                      prediction.description ?? "";
                                  final parts = fullAddress.split(',');

                                  // Set Address Line 1 to the first part of the address.
                                  estimateController.address1Controller.text =
                                      parts.isNotEmpty ? parts[0].trim() : "";

                                  // If there are additional parts, combine them for Address Line 2.
                                  if (parts.length > 1) {
                                    List<String> addressParts = parts
                                        .sublist(1)
                                        .map((p) => p.trim())
                                        .toList();

                                    List<String> excludeKeywords = [
                                      "County",
                                      "City",
                                      "State",
                                      "Province",
                                      "${place.country}"
                                    ];

                                    addressParts.removeWhere((part) =>
                                        excludeKeywords.any((keyword) =>
                                            part.contains(keyword)));

                                    estimateController.address2Controller.text =
                                        addressParts.join(', ').trim();
                                  } else {
                                    estimateController.address2Controller.text =
                                        "";
                                  }

                                  // Optionally, update the selection of the text in Address Line 1.
                                  estimateController.address1Controller
                                      .selection = TextSelection.fromPosition(
                                    TextPosition(
                                        offset: estimateController
                                            .address1Controller.text.length),
                                  );
                                },
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller:
                                    estimateController.address2Controller,
                                heading: "Address Line 2",
                                hintText: "Type here...",
                                textInputType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CustomTextField(
                                controller: estimateController.cityController,
                                heading: "City",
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
                                    child: CustomTextField(
                                      heading: "State ",
                                      controller:
                                          estimateController.stateController,
                                      hintText: "Type here...",
                                      textInputType: TextInputType.text,
                                      textInputAction: TextInputAction.next,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 1.5.h,
                                  ),
                                  Expanded(
                                    child: CustomTextField(
                                      heading: "Zip Code",
                                      controller:
                                          estimateController.zipCodeController,
                                      hintText: "Type here...",
                                      textInputType: TextInputType.text,
                                      textInputAction: TextInputAction.done,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Row(
                    children: [
                      Obx(
                        () => Checkbox(
                          visualDensity: VisualDensity.compact,
                          semanticLabel: "Same as event address",
                          checkColor: blackColor,
                          side: const BorderSide(color: whiteColor),
                          value: estimateController.isSameAddressAsEvent.value,
                          onChanged: (value) {
                            estimateController.isSameAddressAsEvent.value =
                                value ?? true;
                            NewRequestDetailModel model =
                                estimateController.newRequestDetailModel.value;
                            if (estimateController.isSameAddressAsEvent.value) {
                              estimateController.sessionCheckInLocation.text =
                                  model.eventData?.eventVenue ?? "";
                            } else {
                              estimateController.sessionCheckInLocation.text =
                                  "";
                            }
                          },
                          activeColor: whiteColor,
                        ),
                      ),
                      SizedBox(
                        width: 0.01.w,
                      ),
                      const Expanded(
                        child: CustomText(
                          text: "Use same address as added in event details",
                          textColor: whiteColor,
                          textSize: 11,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: CustomButton(
                              onTap: () {
                                hitCreateSessionApi();
                              },
                              color: pinkColor,
                              title: "Add Session")),
                      SizedBox(
                        width: 4.w,
                      ),
                      Expanded(
                          child: CustomStrokeBtn(
                              onTap: () {
                                estimateController.sessionNameController.text =
                                    "";
                                estimateController
                                    .sessionStartDateController.text = "";
                                estimateController
                                    .sessionEndDateController.text = "";
                                estimateController.sessionPointOfContact.text =
                                    "";
                                estimateController
                                    .sessionContactPhoneController.text = "";
                                estimateController.sessionCheckInLocation.text =
                                    "";
                                estimateController.isSameAddressAsEvent(true);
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
      }),
    );
  }

  hitCreateSessionApi() async {
    if (estimateController.sessionNameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter session name");
      return;
    }
    if (estimateController.sessionStartDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (estimateController.sessionEndDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select end date");
      return;
    }
    if (estimateController.sessionPointOfContact.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session point of contact");
      return;
    }
    if (estimateController.sessionContactPhoneController.text
        .trim()
        .isNotEmpty) {
      if (estimateController.sessionContactPhoneController.text
              .replaceAll("-", "")
              .trim()
              .length <
          10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid contact phone");
        return;
      }
    }
    if (estimateController.sessionCheckInLocation.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter meeting location");
      return;
    }
    if (estimateController.isSameAddressAsEvent.value == false) {
      if (estimateController.address1Controller.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue address 1");
        return;
      }
      if (estimateController.cityController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue city");
        return;
      }
      if (estimateController.stateController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue state");
        return;
      }
      if (estimateController.zipCodeController.text.trim().isEmpty) {
        CustomWidgets.errorSnackBar(content: "Please enter venue zip code");
        return;
      }
    }

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('E MM/dd/yyyy')
            .parse(estimateController.sessionStartDateController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(DateFormat('E MM/dd/yyyy')
        .parse(estimateController.sessionEndDateController.text.trim()));

    NewRequestDetailModel model =
        estimateController.newRequestDetailModel.value;
    if (estimateController.isSameAddressAsEvent.value) {
      estimateController.sessionCheckInLocation.text =
          model.eventData?.eventVenue ?? "";
    }

    var map = {
      "sessionName": estimateController.sessionNameController.text.trim(),
      "sessionStart": startDate,
      "sessionEnd": endDate,
      "sessionContactPoint":
          estimateController.sessionPointOfContact.text.trim(),
      "mobile": estimateController.sessionContactPhoneController.text
          .replaceAll("-", "")
          .trim(),
      "meetingLocation": estimateController.sessionCheckInLocation.text.trim(),
      "eventId": estimateController.estimate.value.sId,
      "sameLocAsEvent": estimateController.isSameAddressAsEvent.value,
      "venue": estimateController.isSameAddressAsEvent.value
          ? model.eventData?.eventVenue ?? model.eventData?.venue ?? ""
          : estimateController.sessionCheckInLocation.text,
      "venueAddressLine1": estimateController.isSameAddressAsEvent.value
          ? model.eventData?.venueAddressLine1
          : estimateController.address1Controller.text ?? "",
      "venueAddressLine2": estimateController.isSameAddressAsEvent.value
          ? model.eventData?.venueAddressLine2
          : estimateController.address2Controller.text ?? "",
      "venueCity": estimateController.isSameAddressAsEvent.value
          ? model.eventData?.venueCity
          : estimateController.cityController.text ?? "",
      "venueState": estimateController.isSameAddressAsEvent.value
          ? model.eventData?.venueState
          : estimateController.stateController.text ?? "",
      "venueZipCode": estimateController.isSameAddressAsEvent.value
          ? model.eventData?.venueZipCode
          : estimateController.zipCodeController.text ?? "",
    };
    if (estimateController.poNumberController.text.trim().isNotEmpty) {
      map["poNumber"] = estimateController.poNumberController.text.trim();
    }

    CustomWidgets.showLoader();
    //ApiUrls.addSession
    await DioClient().post(ApiUrls.addSession, map).then((value) async {
      Get.back();
      if (value != null) {
        var response = SingleResponse<SessionInfoModel>.fromJson(
          value.data,
          (json) => SessionInfoModel.fromJson(json),
        );
        if (response.success ?? false) {
          UserModel userModel = Get.find<Storage>().restoreUserData();
          await DioClient().put(
              "${ApiUrls.addLog}/${estimateController.estimate.value.sId}", {
            "actionById": userModel.id,
            "sessionId": response.data?.sId,
            "description": "${response.data?.sessionName} session is added",
          });
          estimateController.sessionNameController.text = "";
          startDate = "";
          endDate = "";
          estimateController.sessionPointOfContact.text = "";
          estimateController.sessionContactPhoneController.text = "";
          estimateController.sessionCheckInLocation.text = "";
          Get.back();
          //   widget.submittedEventsController.eventId.value = widget.eventData.sId!;

          // await estimateController.hitGetActionRequiredDetailApi(
          //     estimateController.estimate.value.sId ?? "");
          await estimateController
              .hitGetSessionsApi(
                  eventIds: estimateController.estimate.value.sId ?? "",
                  hideLoader: false)
              .then((value) async {
            await hitEditConfiguredEstimateApi(
                eventId: estimateController.estimate.value.sId ?? "",
                configId: estimateController.submittedConfiguredEstimateModel
                        .value.configurations?.first.id ??
                    "",
                estimateName: estimateController
                        .submittedConfiguredEstimateModel
                        .value
                        .configurations
                        ?.first
                        .estimateName ??
                    "");
            await estimateController.hitGetSubmittedConfiguredEstimateApi(
                estimateController.estimate.value.sId);
          });
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  hitEditConfiguredEstimateApi(
      {required String eventId,
      required String configId,
      required String estimateName}) async {
    List<String> sessionIds = [];
    for (var value in estimateController.sessionsList) {
      sessionIds.add(value.sId ?? "");
    }
    var map = {
      "estimateName": estimateName,
      "sessionIds": sessionIds,
    };

    await DioClient()
        .put(
            "${ApiUrls.editConfiguredEstimate}?eventId=$eventId&configurationId=$configId",
            map)
        .then((value) async {
      if (value != null) {
        var response = SingleResponse<BaseResponse>.fromJson(
          value.data,
          (json) => BaseResponse.fromJson(json),
        );
        if (response.success ?? false) {
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }

  static void showHistoryDialog(
      BuildContext context, List<EstimateData> historyItems, estimateController,
      [bool isFromInvoice = false]) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
              side: const BorderSide(color: pinkColor)),
          backgroundColor: const Color(0xFF1E1E1E),
          child: Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  isFromInvoice
                      ? 'Invoice Generation History'
                      : 'Estimate Generation History',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                historyItems.isEmpty
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'No history available',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
                SizedBox(
                  height: 400,
                  child: ListView.builder(
                    itemCount: historyItems.length,
                    itemBuilder: (context, index) {
                      return Column(
                        children: [
                          InkWell(
                            onTap: () async {
                              ContactInformationData contactInformationData =
                                  ContactInformationData.fromJson(
                                      historyItems[index]
                                          .contactInformation!
                                          .toJson());

                              Configuration config = Configuration.fromJson(
                                  historyItems[index]
                                      .configurations!
                                      .first
                                      .toJson());
                              // final estimateNumber =
                              //     historyItems[index].estimateNumber ?? "";
                              // final poNumber =
                              //     historyItems[index].PONumber ?? "";

                              // // Transform session positions into Map<String, List<PositionsDetails>>
                              // Map<String, List<PositionsDetails>>
                              //     sessionPositions = {};
                              // if (historyItems[index].sessions != null) {
                              //   for (var session
                              //       in historyItems[index].sessions!) {
                              //     // Assuming session has an ID and positions field
                              //     String sessionId =
                              //         session.id ?? session.hashCode.toString();
                              //     List<PositionsDetails> positions = session
                              //             .positions
                              //             .map((pos) =>
                              //                 PositionsDetails.fromJson(
                              //                     pos.toJson()))
                              //             .toList() ??
                              //         [];
                              //     sessionPositions[sessionId] = positions;
                              //   }
                              // }
                              // await estimateController
                              //     .calculatePdfTotalInBackground(
                              //         sessionPositions: sessionPositions);

                              if (isFromInvoice) {
                                generatePdInvoice(
                                    estimateController
                                        .newRequestDetailModel.value.eventData!,
                                    estimateController.newRequestDetailModel
                                        .value.sessionData!,
                                    contactInformationData,
                                    config);
                              } else {
                                final estimateId = historyItems[index].id ?? "";
                                final eventId =
                                    historyItems[index].eventId ?? "";
                                print("eventId $eventId");
                                // final timeZone =
                                //     historyItems[index].timeZone ?? "";

                                await ApiService.downloadEstimatePDF(
                                    estimateId: estimateId,
                                    eventId: eventId,
                                    fileName:
                                        'estimate_${historyItems[index].estimateNumber ?? estimateId}');
                                // generatePdfEstimate(
                                //     estimateController
                                //         .newRequestDetailModel.value.eventData!,
                                //     estimateController.newRequestDetailModel
                                //         .value.sessionData!,
                                //     contactInformationData,
                                //     sessionPositions,
                                //     estimateController.pdfresult.value,
                                //     config,
                                //     estimateNumber,
                                //     poNumber);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8.0, horizontal: 16.0),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.download,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 4.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          historyItems[index]
                                                  .configurations
                                                  ?.first
                                                  .estimateName ??
                                              "",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          historyItems[index]
                                                  .estimateGeneratedBy
                                                  ?.name ??
                                              "",
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          CustomWidgets
                                              .formattedStringDateTimeWithFormatIOSNotification(
                                                  historyItems[index]
                                                          .estimateGeneratedAt ??
                                                      "",
                                                  "E MM/dd/yyyy 'at' hh:mm a"),
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (index < historyItems.length - 1)
                            const SizedBox(height: 8),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static void showHistoryInvoiceDialog(BuildContext context,
      List<InvoiceSubmitted> historyItems, estimateController,
      [bool isFromInvoice = false, bool isFromClient = false]) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
              side: const BorderSide(color: pinkColor)),
          backgroundColor: const Color(0xFF1E1E1E),
          child: Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  isFromInvoice
                      ? 'Invoice Generation History'
                      : 'Estimate Generation History',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                historyItems.isEmpty
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'No history available',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
                SizedBox(
                  height: 400,
                  child: ListView.builder(
                    itemCount: historyItems.length,
                    itemBuilder: (context, index) {
                      return Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              final invoice = historyItems[index];

                              if (invoice.contactInformation == null ||
                                  invoice.configurations == null ||
                                  invoice.configurations!.isEmpty) {
                                CustomWidgets.errorSnackBar(
                                    content: "Invoice data is incomplete.");
                                return;
                              }

                              ContactInformationData contactInformationData =
                                  ContactInformationData.fromJson(
                                      invoice.contactInformation!.toJson());

                              Configuration config = Configuration.fromJson(
                                  invoice.configurations!.first.toJson());
                              final invoiceNumber = invoice.inVoiceNumber ?? "";
                              var invoicePoNumber = "";
                              if (invoice.PONumber?.isNotEmpty ?? false) {
                                invoicePoNumber = invoice.PONumber ?? "";
                              } else {
                                invoicePoNumber = invoice.invoicePONumber ?? "";
                              }
                              final reimbursementList = (historyItems[index]
                                              .reimbursementCategoryTotals !=
                                          null &&
                                      historyItems[index]
                                          .reimbursementCategoryTotals!
                                          .isNotEmpty)
                                  ? historyItems[index]
                                      .reimbursementCategoryTotals!
                                      .first
                                      .reimbursements
                                  : null;
                              if (isFromInvoice) {
                                if (isFromClient) {
                                  generatePdfInvoiceClient(
                                      estimateController.newRequestDetailModel
                                          .value.eventData!,
                                      estimateController.newRequestDetailModel
                                          .value.sessionData!,
                                      contactInformationData,
                                      config,
                                      invoiceNumber,
                                      invoicePoNumber);
                                } else {
                                  generatePdInvoice(
                                      estimateController.newRequestDetailModel
                                          .value.eventData!,
                                      estimateController.newRequestDetailModel
                                          .value.sessionData!,
                                      contactInformationData,
                                      config,
                                      invoiceNumber,
                                      invoicePoNumber);
                                }
                              } else {}
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 8.0, horizontal: 16.0),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: Row(
                                children: [
                                  InkWell(
                                    child: const Icon(
                                      Icons.download,
                                      color: Colors.white,
                                    ),
                                    onTap: () {
                                      final invoice = historyItems[index];

                                      if (invoice.contactInformation == null ||
                                          invoice.configurations == null ||
                                          invoice.configurations!.isEmpty) {
                                        CustomWidgets.errorSnackBar(
                                            content:
                                                "Invoice data is incomplete.");
                                        return;
                                      }

                                      ContactInformationData
                                          contactInformationData =
                                          ContactInformationData.fromJson(
                                              invoice.contactInformation!
                                                  .toJson());

                                      Configuration config =
                                          Configuration.fromJson(invoice
                                              .configurations!.first
                                              .toJson());
                                      final invoiceNumber =
                                          invoice.inVoiceNumber ?? "";
                                      final invoicePoNumber =
                                          invoice.PONumber ??
                                              invoice.invoicePONumber ??
                                              "";

                                      final reimbursementList = (historyItems[
                                                          index]
                                                      .reimbursementCategoryTotals !=
                                                  null &&
                                              historyItems[index]
                                                  .reimbursementCategoryTotals!
                                                  .isNotEmpty)
                                          ? historyItems[index]
                                              .reimbursementCategoryTotals!
                                              .first
                                              .reimbursements
                                          : null;
                                      if (isFromInvoice) {
                                        if (isFromClient) {
                                          generatePdfInvoiceClient(
                                              estimateController
                                                  .newRequestDetailModel
                                                  .value
                                                  .eventData!,
                                              estimateController
                                                  .newRequestDetailModel
                                                  .value
                                                  .sessionData!,
                                              contactInformationData,
                                              config,
                                              invoiceNumber,
                                              invoicePoNumber);
                                        } else {
                                          generatePdInvoice(
                                              estimateController
                                                  .newRequestDetailModel
                                                  .value
                                                  .eventData!,
                                              estimateController
                                                  .newRequestDetailModel
                                                  .value
                                                  .sessionData!,
                                              contactInformationData,
                                              config,
                                              invoiceNumber,
                                              invoicePoNumber);
                                        }
                                      } else {}
                                    },
                                  ),
                                  SizedBox(width: 4.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          historyItems[index]
                                                  .configurations
                                                  ?.first
                                                  .estimateName ??
                                              "",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          historyItems[index]
                                                  .invoiceGeneratedBy
                                                  ?.name ??
                                              "",
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          CustomWidgets
                                              .formattedStringDateTimeWithFormatIOSNotification(
                                                  historyItems[index]
                                                          .invoiceGeneratedAt ??
                                                      "",
                                                  "E MM/dd/yyyy 'at' hh:mm a"),
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (index < historyItems.length - 1)
                            const SizedBox(height: 8),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
