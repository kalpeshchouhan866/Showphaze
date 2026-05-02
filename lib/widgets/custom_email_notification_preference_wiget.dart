import 'package:flutter/material.dart';
import 'package:showphaze/network/model/admin_model/oneOnOne_room_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';
import 'package:get/get.dart';

class CustomEmailNotificationPreferenceWiget extends StatefulWidget {
  const CustomEmailNotificationPreferenceWiget({super.key});

  @override
  State<CustomEmailNotificationPreferenceWiget> createState() =>
      _CustomEmailNotificationPreferenceWigetState();
}

class _CustomEmailNotificationPreferenceWigetState
    extends State<CustomEmailNotificationPreferenceWiget> {
  OnboardingController onboardingController = Get.put(OnboardingController());

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CustomText(
          text: "Email Notification Preference",
          textColor: whiteColor,
        ),
        SizedBox(height: 2.h),
        Obx(
          () => Column(
            children: [
              // Necessary Emails Section
              GestureDetector(
                onTap: onboardingController.toggleExpansion,
                child: Container(
                  padding: const EdgeInsets.only(
                      left: 15, top: 3, bottom: 3, right: 5),
                  decoration: BoxDecoration(
                    color: whiteColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CustomText(
                        text: 'Necessary Emails',
                        textColor: pinkColor,
                        textSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                      Row(
                        children: [
                          CustomText(
                            text: onboardingController.getCount(),
                            textColor: pinkColor,
                            textSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                          Icon(
                            onboardingController.isExpandedNecessary.value
                                ? Icons.expand_less
                                : Icons.expand_more,
                            color: pinkColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              Container(
                decoration: BoxDecoration(
                  color: whiteColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  children: [
                    if (onboardingController.isExpandedNecessary.value) ...[
                      const SizedBox(height: 8.0),
                      if (onboardingController.mapUserRole(
                              onboardingController.userModel.value.userRole) ==
                          UserRole.CLIENT) ...[
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Event Submission",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isEventSubmission'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isEventSubmission', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "New Event Added",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isNewEventAdded'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isNewEventAdded', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Estimate Received",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isEstimateReceived'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isEstimateReceived', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Estimate Approved",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isEstimateApproved'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isEstimateApproved', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Invoice Received",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isInvoiceReceived'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isInvoiceReceived', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (onboardingController.mapUserRole(
                              onboardingController.userModel.value.userRole) ==
                          UserRole.CONTRACTOR) ...[
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "HR Approved",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['gustoApproved'] ??
                                      false,
                                  onChanged: (value) => onboardingController
                                      .updatePreference('gustoApproved', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Opportunities",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['opportunities'] ??
                                      false,
                                  onChanged: (value) => onboardingController
                                      .updatePreference('opportunities', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Position Assigned",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['newPositionAssigned'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'newPositionAssigned', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "SOW Generation",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['sowGenerated'] ??
                                      false,
                                  onChanged: (value) => onboardingController
                                      .updatePreference('sowGenerated', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "PO Generation",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['poGenerated'] ??
                                      false,
                                  onChanged: (value) => onboardingController
                                      .updatePreference('poGenerated', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Reimbursement",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['reimbursements'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'reimbursements', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "PO Auto Accept",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['poAutoAccept'] ??
                                      false,
                                  onChanged: (value) => onboardingController
                                      .updatePreference('poAutoAccept', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (onboardingController.mapUserRole(
                              onboardingController.userModel.value.userRole) ==
                          UserRole.COORDINATOR) ...[
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Event Submission",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isEventSubmission'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isEventSubmission', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "New Event Added",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isNewEventAdded'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isNewEventAdded', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Estimate Received",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isEstimateReceived'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isEstimateReceived', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Estimate Approved",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isEstimateApproved'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isEstimateApproved', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Invoice Received",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isInvoiceReceived'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isInvoiceReceived', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "PO Generated",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['poGenerated'] ??
                                      false,
                                  onChanged: (value) => onboardingController
                                      .updatePreference('poGenerated', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (onboardingController.mapUserRole(onboardingController
                                  .userModel.value.userRole) ==
                              UserRole.ADMIN ||
                          onboardingController.mapUserRole(onboardingController
                                  .userModel.value.userRole) ==
                              UserRole.SUPER_ADMIN) ...[
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "New Event Added",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isEventSubmission'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isEventSubmission', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Estimate Received",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isEstimateReceived'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isEstimateReceived', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Estimate Approved",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isEstimateApproved'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isEstimateApproved', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Invoice Received",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isInvoiceReceived'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isInvoiceReceived', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "PO Auto Accept",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['poAutoAccept'] ??
                                      false,
                                  onChanged: (value) => onboardingController
                                      .updatePreference('poAutoAccept', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Reimbursements",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['reimbursements'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'reimbursements', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "PO Generated",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['poGenerated'] ??
                                      false,
                                  onChanged: (value) => onboardingController
                                      .updatePreference('poGenerated', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 8.0),
                    ],
                  ],
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              // Optional Emails Section
              GestureDetector(
                onTap: () {
                  onboardingController.toggleOptionalExpansion();
                },
                child: Container(
                  padding: const EdgeInsets.only(
                      left: 15, top: 3, bottom: 3, right: 5),
                  decoration: BoxDecoration(
                    color: whiteColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CustomText(
                        text: 'Optional Emails',
                        textColor: pinkColor,
                        textSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                      Row(
                        children: [
                          CustomText(
                            text: onboardingController
                                .getCount(EmailType.optional),
                            textColor: pinkColor,
                            textSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                          Icon(
                            onboardingController.isExpandedOptional.value
                                ? Icons.expand_less
                                : Icons.expand_more,
                            color: pinkColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 1.h,
              ),
              Container(
                decoration: BoxDecoration(
                  color: whiteColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  children: [
                    if (onboardingController.isExpandedOptional.value) ...[
                      const SizedBox(height: 8.0),
                      if (onboardingController.mapUserRole(
                              onboardingController.userModel.value.userRole) ==
                          UserRole.CLIENT) ...[
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Event Details Updates",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController.preferences[
                                          'isEventDetailsUpdated'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isEventDetailsUpdated', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Work Hours Updates",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isWorkHoursUpdated'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isWorkHoursUpdated', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Position Changes",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isPositionChanges'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isPositionChanges', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Session Changes",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isSessionChanges'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isSessionChanges', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 1.h,
                        ),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "New Note Added",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isNewNoteAdded'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isNewNoteAdded', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (onboardingController.mapUserRole(
                              onboardingController.userModel.value.userRole) ==
                          UserRole.CONTRACTOR) ...[
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Work Hours Update",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isWorkHoursUpdated'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isWorkHoursUpdated', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Position Changes",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isPositionChanges'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isPositionChanges', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "New Note Added",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isNewNoteAdded'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isNewNoteAdded', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Profile Approval",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['profileApproval'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'profileApproval', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "PO Approval",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['poApproval'] ??
                                      false,
                                  onChanged: (value) => onboardingController
                                      .updatePreference('poApproval', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Pre Booking",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['preBooking'] ??
                                      false,
                                  onChanged: (value) => onboardingController
                                      .updatePreference('preBooking', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "HR Approval Reminder",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController.preferences[
                                          'gustoApprovalRemainders'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'gustoApprovalRemainders', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Reported Issue",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['issueReported'] ??
                                      false,
                                  onChanged: (value) => onboardingController
                                      .updatePreference('issueReported', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Password Update",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['passwordUpdated'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'passwordUpdated', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (onboardingController.mapUserRole(onboardingController
                                  .userModel.value.userRole) ==
                              UserRole.ADMIN ||
                          onboardingController.mapUserRole(onboardingController
                                  .userModel.value.userRole) ==
                              UserRole.SUPER_ADMIN) ...[
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Event Details Updated",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController.preferences[
                                          'isEventDetailsUpdated'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isEventDetailsUpdated', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Work Hours Updated",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isWorkHoursUpdated'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isWorkHoursUpdated', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Position Changes",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isPositionChanges'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isPositionChanges', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Session Changes",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isSessionChanges'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isSessionChanges', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "New Note Added",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['isNewNoteAdded'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'isNewNoteAdded', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "PO Approval",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['poApproval'] ??
                                      false,
                                  onChanged: (value) => onboardingController
                                      .updatePreference('poApproval', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "HR Approval Reminders",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController.preferences[
                                          'gustoApprovalRemainders'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'gustoApprovalRemainders', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Reported Issue",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['issueReported'] ??
                                      false,
                                  onChanged: (value) => onboardingController
                                      .updatePreference('issueReported', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Container(
                          padding: const EdgeInsets.only(
                              left: 15, top: 3, bottom: 3, right: 5),
                          child: Row(
                            children: [
                              const Expanded(
                                child: CustomText(
                                  text: "Password Updated",
                                  textColor: whiteColor,
                                  textSize: 10,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: CustomSwitch(
                                  isActive: onboardingController
                                          .preferences['passwordUpdated'] ??
                                      false,
                                  onChanged: (value) =>
                                      onboardingController.updatePreference(
                                          'passwordUpdated', value),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // SizedBox(height: 1.h),
                        // Container(
                        //   padding: const EdgeInsets.only(
                        //       left: 15, top: 3, bottom: 3, right: 5),
                        //   child: Row(
                        //     children: [
                        //       const Expanded(
                        //         child: CustomText(
                        //           text: "Contractor Sign-Up",
                        //           textColor: whiteColor,
                        //           textSize: 10,
                        //           fontWeight: FontWeight.w400,
                        //         ),
                        //       ),
                        //       Padding(
                        //         padding:
                        //             const EdgeInsets.symmetric(horizontal: 4),
                        //         child: CustomSwitch(
                        //           isActive: onboardingController
                        //                   .preferences['contractorSignUp'] ??
                        //               false,
                        //           onChanged: (value) =>
                        //               onboardingController.updatePreference(
                        //                   'contractorSignUp', value),
                        //         ),
                        //       ),
                        //     ],
                        //   ),
                        // ),
                      ],
                      const SizedBox(height: 8.0),
                    ],
                  ],
                ),
              ),
              SizedBox(
                height: 1.5.h,
              ),
              // Block All Emails Section
              Container(
                padding: const EdgeInsets.only(
                    left: 15, top: 3, bottom: 3, right: 5),
                decoration: BoxDecoration(
                  color: whiteColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: CustomText(
                        text: "Block all emails",
                        textColor: whiteColor,
                        textSize: 10,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: CustomSwitch(
                        isActive: onboardingController
                                .preferences['blockAllEmails'] ??
                            false,
                        onChanged: (value) => onboardingController
                            .updatePreference('blockAllEmails', value),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
