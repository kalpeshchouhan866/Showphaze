import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/client/api_url.dart';
import 'package:showphaze/network/client/dio_client.dart';
import 'package:showphaze/network/model/admin_model/assigned_contractors.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/approved_events/helpers/contact_info_popup_helper.dart';
import 'package:showphaze/ui/admin/home/approved_events/helpers/sms_consent_helper.dart';
import 'package:showphaze/ui/admin/home/approved_events/widgets/po_time_sheet_status_dropdown.dart';
import 'package:showphaze/ui/admin/onboarding_links/controller/onboarding_links_controller.dart';
import 'package:showphaze/ui/onboarding_contractor/controller/onboarding_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
// Removed unused math import
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/ui/admin/widget/send_onboarding_link_widget.dart';
import 'package:showphaze/ui/admin/widget/contractor_compliance_status_widget.dart';
import 'package:url_launcher/url_launcher.dart';

import '../contractors/contractors_controlller.dart';
import 'edit_contractor_dialog.dart';

class ContractorInformationWidget extends StatefulWidget {
  final String? title;
  final AssignedContractors? assignContractors;
  final String? eventId;
  final EventData eventData;
  final int? tabIndex;
  final AdminApprovedEventAndPositionsController? approvedEventController;

  const ContractorInformationWidget(
      {super.key,
      this.title,
      this.assignContractors,
      this.eventId,
      this.tabIndex,
      this.approvedEventController,
      required this.eventData});

  @override
  State<ContractorInformationWidget> createState() =>
      _ContractorInformationWidgetState();
}

class _ContractorInformationWidgetState
    extends State<ContractorInformationWidget> {
  final onboardingController = Get.put(OnboardingController());
  final OnboardingLinksController onboardingLinksController =
      Get.put(OnboardingLinksController());
  late AdminApprovedEventAndPositionsController
      approvedEventAndPositionsController;

  List<bool> expandedList = [];
  String? selectedItem;
  final List<String> options = ['w2', '1099', 'V.C.'];
  bool sendOnboardingLink = false;
  late UserModel userModel;

  @override
  void initState() {
    super.initState();
    userModel = Get.find<Storage>().restoreUserData();
    approvedEventAndPositionsController =
        Get.find<AdminApprovedEventAndPositionsController>();
  }

  String _formatStatus(String status) {
    if (status.isEmpty) return status;
    return status
        .split('-')
        .map((word) => word.isNotEmpty
            ? word[0].toUpperCase() + word.substring(1).toLowerCase()
            : word)
        .join(' ');
  }

  void _showGustoApprovedDialog(Contractor contractor) {
    showDialog(
        context: context,
        builder: (context) {
          return StatefulBuilder(builder: (context, setState) {
            return Dialog(
                child: Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: blackColor,
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const CustomText(
                    text: "HR Approve Contractor",
                    textColor: pinkColor,
                    textSize: 14,
                  ),
                  SizedBox(height: 1.h),
                  CustomText(
                    text:
                        "Are you sure, you want to HR approve ${contractor.contractorName ?? "N/A"}?",
                    textColor: whiteColor,
                    textSize: 10,
                    fontWeight: FontWeight.w400,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 2.h),
                  const CustomText(
                    text: "Assign Contractor Type:",
                    textSize: 10,
                    textColor: whiteColor,
                  ),
                  SizedBox(height: 1.h),
                  (contractor.contractorType == "thirdParty" ||
                          contractor.contractorType == "outSource")
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: whiteColor),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomText(
                                text: contractor.contractorType == "thirdParty"
                                    ? "Third Party"
                                    : "Out Source",
                                textSize: 10,
                                textColor: whiteColor,
                              ),
                            ],
                          ),
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: whiteColor)),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton2<String>(
                              isDense: true,
                              value: selectedItem,
                              dropdownStyleData: DropdownStyleData(
                                decoration: BoxDecoration(
                                  border: Border.all(color: whiteColor),
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.black,
                                ),
                              ),
                              items: options.map((item) {
                                return DropdownMenuItem<String>(
                                  value: item,
                                  child: CustomText(
                                    text: item,
                                    textSize: 10,
                                    textColor: whiteColor,
                                  ),
                                );
                              }).toList(),
                              onChanged: (String? value) {
                                setState(() {
                                  selectedItem = value;
                                });
                              },
                              hint: const Text(
                                "Select Contractor Type",
                                style: TextStyle(color: Colors.grey),
                              ),
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                        ),
                  SizedBox(height: 2.h),
                  if (!onboardingController.isThirdPartyContractor.value &&
                      contractor.contractorType != "thirdParty" &&
                      contractor.contractorType != "outSource")
                    SendOnboardingLinkWidget(
                      contractorType: selectedItem,
                      sendOnboardingLink: sendOnboardingLink,
                      onChanged: (val) =>
                          setState(() => sendOnboardingLink = val ?? false),
                      padding: const EdgeInsets.only(top: 8.0),
                      textSize: 12.0,
                      linkMessageTextSize: 16.0,
                      useCheckbox: true,
                    ),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Expanded(
                        child: CustomStrokeBtn(
                            onTap: () {
                              Get.back();
                            },
                            title: "Cancel",
                            textColor: whiteColor),
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                          child: CustomButton(
                              onTap: () async {
                                if (selectedItem != null) {
                                  Get.back();
                                  CustomWidgets.showLoader();
                                  var linkData = onboardingLinksController
                                      .contractorTypeLinks
                                      .firstWhereOrNull((element) =>
                                          element.contractorType ==
                                          selectedItem);
                                  bool hasLink =
                                      linkData?.link.isNotEmpty ?? false;

                                  final response = await DioClient().patch(
                                    "${ApiUrls.toggleContractorType}?id=${contractor.contractorId}",
                                    {
                                      "value": selectedItem,
                                      "triggerEmail": selectedItem != "w2" &&
                                          hasLink &&
                                          sendOnboardingLink,
                                    },
                                  );
                                  if (response?.data['success'] == true) {
                                    await DioClient().put(
                                      "${ApiUrls.toggleGustoContractor}?contractorId=${contractor.contractorId}",
                                      {},
                                    ).then((value) {
                                      CustomWidgets.hideLoader();
                                      CustomWidgets.successSnackBar(
                                        content: response?.data['message'] ??
                                            'Contractor approved successfully',
                                      );
                                      approvedEventAndPositionsController
                                          .hitGetAssignedContractorsForEventApi(
                                              widget.eventId,
                                              isLoading: true);
                                    });
                                  } else {
                                    CustomWidgets.hideLoader();
                                    CustomWidgets.errorSnackBar(
                                      content: response?.data['message'] ??
                                          'Something went wrong',
                                    );
                                  }
                                } else {
                                  CustomWidgets.errorSnackBar(
                                      content:
                                          'Please select contractor type.');
                                }
                              },
                              color: pinkColor,
                              title: "HR Approved"))
                    ],
                  )
                ],
              ),
            ));
          });
        }).then((val) {
      if (mounted) {
        setState(() {
          selectedItem = null;
          sendOnboardingLink = false;
        });
      }
    });
  }

  void _showContactInfoPopup(
      BuildContext context, TapDownDetails details, Contractor contractor) {
    Color? messageIconColor = SmsConsentHelper.getMessageIconColor(contractor);

    ContactInfoPopup.show(
      context: context,
      details: details,
      firstName: contractor.firstName,
      lastName: contractor.lastName,
      middleName: contractor.middleName,
      preferredName: contractor.preferredname ?? contractor.preferredName,
      email: contractor.email,
      mobile: contractor.mobile,
      contractorType: contractor.contractorType,
      isApproved: contractor.isApproved,
      isADPCompleted: contractor.isADPCompleted,
      isActive: contractor.isActive,
      isGustoApproved: contractor.isGustoApproved,
      isContractorFlagged: contractor.isContractorFlagged,
      isContractorRestricted: contractor.isContractorRestricted,
      flaggedRemark: contractor.flaggedRemark,
      restrictedRemark: contractor.restrictedRemark,
      contractorId: contractor.contractorId,
      contractorShowId: contractor.profileId,
      workBookId: contractor.workBookId,
      showContractorShowId: true,
      onRemarkUpdated: () async {
        await approvedEventAndPositionsController
            .hitGetAssignedContractorsForEventApi(widget.eventId,
                isLoading: true);
      },
      headerActions: [
        if (Get.find<Storage>().restoreUserData().userRole != "FreelanceEC")
          InkWell(
            onTap: () async {
              Navigator.of(context).pop();
              final submittedContractorsController =
                  Get.put(SubmitContractors());
              final onboardingController = Get.put(OnboardingController());
              await submittedContractorsController.hitGetContractorsById(
                  Id: contractor.id);
              EditContractorDialog.show(
                context: context,
                userModel:
                    submittedContractorsController.getAllContractorsModel.value,
                submittedContractorsController: submittedContractorsController,
                onboardingController: onboardingController,
                onUpdateSuccess: () async {
                  submittedContractorsController.hitGetAllContractorsApi();
                  approvedEventAndPositionsController
                      .hitGetAssignedContractorsForEventApi(widget.eventId);
                },
              );
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              child: const Icon(Icons.edit, color: pinkColor, size: 20),
            ),
          ),
        if (messageIconColor != null)
          InkWell(
            onTap: () {
              Navigator.of(context).pop();
              if (CustomWidgets.getDisplayEmail(contractor.email).isEmpty) {
                SmsConsentHelper.showEmailNotDialog(context);
              } else {
                SmsConsentHelper.handleMessageIconTap(
                  context,
                  contractor,
                  messageIconColor,
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              child: Icon(Icons.message, color: messageIconColor, size: 20),
            ),
          ),
      ],
      // headerActions: [
      //   if (messageIconColor != null)
      //     InkWell(
      //       onTap: () {
      //         Navigator.of(context).pop();
      //         SmsConsentHelper.handleMessageIconTap(
      //           context,
      //           contractor,
      //           messageIconColor,
      //           eventId: widget.eventId,
      //         );
      //       },
      //       child: Container(
      //         padding: const EdgeInsets.all(6),
      //         child: Icon(Icons.message, color: messageIconColor, size: 20),
      //       ),
      //     ),
      // ],
    );
  }

  void showPoTimeSheetStatus(List<PoStatusTimestamp> poStatusTimestamp) {
    List<PoStatusTimestamp> validStatuses =
        poStatusTimestamp.where((e) => e.status != null).toList()
          ..sort((a, b) {
            DateTime? dateA =
                a.updatedAt != null ? DateTime.tryParse(a.updatedAt!) : null;
            DateTime? dateB =
                b.updatedAt != null ? DateTime.tryParse(b.updatedAt!) : null;
            if (dateA == null && dateB == null) return 0;
            if (dateA == null) return 1;
            if (dateB == null) return -1;
            return dateB.compareTo(dateA);
          });

    showDialog(
        context: Get.context!,
        builder: (context) {
          return Dialog(
            child: Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: blackColor,
                border: Border.all(color: pinkColor),
                borderRadius: BorderRadius.circular(5),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (validStatuses.isEmpty)
                      const CustomText(
                        text: "No status updates available.",
                        textColor: whiteColor,
                        textSize: 12,
                      )
                    else
                      for (var i = 0; i < validStatuses.length; i++)
                        Column(
                          children: [
                            Row(
                              children: [
                                const CustomText(
                                  text: "Status: ",
                                  textColor: pinkColor,
                                  textSize: 10,
                                ),
                                Expanded(
                                  child: CustomText(
                                    text: _formatStatus(
                                        validStatuses[i].status ?? ""),
                                    textColor: whiteColor,
                                    textSize: 10,
                                  ),
                                )
                              ],
                            ),
                            Row(
                              children: [
                                const CustomText(
                                  text: "At: ",
                                  textColor: pinkColor,
                                  textSize: 10,
                                ),
                                SizedBox(width: 2.w),
                                Expanded(
                                  child: CustomText(
                                    text: CustomWidgets
                                        .formattedStringDateAndTime(
                                            validStatuses[i].updatedAt ?? "",
                                            false),
                                    textColor: whiteColor,
                                    textSize: 10,
                                  ),
                                )
                              ],
                            ),
                            if (i != validStatuses.length - 1)
                              Divider(
                                color: pinkColor,
                                height: 2.h,
                              ),
                          ],
                        )
                  ],
                ),
              ),
            ),
          );
        });
  }

  hitUpdateContractorsIsApproveApi({value}) async {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      CustomWidgets.showLoader();
    });
    await DioClient().put(
      "${ApiUrls.toggleGustoContractor}?contractorId=$value",
      {},
    ).then((value) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        CustomWidgets.hideLoader();
      });
      approvedEventAndPositionsController
          .hitGetAssignedContractorsForEventApi(widget.eventId);
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Contractor> contractors = widget.assignContractors?.contractors ?? [];

    // Adjust expandedList size if contractors list changes
    if (expandedList.length != contractors.length) {
      expandedList = List.filled(contractors.length, false, growable: true);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const CustomText(
              text: "Contractor List",
              textColor: whiteColor,
              textSize: 15,
            ),
            const Spacer(),
            Obx(() {
              final ctrl = widget.approvedEventController;
              if (ctrl == null || !ctrl.isMultiSelectMode.value) {
                return const SizedBox.shrink();
              }
              final bool allSelected = contractors.isNotEmpty &&
                  contractors.every((c) =>
                      ctrl.selectedContractorIds.contains(c.contractorId));
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomText(
                    text: "Select All Loaded",
                    textColor: whiteColor,
                    textSize: isTab() ? 12 : 11,
                  ),
                  Checkbox(
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    activeColor: pinkColor,
                    side: const BorderSide(color: pinkColor),
                    value: allSelected,
                    onChanged: (val) {
                      if (val == true) {
                        for (var c in contractors) {
                          if (c.contractorId != null &&
                              !ctrl.selectedContractorIds
                                  .contains(c.contractorId)) {
                            ctrl.selectedContractorIds.add(c.contractorId!);
                          }
                        }
                      } else {
                        for (var c in contractors) {
                          if (c.contractorId != null) {
                            ctrl.selectedContractorIds.remove(c.contractorId);
                          }
                        }
                      }
                    },
                  ),
                ],
              );
            }),
          ],
        ),
        SizedBox(height: 1.h),
        Expanded(
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: contractors.length,
            padding: EdgeInsets.zero,
            itemBuilder: (context, index) {
              Contractor contractor = contractors[index];
              bool isExpanded = expandedList[index];
              final eventCtrl = widget.approvedEventController;

              return Obx(() {
                final isMultiSelect =
                    eventCtrl?.isMultiSelectMode.value ?? false;
                final isSelected = eventCtrl?.selectedContractorIds
                        .contains(contractor.contractorId) ??
                    false;

                void toggleSelection() {
                  final id = contractor.contractorId ?? '';
                  if (id.isEmpty) return;
                  if (eventCtrl!.selectedContractorIds.contains(id)) {
                    eventCtrl.selectedContractorIds.remove(id);
                  } else {
                    eventCtrl.selectedContractorIds.add(id);
                  }
                }

                return GestureDetector(
                  onTap: isMultiSelect ? toggleSelection : null,
                  child: Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(bottom: 1.h),
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: isSelected ? pinkColor : whiteColor,
                          width: isSelected ? 2 : 1),
                      borderRadius: BorderRadius.circular(5),
                      color: isSelected
                          ? pinkColor.withOpacity(0.08)
                          : Colors.transparent,
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(2.w),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Multi-select checkbox
                                  if (isMultiSelect)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          right: 6, top: 2),
                                      child: Checkbox(
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        visualDensity: VisualDensity.compact,
                                        activeColor: pinkColor,
                                        side:
                                            const BorderSide(color: pinkColor),
                                        value: isSelected,
                                        onChanged: (_) => toggleSelection(),
                                      ),
                                    ),
                                  // Left side - Contractor Name and Positions
                                  Expanded(
                                    flex: 4,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        InkWell(
                                          onTapDown: (TapDownDetails details) {
                                            if (!isMultiSelect) {
                                              _showContactInfoPopup(
                                                  context, details, contractor);
                                            }
                                          },
                                          child: CustomText(
                                            text:
                                                "${contractor.contractorName ?? ""}${contractor.profileId != null ? ' (${contractor.profileId})' : ''}",
                                            textColor: contractor
                                                        .isContractorRestricted ==
                                                    true
                                                ? restrictedColor
                                                : contractor.isContractorFlagged ==
                                                        true
                                                    ? flaggedColor
                                                    : whiteColor,
                                            textSize: 12,
                                            fontWeight: FontWeight.w600,
                                            maxlines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            underline: true,
                                          ),
                                        ),
                                        SizedBox(height: 0.5.h),
                                        CustomText(
                                          text:
                                              "${contractor.positionNames?.length ?? 0} Positions",
                                          textColor: whiteColor,
                                          textSize: 9,
                                        ),
                                        SizedBox(height: 0.5.h),
                                        ContractorComplianceStatusWidget(
                                          model: contractor,
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 2.w),

                                  // Right side - Status and Expand button
                                  Expanded(
                                    flex: 5,
                                    child: InkWell(
                                      onTap: () {
                                        setState(() {
                                          expandedList[index] =
                                              !expandedList[index];
                                        });
                                      },
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                // HR Approved Row
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Flexible(
                                                      child: CustomText(
                                                        text: "HR Approved: ",
                                                        textColor: whiteColor
                                                            .withAlpha(90),
                                                        textSize: 8.1,
                                                        maxlines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                    contractor.gustoApprovedOn !=
                                                            null
                                                        ? Flexible(
                                                            child: CustomText(
                                                              text: CustomWidgets.formattedStringDateMonthDayYear(
                                                                      contractor
                                                                              .gustoApprovedOn ??
                                                                          "") ??
                                                                  "",
                                                              textColor:
                                                                  whiteColor,
                                                              textSize: 8.5,
                                                              maxlines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                          )
                                                        : userModel.userRole ==
                                                                    'coordinator' ||
                                                                (userModel.userRole ==
                                                                        'admin' &&
                                                                    userModel
                                                                            .canManageGusto ==
                                                                        false)
                                                            ? const CustomText(
                                                                text: "N/A",
                                                                textColor:
                                                                    whiteColor,
                                                                textSize: 8.5,
                                                                maxlines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              )
                                                            : GestureDetector(
                                                                onTap: () {
                                                                  if (contractor.contractorType != null &&
                                                                      contractor
                                                                              .contractorType !=
                                                                          'NA' &&
                                                                      contractor
                                                                              .contractorType !=
                                                                          'TBD') {
                                                                    hitUpdateContractorsIsApproveApi(
                                                                        value: contractor
                                                                            .contractorId);
                                                                  } else {
                                                                    _showGustoApprovedDialog(
                                                                        contractor);
                                                                  }
                                                                },
                                                                child:
                                                                    Container(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          4),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(4),
                                                                    border:
                                                                        Border
                                                                            .all(
                                                                      color:
                                                                          whiteColor,
                                                                    ),
                                                                  ),
                                                                  child:
                                                                      const CustomText(
                                                                    text:
                                                                        "Approve",
                                                                    textColor:
                                                                        pinkColor,
                                                                    textSize:
                                                                        11,
                                                                  ),
                                                                ),
                                                              )
                                                  ],
                                                ),
                                                SizedBox(height: 1.h),

                                                // Payroll Approved Row
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Flexible(
                                                      child: CustomText(
                                                        text:
                                                            "Payroll Approved: ",
                                                        textColor: whiteColor
                                                            .withAlpha(90),
                                                        textSize: 8.1,
                                                        maxlines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                    if (contractor
                                                                .contractorType !=
                                                            "thirdParty" &&
                                                        contractor
                                                                .contractorType !=
                                                            "outSource" &&
                                                        (userModel.userRole ==
                                                                "superAdmin" ||
                                                            userModel
                                                                    .canManageGusto ==
                                                                true))
                                                      CustomSwitch(
                                                        isActive: contractor
                                                                .isADPCompleted ??
                                                            false,
                                                        onChanged:
                                                            (value) async {
                                                          if (contractor
                                                                  .isApproved ==
                                                              false) {
                                                            CustomWidgets
                                                                .errorSnackBar(
                                                                    content:
                                                                        'You have to verify contractor first.');
                                                            return;
                                                          }
                                                          if (contractor.contractorType == null ||
                                                              contractor
                                                                  .contractorType!
                                                                  .isEmpty ||
                                                              contractor.contractorType ==
                                                                  'na' ||
                                                              contractor
                                                                      .contractorType ==
                                                                  'NA' ||
                                                              contractor
                                                                      .contractorType ==
                                                                  'N/A') {
                                                            CustomAlertDialog
                                                                .showAlertDialog(
                                                              onTap: () {
                                                                Get.back();
                                                              },
                                                              title: "Alert",
                                                              subTitle:
                                                                  "Please assign contractor type first.",
                                                              btnText: "Ok",
                                                              color: pinkColor,
                                                            );
                                                            return;
                                                          }

                                                          CustomAlertDialog
                                                              .showAlertDialog(
                                                            onTap: () async {
                                                              Get.back();
                                                              await approvedEventAndPositionsController
                                                                  .hitToggleADP(
                                                                contractorId:
                                                                    contractor
                                                                        .id!,
                                                                eventId: widget
                                                                    .eventId!,
                                                              );
                                                            },
                                                            title: "Confirm",
                                                            subTitle:
                                                                "Are you sure you want to toggle payroll approval?",
                                                            btnText: "Confirm",
                                                            color: pinkColor,
                                                          );
                                                        },
                                                      )
                                                    else
                                                      CustomText(
                                                        text: (contractor
                                                                    .isADPCompleted ??
                                                                false)
                                                            ? "Yes"
                                                            : "No",
                                                        textColor: whiteColor,
                                                        textSize: 8.5,
                                                        maxlines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                  ],
                                                ),
                                                SizedBox(height: 1.h),

                                                // SOW Status Row
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Flexible(
                                                      child: CustomText(
                                                        text: "PO Link: ",
                                                        textColor: whiteColor
                                                            .withAlpha(90),
                                                        textSize: 8.5,
                                                        maxlines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                    Flexible(
                                                      child: InkWell(
                                                        onTap: (contractor
                                                                        .poGenerated
                                                                        ?.isNotEmpty ==
                                                                    true &&
                                                                contractor.poGenerated![
                                                                        0] ==
                                                                    true)
                                                            ? () {
                                                                launchUrl(Uri.parse(
                                                                    contractor.poLinks?[
                                                                            0] ??
                                                                        ""));
                                                              }
                                                            : null,
                                                        child: CustomText(
                                                          text: (contractor
                                                                          .poGenerated
                                                                          ?.isNotEmpty ==
                                                                      true &&
                                                                  contractor.poGenerated![
                                                                          0] ==
                                                                      true)
                                                              ? "View PO"
                                                              : "Pending",
                                                          textColor: (contractor
                                                                          .poGenerated
                                                                          ?.isNotEmpty ==
                                                                      true &&
                                                                  contractor.poGenerated![
                                                                          0] ==
                                                                      true)
                                                              ? pinkColor
                                                              : whiteColor,
                                                          underline: (contractor
                                                                      .poGenerated
                                                                      ?.isNotEmpty ==
                                                                  true &&
                                                              contractor.poGenerated![
                                                                      0] ==
                                                                  true),
                                                          textSize: 10,
                                                          maxlines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                    )
                                                  ],
                                                ),
                                                SizedBox(height: 1.h),

                                                // SOW Link Row
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Flexible(
                                                      child: CustomText(
                                                        text: "SOW Link: ",
                                                        textColor: whiteColor
                                                            .withAlpha(90),
                                                        textSize: 8.5,
                                                        maxlines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                    Flexible(
                                                      child: InkWell(
                                                        onTap: (contractor
                                                                        .sowLinkSend
                                                                        ?.isNotEmpty ==
                                                                    true &&
                                                                contractor.sowLinkSend![
                                                                        0] ==
                                                                    true)
                                                            ? () {
                                                                launchUrl(Uri.parse(
                                                                    contractor.sowLinks?[
                                                                            0] ??
                                                                        ""));
                                                              }
                                                            : null,
                                                        child: CustomText(
                                                          text: (contractor
                                                                          .sowLinkSend
                                                                          ?.isNotEmpty ==
                                                                      true &&
                                                                  contractor.sowLinkSend![
                                                                          0] ==
                                                                      true)
                                                              ? "View SOW"
                                                              : "Pending",
                                                          textColor: (contractor
                                                                          .sowLinkSend
                                                                          ?.isNotEmpty ==
                                                                      true &&
                                                                  contractor.sowLinkSend![
                                                                          0] ==
                                                                      true)
                                                              ? pinkColor
                                                              : whiteColor,
                                                          textSize: 10,
                                                          underline: (contractor
                                                                      .sowLinkSend
                                                                      ?.isNotEmpty ==
                                                                  true &&
                                                              contractor.sowLinkSend![
                                                                      0] ==
                                                                  true),
                                                          maxlines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                ],
                              ),

                              // Expanded content
                              if (isExpanded)
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    vertical: 1.h,
                                  ),
                                  color: Colors.transparent,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const CustomText(
                                            text: "Position(s): ",
                                            textColor: whiteColor,
                                            textSize: 12,
                                          ),
                                          SizedBox(height: 0.5.h),
                                          ...?contractor.positionNames
                                              ?.map((val) {
                                            return Padding(
                                              padding: EdgeInsets.only(
                                                  bottom: 0.3.h),
                                              child: CustomText(
                                                text:
                                                    "${CustomWidgets.formattedStringDateMonthDayYear(val.startDate ?? "")} - ${val.positionName ?? ""}${val.positionOrder != null && val.positionOrder != 0 ? " -${val.positionOrder}" : ""}",
                                                textColor: whiteColor,
                                                textSize: 9,
                                                maxlines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            );
                                          })
                                        ],
                                      ),
                                      SizedBox(height: 1.h),
                                      Divider(
                                        color: pinkColor,
                                        height: 0.5.h,
                                      ),
                                      SizedBox(height: 1.h),

                                      // Phone Row
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const CustomText(
                                            text: "Phone : ",
                                            textColor: whiteColor,
                                            textSize: 11,
                                          ),
                                          Expanded(
                                            child: CustomText(
                                              text: CustomWidgets
                                                  .formatMobileNumber(
                                                      contractor.mobile ?? ""),
                                              textColor: whiteColor,
                                              textSize: 9,
                                              maxlines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          )
                                        ],
                                      ),
                                      SizedBox(height: 1.h),
                                      Divider(
                                        color: pinkColor,
                                        height: 0.5.h,
                                      ),
                                      SizedBox(height: 1.h),

                                      // Email Row
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const CustomText(
                                            text: "Email : ",
                                            textColor: whiteColor,
                                            textSize: 11,
                                          ),
                                          Expanded(
                                            child: CustomText(
                                              text:
                                                  CustomWidgets.getDisplayEmail(
                                                              contractor.email)
                                                          .isEmpty
                                                      ? "N/A"
                                                      : contractor.email!,
                                              textColor: whiteColor,
                                              textSize: 9,
                                              maxlines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          )
                                        ],
                                      ),
                                      Divider(
                                        color: pinkColor,
                                        height: 2.h,
                                      ),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: (contractor.positionNames
                                                        ?.isNotEmpty ==
                                                    true)
                                                ? PoTimeSheetStatusDropdown(
                                                    positionsDetails: contractor
                                                        .positionNames![0],
                                                    eventId:
                                                        widget.eventData.sId ??
                                                            "",
                                                    contractorId:
                                                        contractor.contractorId,
                                                    isFromContractor: true,
                                                  )
                                                : const SizedBox(),
                                          ),
                                          IconButton(
                                              onPressed: () {
                                                if (contractor.positionNames
                                                        ?.isNotEmpty ==
                                                    true) {
                                                  showPoTimeSheetStatus(contractor
                                                          .positionNames![0]
                                                          .latestPODocId
                                                          ?.poStatusTimestamps ??
                                                      []);
                                                }
                                              },
                                              icon: const Icon(
                                                Icons.info_rounded,
                                                color: whiteColor,
                                              ))
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: pinkColor,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(5),
                              bottomRight: Radius.circular(5),
                            ),
                          ),
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                expandedList[index] = !isExpanded;
                              });
                            },
                            child: Center(
                              child: Icon(
                                isExpanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: appColor,
                                size: 24,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                );
              });
            },
          ),
        ),
      ],
    );
  }
}
