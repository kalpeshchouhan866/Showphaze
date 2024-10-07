import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/common_models/single_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/ui/admin/home/new_request/event_deatil_screen.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../network/model/admin_model/admin_user.dart';
import '../../../network/model/session_info_model.dart';
import '../../../network/model/user_model.dart';
import '../../../routes/Routes.dart';
import '../../../storage/get_storage.dart';
import '../../../widgets/phone_formatter.dart';

class NewRequestEventDetailTab extends StatefulWidget {
  final List<UserData> getAllAdminCoordinatorsList;

  final NewRequestDetailModel event;

  final EventData eventData;

  final ContactInformationData contactInformationData;

  final List<SessionData> sessionData;

  final SubmittedEventsController submittedEventsController;


  UserData selectedCoordinator;
  NewRequestEventDetailTab({super.key, required this.getAllAdminCoordinatorsList, required this.event, required this.eventData, required this.contactInformationData, required this.sessionData, required this.submittedEventsController, required this.selectedCoordinator});

  @override
  State<NewRequestEventDetailTab> createState() => _NewRequestEventDetailTabState();
}

class _NewRequestEventDetailTabState extends State<NewRequestEventDetailTab> {
  final sessionNameController = TextEditingController();
  final sessionStartDateController = TextEditingController();
  final sessionEndDateController = TextEditingController();
  final sessionPointOfContact = TextEditingController();
  final sessionContactPhoneController = TextEditingController();
  final sessionCheckInLocation = TextEditingController();


  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CoordinatorDropdownButton(
              selectedItems: widget.event.coordinatorData ?? [], // Add this line
              heading: "Assign Coordinator",
              items: widget.getAllAdminCoordinatorsList
                  .map((e) => CoordinatorData(
                fullName: e.fullName,
                sId: e.sId,
              ))
                  .toList(),
              onDeleted: (value) {
                setState(() {});
                WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                  CustomWidgets.showLoader();
                });
                DioClient()
                    .patch("${ApiUrls.removeCoordinator}/${widget.eventData.sId}", {
                  "coordinatorId": value,
                }).then((value) {
                  Get.back();
                  if (value != null) {
                    var response =
                    SingleResponse<NewRequestDetailModel>.fromJson(
                      value.data,
                          (json) => NewRequestDetailModel.fromJson(json),
                    );
                    if (response.success ?? false) {
                      // CustomWidgets.successSnackBar(
                      //     content: response.message.toString());
                      widget.submittedEventsController
                          .hitGetActionRequiredDetailApi(widget.eventData.sId ?? 0);
                    } else {
                      CustomWidgets.errorSnackBar(
                          content: response.message.toString());
                    }
                  }
                });
              },
              onChanged: (value) {
                widget.selectedCoordinator = widget.getAllAdminCoordinatorsList
                    .firstWhere((element) => element.sId == value);
                log("Selected Coordinator: ${widget.selectedCoordinator.fullName}");
                setState(() {});
                WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
                  CustomWidgets.showLoader();
                });
                DioClient()
                    .patch("${ApiUrls.assignCoordinator}/${widget.eventData.sId}", {
                  "assignCoordinatorId": widget.selectedCoordinator.sId,
                }).then((value) {
                  Get.back();
                  if (value != null) {
                    var response =
                    SingleResponse<NewRequestDetailModel>.fromJson(
                      value.data,
                          (json) => NewRequestDetailModel.fromJson(json),
                    );
                    if (response.success ?? false) {
                      // CustomWidgets.successSnackBar(
                      //     content: response.message.toString());
                      widget.submittedEventsController
                          .hitGetActionRequiredDetailApi(widget.eventData.sId ?? 0);
                    } else {
                      CustomWidgets.errorSnackBar(
                          content: response.message.toString());
                    }
                  }
                });
              }),
          SizedBox(
            height: 1.h,
          ),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: "Event Name:",
                  textColor: pinkColor,
                  textSize: 11,
                ),
                CustomText(
                  text: widget.eventData.eventName ?? "",
                  textColor: whiteColor,
                  textSize: 12,
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                Row(
                  children: [
                    Expanded(
                        child: Row(
                          children: [
                            CustomText(
                              text: "Date Start: ",
                              textColor: pinkColor,
                              textSize: 11,
                            ),
                            CustomText(
                              text: CustomWidgets.formattedStringDates(
                                  widget.eventData.eventStart ?? ""),
                              textColor: whiteColor,
                              textSize: 12,
                            ),
                          ],
                        )),
                    Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            CustomText(
                              text: "Date Ends: ",
                              textColor: pinkColor,
                              textSize: 11,
                            ),
                            CustomText(
                              text: CustomWidgets.formattedStringDates(
                                  widget.eventData.eventEnd ?? ""),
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
                  text: "Venue Address: ",
                  textColor: pinkColor,
                  textSize: 11,
                ),
                CustomText(
                  text:
                  "${widget.eventData.eventVenue}, ${widget.eventData.location ?? ""}",
                  textColor: whiteColor,
                  textSize: 12,
                ),
                SizedBox(
                  height: 0.5.h,
                )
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: "Full Name: ",
                      textColor: pinkColor,
                      textSize: 11,
                    ),
                    Expanded(
                      child: CustomText(
                        text:
                        "${widget.contactInformationData.firstName ?? ""} ${widget.contactInformationData.lastName ?? ""}",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                Row(
                  children: [
                    CustomText(
                      text: "Phone: ",
                      textColor: pinkColor,
                      textSize: 11,
                    ),
                    Expanded(
                      child: CustomText(
                        text: CustomWidgets.formatMobileNumber(
                            widget.contactInformationData.mobile ?? ""),
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                Row(
                  children: [
                    CustomText(
                      text: "Email: ",
                      textColor: pinkColor,
                      textSize: 11,
                    ),
                    Expanded(
                      child: CustomText(
                        text: widget.contactInformationData.email ?? "",
                        textColor: whiteColor,
                        textSize: 12,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: "Company Name: ",
                      textColor: pinkColor,
                      textSize: 12,
                    ),
                    CustomText(
                      text: widget.contactInformationData.company ?? "",
                      textColor: whiteColor,
                      textSize: 12,
                    ),
                  ],
                ),
                SizedBox(
                  height: 0.5.h,
                ),
              ],
            ),
          ),
          SizedBox(
            height: 1.h,
          ),
          Row(
            children: [
              CustomText(
                text: "Sessions",
                textColor: whiteColor,
                textSize: 15,
              ),
              const Spacer(),
              InkWell(
                onTap: () {
                  _showAddSessionDialog(
                      widget.eventData
                          .eventStart,
                      widget.eventData
                          .eventEnd);
                },
                child: Container(
                  height: 5.h,
                  width: 5.h,
                  margin:
                  const EdgeInsets.only(
                      bottom: 5),
                  decoration: BoxDecoration(
                    gradient:
                    const LinearGradient(
                        colors: [
                          Color(
                              0xFFFF00FF),
                          Color(
                              0xFF8F00FF),
                        ],
                        begin:
                        FractionalOffset(
                            0.0,
                            0.0),
                        end:
                        FractionalOffset(
                            1.0,
                            0.0),
                        stops: [
                          0.0,
                          1.0
                        ],
                        tileMode:
                        TileMode
                            .clamp),
                    borderRadius:
                    BorderRadius
                        .circular(5),
                    border: Border.all(
                        color: whiteColor),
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
            height: 0.5.h,
          ),
          ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.sessionData.length,
              itemBuilder: (context, index) {
                SessionData session = widget.sessionData[index];
                return InkWell(
                  onTap: () {
                    Get.toNamed(
                      Routes.adminPositionScreen,
                      arguments: {
                        'startDate': session.sessionStart,
                        'endDate': session.sessionEnd,
                        "id": session.sId,
                      },
                    );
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
                          children: [
                            CustomText(
                              text: session.sessionName ?? "",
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
                              text:
                              "${session.positionsCount ?? ""} Positions",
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
                          "Start from ${CustomWidgets.formattedStringDateMonYyyy(session.sessionStart ?? '')} - Ends at ${CustomWidgets.formattedStringDateMonYyyy(session.sessionEnd ?? '')}",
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
                                // _showEditDialog(session, session.sessionStart,
                                //     session.sessionEnd);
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
                                // _showDialog();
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
              })
        ],
      ),
    );
  }
  void _showAddSessionDialog(startDate, endDates) {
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
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 0.5.h,
                ),
                CustomText(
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
                          _selectDateSession(
                              context, true, startDate, endDates);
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
                          _selectDateSession(
                              context, false, startDate, endDates);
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
                  heading: "Session Check-In Location",
                  hintText: "Type here...",
                  textInputType: TextInputType.text,
                  textInputAction: TextInputAction.next,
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
                              Get.back();
                            },
                            title: "Cancel"))
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
  DateTime selectedDateSession = DateTime.now();
  DateTime selectedDateSessionEnd = DateTime.now();
  Future<void> _selectDateSession(
      BuildContext context, bool fromDate, startDate, endDates) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: parseDateTime(startDate.toString()),
        firstDate: parseDateTime(startDate.toString()),
        lastDate: parseDateTime(endDates.toString()));
    if (picked != null) {
      setState(() {
        if (fromDate) {
          selectedDateSession = picked;
          sessionStartDateController.text = CustomWidgets.formattedStringDateYy(
              selectedDateSession.toIso8601String());
        } else {
          selectedDateSessionEnd = picked;
          sessionEndDateController.text = CustomWidgets.formattedStringDateYy(
              selectedDateSessionEnd.toIso8601String());
        }
      });
    }
  }
  hitCreateSessionApi() async {
    if (sessionNameController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter session name");
      return;
    }
    if (sessionStartDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start date");
      return;
    }
    if (sessionEndDateController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select end date");
      return;
    }
    if (sessionPointOfContact.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session point of contact");
      return;
    }
    if (sessionContactPhoneController.text.trim().isNotEmpty) {
      if (sessionContactPhoneController.text.length < 10) {
        CustomWidgets.errorSnackBar(
            content: "Please enter valid contact phone");
        return false;
      }
    }
    if (sessionCheckInLocation.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please enter session check in location");
      return;
    }

    String startDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('MM/dd/yyyy').parse(sessionStartDateController.text.trim()));
    String endDate = DateFormat('yyyy-MM-dd').format(
        DateFormat('MM/dd/yyyy').parse(sessionEndDateController.text.trim()));

    var map = {
      "sessionName": sessionNameController.text.trim(),
      "sessionStart": startDate,
      "sessionEnd": endDate,
      "sessionContactPoint": sessionPointOfContact.text.trim(),
      "mobile": sessionContactPhoneController.text.trim(),
      "sessionLocation": sessionCheckInLocation.text.trim(),
      "eventId": widget.submittedEventsController.eventId.value,
    };

    CustomWidgets.showLoader();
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
              "${ApiUrls.addLog}/${widget.submittedEventsController.eventId.value}", {
            "actionById": userModel.id,
            "sessionId": response.data?.sId,
            "description": "${response.data?.sessionName} session is added",
          });
          sessionNameController.text = "";
          startDate = "";
          endDate = "";
          sessionPointOfContact.text = "";
          sessionContactPhoneController.text = "";
          sessionCheckInLocation.text = "";
          Get.back();
          widget.submittedEventsController.hitGetSessionsApi();
        } else {
          CustomWidgets.errorSnackBar(content: response.message.toString());
        }
      }
    });
  }
  parseDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return null; // Return null if the input is null or empty
    }

    try {
      return DateTime.parse(dateTimeString);
    } catch (e) {
      // Handle parsing errors, e.g., log the error or return null
      log('Error parsing date: $e');
      return null;
    }
  }
}
