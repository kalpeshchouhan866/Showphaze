import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/contractor.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/position_info_model.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class AdminSendOppurtunityScreen extends StatefulWidget {
  const AdminSendOppurtunityScreen({super.key});

  @override
  State<AdminSendOppurtunityScreen> createState() =>
      _AdminSendOppurtunityScreenState();
}

class _AdminSendOppurtunityScreenState
    extends State<AdminSendOppurtunityScreen> {
  final submittedEventsController = Get.put(SubmittedEventsController());
  final submitContractorsController = Get.put(SubmitContractors());
  Map<String, dynamic> arguments = Get.arguments;
  String? id;
  String? sessionId;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      submitContractorsController.hitGetAllContractorsApi();
    });
  }

  @override
  Widget build(BuildContext context) {
    id = arguments['positionId'] as String?;
    sessionId = arguments['sessionId'] as String?;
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
                Obx(() {
                  List<Contractor> contractors =
                      submitContractorsController.getAllContractorsList;
                  EventData eventData = submittedEventsController
                          .newRequestDetailModel.value.eventData ??
                      EventData();
                  SessionData sessionData = submittedEventsController
                          .newRequestDetailModel.value.sessionData
                          ?.where((element) => element.sId == sessionId)
                          .first ??
                      SessionData();
                  PositionsDetails positon = submittedEventsController
                      .newRequestPositionDetailsList
                      .where((element) => element.sId == id)
                      .first;
                  return Column(
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Center(
                            child: CustomText(
                              text: 'Send Opportunity',
                              textColor: whiteColor,
                              textSize: 20,
                            ),
                          ),
                          SizedBox(
                            height: 2.h,
                          ),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                                border: Border.all(color: whiteColor),
                                borderRadius: BorderRadius.circular(5)),
                            child: Column(
                              children: [
                                // Event Name (Session Name)
                                CustomText(
                                    text:
                                        "${eventData.eventName} (${sessionData.sessionName})",
                                    textSize: 16,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.bold),
                                SizedBox(
                                  height: 1.h,
                                ),
                                // Position Name
                                CustomText(
                                    text: positon.positionName ?? "",
                                    textSize: 16,
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.bold),
                                SizedBox(
                                  height: 1.h,
                                ),
                                CustomText(
                                  text:
                                      "${CustomWidgets.formattedStringDates(positon.startDate ?? "")} ${CustomWidgets.formattedStringTime(positon.timeIn ?? "")} - ${CustomWidgets.formattedStringTime(positon.timeOut ?? "")}",
                                  textColor: whiteColor,
                                  textSize: 12,
                                )
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 2.h,
                          ),
                          CustomTextField(
                            controller: TextEditingController(),
                            hintText: "Type here to search contractors",
                            borderColor: pinkColor,
                            prefixIcon: "assets/images/ic_search.png",
                            surfixIconColor: pinkColor,
                          ),
                          SizedBox(
                            height: 2.h,
                          ),
                        ],
                      ),
                      // Send Opportunity Button
                      CustomButton(
                        title: "Send Opportunities",
                        onTap: () {},
                        color: nameColor,
                        textColor: whiteColor,
                        textSize: 12,
                        width: double.infinity,
                      ),
                    ],
                  );
                }),
              ],
            )),
      ),
    );
  }
}
