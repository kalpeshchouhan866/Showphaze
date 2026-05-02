import 'package:flutter/material.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class ContactInformationWidget extends StatelessWidget {
  final ContactInformationData? contactInformationData;
    final bool? isContractorPrivacyEnabled; // New parameter


  const ContactInformationWidget({super.key, this.contactInformationData,this.isContractorPrivacyEnabled});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CustomText(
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
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: CustomText(
                      text: "Full Name:",
                      textColor: pinkColor,
                      textSize: 11,
                    ),
                  ),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CustomText(
                          text: "Phone: ",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        Expanded(
                          child: CustomText(
                            text: CustomWidgets.formatMobileNumber(
                                contactInformationData?.mobile ?? ""),
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CustomText(
                      text: isContractorPrivacyEnabled ?? false
                          ? "${contactInformationData?.firstName ?? ""} ${contactInformationData?.lastName?.substring(0, 1) ?? ""}." 
                          : "${contactInformationData?.firstName ?? ""} ${contactInformationData?.lastName ?? ""}",
                      textColor: whiteColor,
                      textSize: 12,
                    ),
                  ),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CustomText(
                          text: "Email: ",
                          textColor: pinkColor,
                          textSize: 11,
                        ),
                        Expanded(
                          child: CustomText(
                            text: contactInformationData?.email ?? "",
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 0.5.h,
              ),
              const CustomText(
                text: "Company Name: ",
                textColor: pinkColor,
                textSize: 11,
              ),
              CustomText(
                text: contactInformationData?.company ?? "",
                textColor: whiteColor,
                textSize: 12,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
