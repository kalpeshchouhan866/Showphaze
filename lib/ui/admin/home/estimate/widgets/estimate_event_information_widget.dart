// ignore_for_file: unnecessary_null_comparison

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/ui/admin/home/estimate/controller/estimateController.dart';
import 'package:showphaze/ui/admin/home/estimate/widgets/add_extra_email_dialog.dart';
import 'package:showphaze/ui/admin/widget/admin_client_detail_widget.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/ui/admin/widget/event_billing_details.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_event_name_venue_widget.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import 'package:get/get.dart';

class EstimateEventInformationWidget extends StatelessWidget {
  final EventData eventData;
  final ContactInformationData contactInfo;
  final List<Client> clients;
  final List<ExtraContactEmail> extraContactEmails;
  final Function(dynamic responseData) onSuccess;
  final Function(dynamic responseData) onDeleteSuccess;
  final ClientDetails? clientDetails;

  const EstimateEventInformationWidget({
    super.key,
    required this.eventData,
    required this.contactInfo,
    required this.clients,
    required this.extraContactEmails,
    required this.onSuccess,
    required this.onDeleteSuccess,
    this.clientDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: pinkColor),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              dividerColor: Colors.transparent, // Remove default divider
              splashColor: Colors.transparent, // Remove ripple effect
            ),
            child: ExpansionTile(
              minTileHeight: 0,
              tilePadding: EdgeInsets.symmetric(horizontal: 8),
              title: const CustomText(
                text: "Event Information",
                textColor: whiteColor,
                textSize: 14,
              ),
              iconColor: pinkColor,
              collapsedIconColor: pinkColor,
              childrenPadding: const EdgeInsets.all(8),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonEventNameVenueWidget(
                  eventName: eventData.eventName ?? "",
                  eventVenue: eventData.eventVenue ?? "",
                ),
                SizedBox(height: 0.5.h),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: "Date Start: ",
                            textColor: pinkColor,
                            textSize: isTab() ? 3.8.sp : 10,
                          ),
                          Expanded(
                            child: CustomText(
                              text: CustomWidgets.formattedStringDates(
                                  eventData.eventStart ?? ""),
                              textColor: whiteColor,
                              textSize: isTab() ? 3.8.sp : 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: "Date Ends: ",
                            textColor: pinkColor,
                            textSize: isTab() ? 3.8.sp : 10,
                          ),
                          Expanded(
                            child: CustomText(
                              text: CustomWidgets.formattedStringDates(
                                  eventData.eventEnd ?? ""),
                              textColor: whiteColor,
                              textSize: isTab() ? 3.8.sp : 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 0.5.h),
                const CustomText(
                  text: "Venue Address: ",
                  textColor: pinkColor,
                  textSize: 11,
                ),
                CustomText(
                  text: [
                    eventData.eventVenue,
                    eventData.eventVenue,
                    eventData.venueAddressLine1,
                    eventData.venueAddressLine2,
                    eventData.venueCity,
                    eventData.venueState,
                    eventData.venueZipCode
                  ]
                      .where((part) => part != null && part.trim().isNotEmpty)
                      .join(', '),
                  textColor: whiteColor,
                  textSize: 12,
                ),
                SizedBox(height: 0.5.h),
                const Divider(color: pinkColor, thickness: 0.5),
                SizedBox(height: 0.5.h),
                const CustomText(
                  text: "Contact Information",
                  textColor: whiteColor,
                  textSize: 14,
                ),
                SizedBox(height: 0.5.h),
                _buildContactInfo(),
                SizedBox(height: 0.5.h),
              ],
            ),
          ),
        ),
        SizedBox(height: 1.5.h),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: pinkColor),
          ),
          child: AdminClientDetailWidget(
            clientDetails: clientDetails ?? ClientDetails(),
            clients: clients,
          ),
        ),
        SizedBox(height: 1.5.h),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: pinkColor),
          ),
          child: Wrap(
            spacing: 4, // Horizontal space between items
            runSpacing: 4, // Vertical space between lines
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const CustomText(
                text: "Extra Emails: ",
                textSize: 14,
                textColor: whiteColor,
              ),
              ...extraContactEmails
                  .map((email) => Chip(
                        backgroundColor: pinkColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                        onDeleted: () async {
                          CustomAlertDialog.showAlertDialog(
                            onTap: () async {
                              Get.back();
                              CustomWidgets.showLoader();
                              await DioClient().put(
                                  "${ApiUrls.removeExtraEmails}?eventId=${eventData.sId}",
                                  {
                                    "emails": [
                                      {"email": email.email ?? ""}
                                    ]
                                  }).then((value) async {
                                CustomWidgets.hideLoader();
                                if (value != null && value.statusCode == 200) {
                                  CustomWidgets.successSnackBar(
                                    content: "Email removed successfully.",
                                  );
                                  final responseData = value.data;
                                  onDeleteSuccess(responseData);
                                } else {
                                  CustomWidgets.errorSnackBar(
                                    content: value?.data['message'] ??
                                        "Failed to remove email.",
                                  );
                                }
                              });
                            },
                            title: "Warning",
                            subTitle:
                                "Are you sure, you want to remove this email from extra emails?",
                            btnText: "Remove",
                          );
                        },
                        deleteIconColor: whiteColor,
                        padding: const EdgeInsets.all(0),
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTapDown: (TapDownDetails details) {
                                final RenderBox overlay = Overlay.of(context)
                                    .context
                                    .findRenderObject() as RenderBox;

                                showMenu(
                                  color: blackColor,
                                  position: RelativeRect.fromRect(
                                    details.globalPosition & const Size(40, 40),
                                    Offset.zero & overlay.size,
                                  ),
                                  context: context,
                                  items: [
                                    PopupMenuItem(
                                      height: 0,
                                      child: Row(
                                        children: [
                                          const CustomText(
                                            text: "Name: ",
                                            textColor: pinkColor,
                                            textSize: 10,
                                          ),
                                          CustomText(
                                            text: email.name ?? "",
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 10,
                                          )
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      height: 0,
                                      child: Row(
                                        children: [
                                          const CustomText(
                                            text: "Email: ",
                                            textColor: pinkColor,
                                            textSize: 10,
                                          ),
                                          CustomText(
                                            text: email.email ?? "",
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 10,
                                          )
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                              child: CustomText(
                                text: email.name ?? "",
                                textColor: whiteColor,
                                textSize: 11,
                              ),
                            ),
                            // const SizedBox(width: 4),
                            // InkWell(
                            //   onTap: () async {
                            //     CustomAlertDialog.showAlertDialog(
                            //       onTap: () async {
                            //         Get.back();
                            //         CustomWidgets.showLoader();
                            //         await DioClient().put(
                            //             "${ApiUrls.removeExtraEmails}?eventId=${eventData.sId}",
                            //             {
                            //               "emails": [
                            //                 {"email": email.email ?? ""}
                            //               ]
                            //             }).then((value) async {
                            //           CustomWidgets.hideLoader();
                            //           if (value != null &&
                            //               value.statusCode == 200) {
                            //             CustomWidgets.successSnackBar(
                            //               content:
                            //                   "Email removed successfully.",
                            //             );
                            //             final responseData = value.data;
                            //             onDeleteSuccess(responseData);

                            //           } else {
                            //             CustomWidgets.errorSnackBar(
                            //               content: value?.data['message'] ??
                            //                   "Failed to remove email.",
                            //             );
                            //           }
                            //         });
                            //       },
                            //       title: "Warning",
                            //       subTitle:
                            //           "Are you sure, you want to remove this email from extra emails?",
                            //       btnText: "Remove",
                            //     );
                            //   },
                            //   child: const Icon(Icons.close,
                            //       color: whiteColor, size: 12),
                            // ),
                          ],
                        ),
                      ))
                  .toList(),
              InkWell(
                onTap: () {
                  AddExtraEmailDialog.showAddExtraEmailDialog(
                      eventData.sId ?? "", (responseData) {
                    onSuccess(responseData);
                    // if (responseData != null &&
                    //     responseData['data'] != null &&
                    //     responseData['data']['extraContactEmails'] !=
                    //         null) {
                    //   var extraEmails =
                    //       responseData['data']['extraContactEmails'];
                    //   estimateController.newRequestDetailModel
                    //       .update((val) {
                    //     if (val?.eventData != null) {
                    //       val!.eventData!.extraContactEmails =
                    //           extraEmails.map<ExtraContactEmail>((email) {
                    //         return ExtraContactEmail(
                    //           name: email['name'],
                    //           email: email['email'],
                    //           id: email['_id'],
                    //         );
                    //       }).toList();
                    //     }
                    //   });
                    // }
                  });
                },
                child: const CustomText(
                  text: "Add another email",
                  textColor: whiteColor,
                  textSize: 14,
                  underline: true,
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildContactInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CustomText(
              text: "Full Name: ",
              textColor: pinkColor,
              textSize: 11,
            ),
            Expanded(
              child: CustomText(
                text:
                    "${contactInfo.firstName ?? ""} ${contactInfo.lastName ?? ""}",
                textColor: whiteColor,
                textSize: 12,
              ),
            ),
          ],
        ),
        SizedBox(height: 0.5.h),
        Row(
          children: [
            const CustomText(
              text: "Phone: ",
              textColor: pinkColor,
              textSize: 11,
            ),
            Expanded(
              child: CustomText(
                text:
                    CustomWidgets.formatMobileNumber(contactInfo.mobile ?? ""),
                textColor: whiteColor,
                textSize: 12,
              ),
            ),
          ],
        ),
        SizedBox(height: 0.5.h),
        Row(
          children: [
            const CustomText(
              text: "Email: ",
              textColor: pinkColor,
              textSize: 11,
            ),
            Expanded(
              child: CustomText(
                text: contactInfo.email ?? "",
                textColor: whiteColor,
                textSize: 12,
              ),
            ),
          ],
        ),
        SizedBox(height: 0.5.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CustomText(
              text: "Company Name: ",
              textColor: pinkColor,
              textSize: 12,
            ),
            Expanded(
              child: CustomText(
                text: contactInfo.company ?? "",
                textColor: whiteColor,
                textSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
