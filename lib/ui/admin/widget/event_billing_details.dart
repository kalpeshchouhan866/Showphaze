import 'package:flutter/material.dart';
import 'package:showphaze/network/model/admin_model/admin_user.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class EventBillingDetails extends StatelessWidget {
  final ClientDetails clientDetails;
  const EventBillingDetails({super.key, required this.clientDetails});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: "Billing Details:",
            textColor: whiteColor,
            textSize: 12,
          ),
          SizedBox(height: 0.5.h),
          _buildProfileCard(
              context: context,
              title: "Estimate Emails:",
              profileData: clientDetails.emails?.estimateEmails ?? [],
              isFromEstimate: true),
          SizedBox(height: 0.5.h),
          _buildProfileCard(
              context: context,
              title: "Deposit Invoice Emails:",
              profileData: clientDetails.emails?.depositInvoiceEmails ?? [],
              isFromDepositInvoice: true),
          SizedBox(height: 0.5.h),
          _buildProfileCard(
              context: context,
              title: "Invoice Emails:",
              profileData: clientDetails.emails?.invoiceEmails ?? [],
              isFromInvoice: true)
        ],
      ),
    );
  }

  Widget _buildProfileCard(
      {required BuildContext context,
      required String title,
      required List<EmailContact> profileData,
      bool isFromEstimate = false,
      bool isFromDepositInvoice = false,
      bool isFromInvoice = false}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: title,
            textColor: whiteColor,
            textSize: 10,
          ),
          SizedBox(width: 1.w),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: profileData
                    .map((e) => Padding(
                          padding: EdgeInsets.only(right: 5),
                          child: InkWell(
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
                                            text: e.name ?? "",
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 10,
                                          )
                                        ],
                                      )),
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
                                            text: (isFromEstimate
                                                    ? e.estimateEmail
                                                    : isFromDepositInvoice
                                                        ? e.depositInvoiceEmail
                                                        : e.invoiceEmail) ??
                                                "",
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 10,
                                          )
                                        ],
                                      )),
                                  PopupMenuItem(
                                      height: 0,
                                      child: Row(
                                        children: [
                                          const CustomText(
                                            text: "Mobile: ",
                                            textColor: pinkColor,
                                            textSize: 10,
                                          ),
                                          CustomText(
                                            text: CustomWidgets.formatMobileNumber(
                                                (isFromEstimate
                                                        ? e.estimateMobile
                                                        : isFromDepositInvoice
                                                            ? e.depositInvoiceMobile
                                                            : e.invoiceMobile) ??
                                                    ""),
                                            textColor: whiteColor,
                                            fontWeight: FontWeight.w300,
                                            textSize: 10,
                                          )
                                        ],
                                      )),
                                ],
                              );
                            },
                            child: Container(
                                padding: EdgeInsets.symmetric(
                                    vertical: 2, horizontal: 4),
                                decoration: BoxDecoration(
                                  color: pinkColor,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: CustomText(
                                  text: e.name ?? "",
                                  textColor: whiteColor,
                                  textSize: 9,
                                )),
                          ),
                        ))
                    .toList(),
              ),
            ),
          )
        ],
      ),
    );
  }
}
