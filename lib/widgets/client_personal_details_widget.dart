import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

class ClientPersonalDetailsWidget extends StatefulWidget {
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  String selectedProfileType;
  final Function(String)? onProfileTypeChanged;
  ClientPersonalDetailsWidget({
    super.key,
    required this.firstNameController,
    required this.lastNameController,
    required this.phoneController,
    required this.emailController,
    required this.selectedProfileType,
    this.onProfileTypeChanged,
  });

  @override
  State<ClientPersonalDetailsWidget> createState() =>
      _ClientPersonalDetailsWidgetState();
}

class _ClientPersonalDetailsWidgetState
    extends State<ClientPersonalDetailsWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor),
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CustomText(
            text: "Personal Details:",
            textColor: pinkColor,
            textSize: 13,
            fontWeight: FontWeight.w500,
          ),
          SizedBox(
            height: 1.h,
          ),

          // First Name and Last Name in two columns
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: widget.firstNameController,
                  hintText: "First Name",
                  heading: "First Name",
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: CustomTextField(
                  controller: widget.lastNameController,
                  hintText: "Last Name",
                  heading: "Last Name",
                ),
              ),
            ],
          ),
          SizedBox(
            height: 0.5.h,
          ),

          // Phone Number and Email in two columns
          CustomTextField(
            controller: widget.phoneController,
            heading: "Phone Number",
            hintText: "XXX-XXX-XXXX",
            textInputType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              PhoneNumberFormatter(),
            ],
            maxLength: 12,
          ),
          SizedBox(
            height: 1.h,
          ),
          CustomTextField(
            controller: widget.emailController,
            heading: "Email",
            hintText: "abc@xyz.com",
            textInputType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          SizedBox(
            height: 1.h,
          ),

          // Profile Type Radio Buttons
          const CustomText(
            text: "Profile Type",
            textColor: whiteColor,
            textSize: 12,
            fontWeight: FontWeight.w300,
          ),
          SizedBox(
            height: 0.5.h,
          ),
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Radio<String>(
                      value: "Primary Contact",
                      groupValue: widget.selectedProfileType,
                      activeColor: pinkColor,
                      fillColor: MaterialStateProperty.resolveWith<Color>(
                        (Set<MaterialState> states) {
                          if (states.contains(MaterialState.selected)) {
                            return pinkColor;
                          }
                          return whiteColor;
                        },
                      ),
                      onChanged: (String? value) {
                        setState(() {
                          widget.selectedProfileType = value!;
                        });
                        widget.onProfileTypeChanged?.call(value!);
                      },
                    ),
                    const Expanded(
                      child: CustomText(
                        text: "Primary Contact",
                        textColor: whiteColor,
                        textSize: 9,
                      ),
                    ),
                    Tooltip(
                      decoration: BoxDecoration(
                        color: blackColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: pinkColor),
                      ),
                      triggerMode: TooltipTriggerMode.tap,
                      message:
                          "Please select this profile, if you are primary contact of your comany or identifies yourself as a business owner or you are an individual.",
                      child: const Icon(
                        Icons.info,
                        color: whiteColor,
                        size: 18,
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Row(
                  children: [
                    Radio<String>(
                      value: "Representative Profile",
                      groupValue: widget.selectedProfileType,
                      activeColor: pinkColor,
                      fillColor: MaterialStateProperty.resolveWith<Color>(
                        (Set<MaterialState> states) {
                          if (states.contains(MaterialState.selected)) {
                            return pinkColor;
                          }
                          return whiteColor;
                        },
                      ),
                      onChanged: (String? value) {
                        setState(() {
                          widget.selectedProfileType = value!;
                        });
                        widget.onProfileTypeChanged?.call(value!);
                      },
                    ),
                    const Expanded(
                      child: CustomText(
                        text: "Representative Profile",
                        textColor: whiteColor,
                        textSize: 9,
                      ),
                    ),
                    Tooltip(
                      decoration: BoxDecoration(
                        color: blackColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: pinkColor),
                      ),
                      triggerMode: TooltipTriggerMode.tap,
                      message:
                          "This profile identifies you as a representative of a registered business.",
                      child: const Icon(
                        Icons.info,
                        color: whiteColor,
                        size: 18,
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
