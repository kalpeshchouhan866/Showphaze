import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/new_request_estimate_comment.dart';
import 'package:showphaze/ui/client_side/home/controller/submitted_event_controller.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:sizer/sizer.dart';

import '../../../../widgets/colors.dart';
import '../../../../widgets/custom_text.dart';
import '../../../../widgets/custom_widgets.dart';

class ViewCommentsScreen extends StatefulWidget {
  const ViewCommentsScreen({super.key});

  @override
  State<ViewCommentsScreen> createState() => _ViewCommentsScreenState();
}

class _ViewCommentsScreenState extends State<ViewCommentsScreen> {

  final submittedEventsController = Get.put(SubmittedEventsController());
  String? eventName;
  String? startDate;
  String? endDate;
  bool commentEnable = false;

  @override
  void initState() {
    super.initState();

    // Retrieve and parse arguments
    final arguments = Get.arguments as Map<String, dynamic>?;

    if (arguments != null) {
      eventName = arguments['eventName'] as String?;
      startDate = arguments['startDate'] as String?;
      endDate = arguments['endDate'] as String?;
      commentEnable = arguments['isViewComments'] as bool? ?? false;
    }
    submittedEventsController.hitGetNewRequestEstimateCommentApi();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: Obx(() => Container(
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
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              CommonToolBar(),
              SizedBox(
                height: 2.h,
              ),
              CustomText(
                text: "Comments",
                textColor: whiteColor,
                fontWeight: FontWeight.w400,
                textSize: 20,
              ),
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                margin: const EdgeInsets.only(bottom: 5, top: 5),
                decoration: BoxDecoration(
                    border:
                    Border.all(color: whiteColor.withAlpha(30), width: 1.5),
                    borderRadius: BorderRadius.circular(5)),
                child: Column(
                  children: [
                    CustomText(
                      text: "Event Name $eventName",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w400,
                    ),
                    CustomText(
                      text: "Position Name",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w400,
                      textSize: 13,
                    ),
                    CustomText(
                      text: CustomWidgets.formattedStringDateTimeWithFormatIOS(
                          startDate ??
                              "",
                          "MM/dd/yyyy hh:mm a"),
                      textColor: whiteColor,
                      fontWeight: FontWeight.w400,
                      textSize: 11,
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 2.h,
              ),
              Row(
                mainAxisAlignment:
                MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    color: pinkColor,
                    onPressed: () {
                      // Define the refresh logic here
                      submittedEventsController
                          .hitGetNewRequestEstimateCommentApi();
                    },
                  ),
                ],
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                      border: Border.all(color: pinkColor),
                      borderRadius: BorderRadius.circular(5)),
                  child:   submittedEventsController.newRequestEstimateCommentModel.isEmpty
                      ? Center(
                    child: CustomText(
                      text: "No comments",
                      textColor: whiteColor,
                      fontWeight: FontWeight.w300,
                      textSize: 13,
                    ),
                  )
                      :  ListView.builder(
                      itemCount:
                      submittedEventsController
                          .newRequestEstimateCommentModel
                          .length,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        EstimateChat
                        sessionEstimateComment =
                        submittedEventsController
                            .newRequestEstimateCommentModel[
                        index];
                        return Container(
                          padding: EdgeInsets.all(10),
                          margin: EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: /*index.isOdd
                                ? greenColor.withAlpha(40)
                                : whiteColor.withAlpha(40)*/whiteColor.withAlpha(40),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                      child: CustomText(
                                        text: sessionEstimateComment
                                            .name ??
                                            "",
                                        textSize: 12,
                                        textColor:
                                        index.isOdd ? greenColor : whiteColor,
                                      )),
                                  CustomText(
                                    text: CustomWidgets
                                        .formattedStringDates(
                                        sessionEstimateComment.createdAt ??
                                            ""),
                                    textSize: 9,
                                    textColor:
                                    index.isOdd ? greenColor : whiteColor,
                                    fontWeight: FontWeight.w300,
                                  )
                                ],
                              ),
                              CustomText(
                                text: sessionEstimateComment
                                    .comment ??
                                    "",
                                textSize: 9,
                                textColor:
                                index.isOdd ? greenColor : whiteColor,
                              )
                            ],
                          ),
                        );
                      }),
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              CustomTextField(
                controller: submittedEventsController
                    .commentTextController.value,
                hintText: "Type your message here...",
                suffixIcon:
                "assets/images/ic_sent.png",
                enabled: commentEnable,
                onTapSurfix: () {
                  submittedEventsController
                      .hitAddNewEstimateCommentApi();
                },
              )
            ],
          ),
        ),
      )),
    );
  }
}
