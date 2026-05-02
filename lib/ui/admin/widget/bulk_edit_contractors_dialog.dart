import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/onboarding_links/controller/onboarding_links_controller.dart';
import 'package:showphaze/ui/admin/widget/bulk_edit_results_dialog.dart';
import 'package:showphaze/ui/admin/widget/send_onboarding_link_widget.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_switch.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class BulkEditContractorsDialog extends StatefulWidget {
  final SubmitContractors contractorController;
  final AdminApprovedEventAndPositionsController? eventController;
  final String? eventId;

  const BulkEditContractorsDialog({
    super.key,
    required this.contractorController,
    this.eventController,
    this.eventId,
  });

  static void show(
    BuildContext context, {
    required SubmitContractors contractorController,
    AdminApprovedEventAndPositionsController? eventController,
    String? eventId,
  }) {
    showDialog(
      context: context,
      builder: (_) => BulkEditContractorsDialog(
        contractorController: contractorController,
        eventController: eventController,
        eventId: eventId,
      ),
    );
  }

  @override
  State<BulkEditContractorsDialog> createState() =>
      _BulkEditContractorsDialogState();
}

class _BulkEditContractorsDialogState extends State<BulkEditContractorsDialog> {
  final OnboardingLinksController onboardingLinksController =
      Get.put(OnboardingLinksController());
  late UserModel userModel;

  bool updateContractorType = false;
  String contractorType = "1099";

  bool triggerEmail = false;

  bool updateIsApproved = false;
  bool isApproved = false;

  bool updateIsGustoApproved = false;
  bool isGustoApproved = false;

  bool updateIsActive = false;
  bool isActive = false;

  bool updateIsADPCompleted = false;
  bool isADPCompleted = false;

  bool updateIsOnBoarding = false;
  bool isOnBoarding = false;

  bool updateIsContractorFlagged = false;
  bool isContractorFlagged = false;

  bool updateIsContractorRestricted = false;
  bool isContractorRestricted = false;

  bool updateSendEmailConsent = false;
  bool sendEmailConsent = false;

  bool updateSendSmsConsent = false;
  bool sendSmsConsent = false;

  final TextEditingController _flaggedRemarkController =
      TextEditingController();
  final TextEditingController _restrictedRemarkController =
      TextEditingController();

  bool updatePoStatus = false;
  String poStatus = "approved";

  bool get isEventMode =>
      widget.eventController != null && widget.eventId != null;

  static const List<String> _poStatusOptions = [
    'seen',
    'approved',
    'auto-approved',
    'rejected',
    'paid',
    'paymentScheduled',
  ];

  List<String> get _selectedIds {
    if (widget.eventController != null) {
      return widget.eventController!.selectedContractorIds.toList();
    }
    return widget.contractorController.selectedContractorIds.toList();
  }

  int get _selectedFieldsCount {
    int count = 0;
    if (isEventMode && updatePoStatus) count++;
    if (updateContractorType) count++;
    if (updateIsApproved) count++;
    if (updateIsGustoApproved) count++;
    if (updateIsActive) count++;
    if (updateIsADPCompleted) count++;
    if (updateIsOnBoarding) count++;
    if (updateIsContractorFlagged) count++;
    if (updateIsContractorRestricted) count++;
    if (updateSendEmailConsent) count++;
    if (updateSendSmsConsent) count++;
    return count;
  }

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    userModel = Get.find<Storage>().restoreUserData() ?? UserModel();
    if (userModel.userRole == "coordinator" ||
        (userModel.userRole == "admin" &&
            !(userModel.canUnflagContractors ?? false))) {
      isContractorFlagged = true;
    }
    if (userModel.userRole == "coordinator" ||
        (userModel.userRole == "admin" &&
            !(userModel.canUnrestrictContractors ?? false))) {
      isContractorRestricted = true;
    }
  }

  @override
  void dispose() {
    _flaggedRemarkController.dispose();
    _restrictedRemarkController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: Colors.black,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.zero,
        decoration: BoxDecoration(
          color: blackColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: pinkColor, width: 1),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 15, 15, 0),
              child: Column(
                children: [
                  CustomText(
                    text: "Bulk Edit ${_selectedIds.length} Contractors",
                    textColor: whiteColor,
                    textSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  SizedBox(height: 2.h),
                  Padding(
                    padding: EdgeInsets.only(bottom: 1.h),
                    child: Row(
                      children: [
                        CustomText(
                          text:
                              "$_selectedFieldsCount item${_selectedFieldsCount == 1 ? '' : 's'} selected",
                          textColor: greenColor,
                          textSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    margin: EdgeInsets.only(bottom: 1.h),
                    decoration: BoxDecoration(
                      color: orangeColor.withOpacity(0.1),
                      border: Border.all(color: orangeColor),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: const CustomText(
                            text:
                                "Select checkbox for the fields which you wish to update.",
                            textColor: orangeColor,
                            textSize: 10,
                            maxlines: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RawScrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                thickness: 6,
                radius: const Radius.circular(10),
                thumbColor: pinkColor,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isEventMode) ...[
                          if (userModel.userRole != "coordinator" &&
                              (userModel.userRole != "admin" ||
                                  (userModel.canManageGusto ?? false))) ...[
                            _buildDividerLabel("PO Status"),
                            SizedBox(height: 0.5.h),
                            _buildCheckableRowBase(
                              showDivider: false,
                              "PO Status",
                              updatePoStatus,
                              (val) =>
                                  setState(() => updatePoStatus = val ?? false),
                              Container(
                                height: 4.5.h,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border:
                                      Border.all(color: whiteColor, width: 1.0),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton2<String>(
                                    isDense: true,
                                    isExpanded: true,
                                    value: poStatus,
                                    dropdownStyleData: DropdownStyleData(
                                      decoration: BoxDecoration(
                                        border: Border.all(color: whiteColor),
                                        borderRadius: BorderRadius.circular(8),
                                        color: Colors.black,
                                      ),
                                    ),
                                    iconStyleData: const IconStyleData(
                                      icon: Icon(Icons.arrow_drop_down,
                                          color: whiteColor),
                                    ),
                                    onChanged: (val) => setState(
                                        () => poStatus = val ?? poStatus),
                                    items: _poStatusOptions
                                        .map((e) => DropdownMenuItem<String>(
                                            value: e,
                                            child: CustomText(
                                                text: e,
                                                textColor: whiteColor,
                                                textSize: 10)))
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 1.5.h),
                            _buildDividerLabel("Contractor Details"),
                          ],
                          SizedBox(height: 0.5.h),
                        ],
                        _buildCheckableRowBase(
                            "Contractor Type",
                            updateContractorType,
                            (val) => setState(
                                () => updateContractorType = val ?? false),
                            Container(
                              height: 4.5.h,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border:
                                    Border.all(color: whiteColor, width: 1.0),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton2<String>(
                                  isDense: true,
                                  isExpanded: true,
                                  value: contractorType,
                                  dropdownStyleData: DropdownStyleData(
                                    decoration: BoxDecoration(
                                      border: Border.all(color: whiteColor),
                                      borderRadius: BorderRadius.circular(8),
                                      color: Colors.black,
                                    ),
                                  ),
                                  iconStyleData: const IconStyleData(
                                    icon: Icon(Icons.arrow_drop_down,
                                        color: whiteColor),
                                  ),
                                  onChanged: (val) => setState(() =>
                                      contractorType = val ?? contractorType),
                                  items: ["1099", "w2", "V.C.", "TBD"]
                                      .map((e) => DropdownMenuItem<String>(
                                          value: e,
                                          child: CustomText(
                                              text: e,
                                              textColor: whiteColor,
                                              textSize: 10)))
                                      .toList(),
                                ),
                              ),
                            ),
                            showDivider: !(updateContractorType &&
                                contractorType != "w2")),
                        if (updateContractorType && contractorType != "w2")
                          SendOnboardingLinkWidget(
                            contractorType: contractorType,
                            sendOnboardingLink: triggerEmail,
                            onChanged: (val) =>
                                setState(() => triggerEmail = val ?? false),
                            padding: const EdgeInsets.only(
                                left: 32.0, top: 4.0, bottom: 8.0, right: 32.0),
                            linkMessageTextSize: 16.0,
                            textSize: 16.0,
                            useCheckbox: false,
                            showDivider: true,
                            customRowLayout: Row(
                              children: [
                                const Expanded(
                                  flex: 3,
                                  child: Padding(
                                    padding: EdgeInsets.only(left: 32.0),
                                    child: CustomText(
                                        text: "Send Onboarding Link",
                                        textColor: whiteColor,
                                        textSize: 10),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: CustomSwitch(
                                      isActive: triggerEmail,
                                      onChanged: (val) =>
                                          setState(() => triggerEmail = val),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        if (userModel.userRole != "coordinator" &&
                            (userModel.userRole != "admin" ||
                                (userModel.canManageGusto ?? false))) ...[
                          _buildBoolCheckableRow(
                              "Payroll Approval",
                              updateIsADPCompleted,
                              (val) => setState(
                                  () => updateIsADPCompleted = val ?? false),
                              isADPCompleted,
                              (val) => setState(() => isADPCompleted = val)),
                          _buildBoolCheckableRow(
                              "HR Approval",
                              updateIsGustoApproved,
                              (val) => setState(
                                  () => updateIsGustoApproved = val ?? false),
                              isGustoApproved,
                              (val) => setState(() => isGustoApproved = val)),
                          _buildBoolCheckableRow(
                              "Onboard Contractor",
                              updateIsOnBoarding,
                              (val) => setState(
                                  () => updateIsOnBoarding = val ?? false),
                              isOnBoarding,
                              (val) => setState(() => isOnBoarding = val),
                              tooltipMessage:
                                  "This is only applied for Out Sourced and Third Party contractor types."),
                        ],
                        _buildBoolCheckableRow(
                            "Verify Profile",
                            updateIsApproved,
                            (val) =>
                                setState(() => updateIsApproved = val ?? false),
                            isApproved,
                            (val) => setState(() => isApproved = val)),
                        _buildBoolCheckableRow(
                            "Enable Profile",
                            updateIsActive,
                            (val) =>
                                setState(() => updateIsActive = val ?? false),
                            isActive,
                            (val) => setState(() => isActive = val)),
                        _buildBoolCheckableRow(
                            "Flag Contractor",
                            updateIsContractorFlagged,
                            (val) => setState(
                                () => updateIsContractorFlagged = val ?? false),
                            isContractorFlagged,
                            (val) => setState(() => isContractorFlagged = val),
                            disabled: (userModel.userRole == "coordinator" ||
                                    (userModel.userRole == "admin" &&
                                        !(userModel.canUnflagContractors ??
                                            false))) &&
                                isContractorFlagged,
                            tooltipMessage: (userModel.userRole ==
                                            "coordinator" ||
                                        (userModel.userRole == "admin" &&
                                            !(userModel.canUnflagContractors ??
                                                false))) &&
                                    isContractorFlagged
                                ? "This user doesn't have ability to unflag contractor"
                                : null,
                            showDivider: !(updateIsContractorFlagged &&
                                isContractorFlagged)),
                        if (updateIsContractorFlagged && isContractorFlagged)
                          Padding(
                            padding: const EdgeInsets.only(left: 32.0),
                            child: _buildTextFieldRow(
                                "Remark for Flag", _flaggedRemarkController),
                          ),
                        _buildBoolCheckableRow(
                            "Restrict Contractor",
                            updateIsContractorRestricted,
                            (val) => setState(() =>
                                updateIsContractorRestricted = val ?? false),
                            isContractorRestricted,
                            (val) =>
                                setState(() => isContractorRestricted = val),
                            disabled: (userModel.userRole == "coordinator" ||
                                    (userModel.userRole == "admin" &&
                                        !(userModel.canUnrestrictContractors ??
                                            false))) &&
                                isContractorRestricted,
                            tooltipMessage: (userModel.userRole == "coordinator" ||
                                        (userModel.userRole == "admin" &&
                                            !(userModel
                                                    .canUnrestrictContractors ??
                                                false))) &&
                                    isContractorRestricted
                                ? "This user doesn't have ability to unrestrict contractor"
                                : null,
                            showDivider: !(updateIsContractorRestricted &&
                                isContractorRestricted)),
                        if (updateIsContractorRestricted &&
                            isContractorRestricted)
                          Padding(
                            padding: const EdgeInsets.only(left: 32.0),
                            child: _buildTextFieldRow("Remark for Restrict",
                                _restrictedRemarkController),
                          ),
                        _buildBoolCheckableRow(
                            "Send Email Consent",
                            updateSendEmailConsent,
                            (val) => setState(
                                () => updateSendEmailConsent = val ?? false),
                            sendEmailConsent,
                            (val) => setState(() => sendEmailConsent = val)),
                        _buildBoolCheckableRow(
                            "Send SMS Consent",
                            updateSendSmsConsent,
                            (val) => setState(
                                () => updateSendSmsConsent = val ?? false),
                            sendSmsConsent,
                            (val) => setState(() => sendSmsConsent = val)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      onTap: () => Get.back(),
                      color: Colors.grey,
                      title: "Cancel",
                      textSize: 12,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: CustomButton(
                      onTap: _submit,
                      color: pinkColor,
                      title: "Apply",
                      textSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDividerLabel(String label) {
    return Row(
      children: [
        const Expanded(child: Divider(color: Colors.grey, thickness: 0.5)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: CustomText(text: label, textColor: pinkColor, textSize: 10),
        ),
        const Expanded(child: Divider(color: Colors.grey, thickness: 0.5)),
      ],
    );
  }

  Widget _buildBoolCheckableRow(
      String label,
      bool isSelected,
      Function(bool?) onCheckboxChanged,
      bool value,
      Function(bool) onSwitchChanged,
      {bool showDivider = true,
      bool disabled = false,
      String? tooltipMessage}) {
    return _buildCheckableRowBase(
      label,
      isSelected,
      onCheckboxChanged,
      Align(
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (tooltipMessage != null) ...[
              Tooltip(
                decoration: BoxDecoration(
                  color: blackColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: pinkColor, width: 1),
                ),
                triggerMode: TooltipTriggerMode.tap,
                message: tooltipMessage,
                child: const Icon(Icons.info, color: whiteColor, size: 20),
              ),
              const SizedBox(width: 8),
            ],
            CustomSwitch(
              isActive: value,
              disabled: disabled,
              onChanged: onSwitchChanged,
            ),
          ],
        ),
      ),
      showDivider: showDivider,
    );
  }

  Widget _buildCheckableRowBase(String label, bool isSelected,
      Function(bool?) onCheckboxChanged, Widget child,
      {bool showDivider = true}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14.0),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    onCheckboxChanged(!isSelected);
                  },
                  child: Row(
                    children: [
                      SizedBox(
                        height: 24,
                        width: 24,
                        child: IgnorePointer(
                          child: Checkbox(
                            value: isSelected,
                            onChanged: onCheckboxChanged,
                            activeColor: pinkColor,
                            checkColor: whiteColor,
                            side:
                                const BorderSide(color: whiteColor, width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CustomText(
                            text: label, textColor: whiteColor, textSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              if (isSelected)
                Expanded(
                  flex: 2,
                  child: child,
                ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(color: Colors.white24, height: 10, thickness: 0.5),
      ],
    );
  }

  Widget _buildTextFieldRow(String label, TextEditingController controller) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(text: label, textColor: whiteColor, textSize: 10),
              SizedBox(height: 0.5.h),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: whiteColor, width: 0.5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: TextField(
                  controller: controller,
                  style: const TextStyle(color: whiteColor, fontSize: 12),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: "Enter remark...",
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(color: Colors.white24, height: 10, thickness: 0.5),
      ],
    );
  }

  Future<void> _submit() async {
    if (updateIsContractorFlagged &&
        isContractorFlagged &&
        _flaggedRemarkController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please provide a remark for the flagged contractors.");
      return;
    }

    if (updateIsContractorRestricted &&
        isContractorRestricted &&
        _restrictedRemarkController.text.trim().isEmpty) {
      CustomWidgets.errorSnackBar(
          content: "Please provide a remark for the restricted contractors.");
      return;
    }

    if (updateIsContractorRestricted &&
        isContractorRestricted &&
        updateSendEmailConsent &&
        sendEmailConsent) {
      CustomWidgets.errorSnackBar(
          content: "Email won't be going to restricted contractors");
      return;
    }

    if (updateIsContractorRestricted &&
        isContractorRestricted &&
        updateSendSmsConsent &&
        sendSmsConsent) {
      CustomWidgets.errorSnackBar(
          content: "SMS won't be going to restricted contractors");
      return;
    }

    bool hasContractorChanges = updateContractorType ||
        updateIsApproved ||
        updateIsGustoApproved ||
        updateIsOnBoarding ||
        updateIsActive ||
        updateIsADPCompleted ||
        updateIsContractorFlagged ||
        updateIsContractorRestricted ||
        updateSendEmailConsent ||
        updateSendSmsConsent;

    if (!hasContractorChanges && !updatePoStatus) {
      Get.back();
      // No changes to apply
      return;
    }

    // Close the dialog immediately before starting APIs
    Get.back();
    await Future.delayed(
        const Duration(milliseconds: 300)); // wait for pop animation

    CustomWidgets.showLoader(); // Show single unified loader

    Map<String, dynamic>? contractorResult;
    Map<String, dynamic>? poResult;

    if (hasContractorChanges) {
      List<Map<String, dynamic>> payload = [];
      for (var id in _selectedIds) {
        String dbId = id;
        if (isEventMode) {
          final c = widget.eventController!.assignedContractor.value.contractors
              ?.firstWhereOrNull((element) => element.contractorId == id);
          dbId = c?.id ?? id;
        }

        Map<String, dynamic> item = {"id": dbId};
        if (updateContractorType) {
          item["contractorType"] = contractorType;
          item["triggerEmail"] = triggerEmail;
        }
        if (updateIsApproved) item["isApproved"] = isApproved;
        if (updateIsGustoApproved) item["isGustoApproved"] = isGustoApproved;
        if (updateIsOnBoarding) item["isOnBoarding"] = isOnBoarding;
        if (updateIsActive) item["isActive"] = isActive;
        if (updateIsADPCompleted) item["isADPCompleted"] = isADPCompleted;

        if (updateIsContractorFlagged) {
          item["isContractorFlagged"] = isContractorFlagged;
          if (isContractorFlagged && _flaggedRemarkController.text.isNotEmpty) {
            item["flaggedRemark"] = _flaggedRemarkController.text;
          }
        }

        if (updateIsContractorRestricted) {
          item["isContractorRestricted"] = isContractorRestricted;
          if (isContractorRestricted &&
              _restrictedRemarkController.text.isNotEmpty) {
            item["restrictedRemark"] = _restrictedRemarkController.text;
          }
        }

        if (updateSendEmailConsent) item["sendEmailConsent"] = sendEmailConsent;
        if (updateSendSmsConsent) item["sendSmsConsent"] = sendSmsConsent;

        payload.add(item);
      }

      if (isEventMode) {
        contractorResult =
            await widget.contractorController.hitBulkEditContractorsApi(
          payload: payload,
          showResultDialog: false,
          showLoader: false, // Prevent nested loaders
        );
      } else {
        await widget.contractorController
            .hitBulkEditContractorsApi(payload: payload, showLoader: false);
        CustomWidgets.hideLoader();
        return;
      }
    }

    if (isEventMode && updatePoStatus) {
      poResult = await widget.eventController!.hitBulkUpdatePOStatusApi(
        eventId: widget.eventId!,
        contractorIds: _selectedIds,
        status: poStatus,
        showResultDialog: false,
        showLoader: false, // Prevent nested loaders
      );
    }

    CustomWidgets.hideLoader(); // Hide the unified loader
    // Give navigation a tiny breather
    await Future.delayed(const Duration(milliseconds: 100));

    if (isEventMode) {
      if (hasContractorChanges && updatePoStatus) {
        await BulkEditResultsDialog.showCombined(
          contractorResult: contractorResult,
          poStatusResult: poResult,
        );
      } else if (hasContractorChanges && contractorResult != null) {
        await BulkEditResultsDialog.show(contractorResult);
      } else if (updatePoStatus && poResult != null) {
        await BulkEditResultsDialog.show(poResult);
      }

      // Refresh list after results dialog is closed
      if (hasContractorChanges) {
        widget.contractorController.getAllContractorsList.clear();
        widget.contractorController.getAllContractorsSearchList.clear();
        widget.contractorController.page.value = 1;
        widget.contractorController.hitGetAllContractorsApi();
      }
      if (updatePoStatus || hasContractorChanges) {
        widget.eventController!
            .hitGetAssignedContractorsForEventApi(widget.eventId!);
      }
    }
  }
}
