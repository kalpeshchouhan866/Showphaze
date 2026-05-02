import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';

import '../../../contractors/contractors_controlller.dart';
import '../../../../../../widgets/agreements_list_widget.dart';
import '../../../../../../widgets/custom_switch.dart';
import '../../../../../../storage/get_storage.dart';
import '../../../../../../network/model/user_model.dart';
import '../../../widget/custom_alert_dialog.dart';
// import '../../../../widget/custom_alert_dialog.dart';

class ContactInfoPopup {
  /// Shows a contact information popup menu at the tap position.
  ///
  /// [displayName] - If provided, overrides the firstName/middleName/lastName combination for the Name row.
  /// [headerActions] - Optional list of widgets (e.g., edit button, message icon) shown in the header row.
  /// [showHrApproved] - Whether to show the "HR Approved" row. Default: true.
  /// [showName] - Whether to show the "Name" row. Default: true.
  /// [showContractorType] - Whether to show the "Contractor Type" row. Default: true.
  static void show({
    required BuildContext context,
    required TapDownDetails details,
    String? firstName,
    String? lastName,
    String? middleName,
    String? preferredName,
    String? displayName,
    String? email,
    String? mobile,
    String? contractorType,
    String? contractorShowId,
    bool? isContractorFlagged,
    bool? isContractorRestricted,
    String? flaggedRemark,
    String? restrictedRemark,
    bool showHrApproved = true,
    bool showName = true,
    bool showContractorType = true,
    bool showContractorShowId = true,
    List<Widget>? headerActions,
    String? contractorId,
    String? workBookId,
    bool? isApproved,
    bool? isGustoApproved,
    bool? isADPCompleted,
    bool? isActive,
    bool isFreelanceEC = false,
    VoidCallback? onRemarkUpdated,
  }) {
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    showMenu(
      color: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      position: RelativeRect.fromRect(
        details.globalPosition & const Size(20, 20),
        Offset.zero & overlay.size,
      ),
      context: context,
      items: [
        PopupMenuItem(
          padding: EdgeInsets.zero,
          child: Container(
            width: 250,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: pinkColor, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(
                      child: CustomText(
                        text: "Contact Information",
                        textColor: whiteColor,
                        textSize: 14,
                        fontWeight: FontWeight.bold,
                        maxlines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (headerActions != null && headerActions.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: headerActions,
                      ),
                  ],
                ),
                Container(
                  height: 1,
                  color: pinkColor,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                ),
                const SizedBox(height: 8),

                // Name
                if (showName) ...[
                  _buildRichTextRow(
                    label: "Name : ",
                    value: displayName ??
                        ((firstName != null || lastName != null)
                            ? "${firstName ?? ''} ${lastName ?? ''}".trim()
                            : "N/A"),
                    isCopyable: true,
                  ),
                  const SizedBox(height: 8),
                ],

                if (preferredName != null && preferredName!.isNotEmpty) ...[
                  _buildRichTextRow(
                    label: "Preferred Name : ",
                    value: preferredName,
                    isCopyable: true,
                  ),
                  const SizedBox(height: 8),
                ],

                // HR Approved
                if (showHrApproved) ...[
                  _buildRichTextRow(
                    label: "HR Approved : ",
                    value: isGustoApproved == true ? "Approved" : "N/A",
                  ),
                  const SizedBox(height: 8),
                ],
                if (showContractorShowId) ...[
                  _buildRichTextRow(
                    label: "Contractor Id : ",
                    value: contractorShowId ?? "N/A",
                    isCopyable: true,
                  ),
                  const SizedBox(height: 8),
                ],

                if (contractorType?.toLowerCase() == '1099' ||
                    contractorType?.toLowerCase() == 'v.c.') ...[
                  _buildRichTextRow(
                    label: "WorkMarket ID : ",
                    value: (workBookId == null || workBookId.isEmpty)
                        ? "⚠ Missing ID"
                        : workBookId,
                    valueColor: (workBookId == null || workBookId.isEmpty)
                        ? orangeColor
                        : whiteColor,
                    isCopyable: true,
                  ),
                  const SizedBox(height: 8),
                ],

                // Contractor Type
                if (showContractorType) ...[
                  _buildRichTextRow(
                    label: "Contractor Type : ",
                    value: contractorType ?? "N/A",
                  ),
                  const SizedBox(height: 8),
                ],

                // Email
                _buildRichTextRow(
                  label: "Email : ",
                  value: CustomWidgets.getDisplayEmail(email).isEmpty
                      ? "⚠ Missing Information"
                      : email!,
                  valueColor: CustomWidgets.getDisplayEmail(email).isEmpty
                      ? orangeColor
                      : whiteColor,
                  isCopyable: true,
                ),
                const SizedBox(height: 8),

                // Mobile
                _buildRichTextRow(
                  label: "Mobile : ",
                  value: (mobile == null || mobile.isEmpty)
                      ? "⚠ Missing Information"
                      : CustomWidgets.formatMobileNumber(mobile),
                  valueColor: (mobile == null || mobile.isEmpty)
                      ? orangeColor
                      : whiteColor,
                  isCopyable: true,
                ),

                // Flagged Remark
                if (isContractorFlagged == true &&
                    (flaggedRemark?.isNotEmpty ?? false)) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildRichTextRow(
                          label: "Flagged Remark : ",
                          value: flaggedRemark!,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pop();
                          _showEditRemarkDialog(
                            context: context,
                            contractorId: contractorId,
                            remarkType: "flag",
                            currentRemark: flaggedRemark ?? '',
                            firstName: firstName,
                            lastName: lastName,
                            middleName: middleName,
                            displayName: displayName,
                            onRemarkUpdated: onRemarkUpdated,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4.0),
                          child: Icon(Icons.edit, color: whiteColor, size: 18),
                        ),
                      ),
                    ],
                  ),
                ],

                // Restricted Remark
                if (isContractorRestricted == true &&
                    (restrictedRemark?.isNotEmpty ?? false)) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildRichTextRow(
                          label: "Restricted Remark : ",
                          value: restrictedRemark!,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pop();
                          _showEditRemarkDialog(
                            context: context,
                            contractorId: contractorId,
                            remarkType: "restrict",
                            currentRemark: restrictedRemark ?? '',
                            firstName: firstName,
                            lastName: lastName,
                            middleName: middleName,
                            displayName: displayName,
                            onRemarkUpdated: onRemarkUpdated,
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4.0),
                          child: Icon(Icons.edit, color: whiteColor, size: 18),
                        ),
                      ),
                    ],
                  ),
                ],

                if (!isFreelanceEC &&
                    ['w2', '1099', 'v.c.']
                        .contains(contractorType?.toLowerCase())) ...[
                  const Divider(color: pinkColor, height: 24),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      _showAgreementsPopup(
                        context,
                        displayName ??
                            "${firstName ?? ''} ${lastName ?? ''}".trim(),
                        contractorId ?? "",
                        contractorType ?? "",
                      );
                    },
                    child: const Center(
                      child: CustomText(
                        text: "View Contracts",
                        textColor: pinkColor,
                        textSize: 12,
                        underline: true,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
                if (!isFreelanceEC) ...[
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      _showManageApprovalDialog(
                        context: context,
                        contractorId: contractorId ?? "",
                        contractorName: displayName ??
                            "${firstName ?? ''} ${lastName ?? ''}".trim(),
                        isGustoApproved: isGustoApproved ?? false,
                        isADPCompleted: isADPCompleted ?? false,
                        isActive: isActive ?? false,
                        isApproved: isApproved ?? false,
                        contractorType: contractorType ?? "",
                        onRemarkUpdated: onRemarkUpdated,
                      );
                    },
                    child: const Center(
                      child: CustomText(
                        text: "Manage Approval",
                        textColor: pinkColor,
                        textSize: 12,
                        underline: true,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  static void _showAgreementsPopup(BuildContext context, String contractorName,
      String contractorId, String contractorType) {
    final submittedContractorsController =
        Get.put<SubmitContractors>(SubmitContractors());

    submittedContractorsController.hitGetContractorAgreementsById(
        contractorId: contractorId);

    showDialog(
      context: Get.context!,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: blackColor,
              border: Border.all(color: pinkColor),
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CustomText(
                      text: "Accepted Agreements",
                      textColor: whiteColor,
                      textSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close, color: whiteColor),
                    ),
                  ],
                ),
                CustomText(
                  text: "Contractor: $contractorName",
                  textColor: pinkColor,
                  textSize: 12,
                ),
                const Divider(color: pinkColor, height: 24),
                // Scrollable Area
                Flexible(
                  child: SingleChildScrollView(
                    child: Obx(() {
                      // Show loading if data is being fetched
                      if (submittedContractorsController
                          .isAgreementsLoading.value) {
                        return Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 2.h),
                            child: CupertinoActivityIndicator(
                              color: whiteColor,
                              radius: 15,
                            ),
                            // const CircularProgressIndicator(
                            //   color: pinkColor,
                            // ),
                          ),
                        );
                      }

                      return AgreementsListWidget(
                        controller: submittedContractorsController,
                        contractorType: contractorType,
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 16),
                CustomStrokeBtn(
                  onTap: () => Get.back(),
                  title: "Close",
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _buildRichTextRow({
    required String label,
    required String value,
    bool isCopyable = false,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Expanded(
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: label,
                  style: const TextStyle(
                    color: pinkColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: TextStyle(
                    color: valueColor ?? whiteColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isCopyable) const SizedBox(width: 8),
        if (isCopyable)
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: value));
              CustomWidgets.successSnackBar(
                content: "Copied",
              );
            },
            child: const Icon(Icons.copy, color: whiteColor, size: 18),
          ),
      ],
    );
  }

  static void _showEditRemarkDialog({
    required BuildContext context,
    required String? contractorId,
    required String remarkType,
    required String currentRemark,
    String? firstName,
    String? lastName,
    String? middleName,
    String? displayName,
    VoidCallback? onRemarkUpdated,
  }) {
    final submittedContractorsController =
        Get.put<SubmitContractors>(SubmitContractors());
    if (contractorId == null || submittedContractorsController == null) {
      CustomWidgets.errorSnackBar(
          content: "Unable to edit remark: Missing contractor information");
      return;
    }

    TextEditingController remarkController =
        TextEditingController(text: currentRemark);

    final String contractorName = displayName ??
        ((firstName != null || lastName != null)
            ? "${firstName ?? ''}${middleName != null ? ' $middleName' : ''} ${lastName ?? ''}"
                .trim()
            : "N/A");

    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        content: Container(
          width: double.infinity,
          margin: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: blackColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: pinkColor, width: 1),
          ),
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: CustomText(
                  text: remarkType == "flag"
                      ? "Edit Flag Remark"
                      : "Edit Restrict Remark",
                  textColor: whiteColor,
                  textSize: 15,
                ),
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  const CustomText(
                    text: "Name: ",
                    textColor: whiteColor,
                    textSize: 12,
                  ),
                  Expanded(
                    child: CustomText(
                      text: contractorName,
                      textColor: greenColor,
                      textSize: 12,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              CustomTextField(
                controller: remarkController,
                hintText: "Write your message here",
                heading: "Remark:",
                maxLines: 4,
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      onTap: () {
                        Get.back();
                      },
                      color: Colors.grey,
                      title: "Close",
                      textSize: 12,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: CustomButton(
                      onTap: () async {
                        if (remarkController.text.trim().isEmpty) {
                          CustomWidgets.errorSnackBar(
                              content: "Please enter a remark");
                          return;
                        }

                        Get.back();
                        if (remarkType == "flag") {
                          await submittedContractorsController
                              .hitToggleContractorFlag(
                            id: contractorId,
                            remark: remarkController.text.trim(),
                          );
                        } else {
                          await submittedContractorsController
                              .hitToggleContractorRestrict(
                            id: contractorId,
                            remark: remarkController.text.trim(),
                          );
                        }
                        onRemarkUpdated?.call();
                      },
                      color: pinkColor,
                      title: "Update",
                      textSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void _showManageApprovalDialog({
    required BuildContext context,
    required String contractorId,
    required String contractorName,
    required bool isGustoApproved,
    required bool isADPCompleted,
    required bool isActive,
    required bool isApproved,
    required String contractorType,
    VoidCallback? onRemarkUpdated,
  }) {
    final submittedContractorsController =
        Get.put<SubmitContractors>(SubmitContractors());
    final userModel = Get.find<Storage>().restoreUserData();

    // Check permissions similar to ContractorsScreen
    final bool canManageGusto =
        userModel!.userRole == "superAdmin" || userModel.canManageGusto == true;
    final bool isCoordinator = userModel.userRole == "coordinator";
    final bool isThirdPartyOrOutsource =
        contractorType.toLowerCase() == "thirdparty" ||
            contractorType.toLowerCase() == "outsource";

    showDialog(
      context: Get.context!,
      builder: (_) {
        RxBool gustoApproved = isGustoApproved.obs;
        RxBool adpCompleted = isADPCompleted.obs;
        RxBool approved = isApproved.obs;
        RxBool active = isActive.obs;

        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          backgroundColor: Colors.transparent,
          content: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: blackColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: pinkColor, width: 1),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CustomText(
                  text: "Manage Approval",
                  textColor: whiteColor,
                  textSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                const SizedBox(height: 16),
                const Divider(color: pinkColor, height: 1),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F0F0F),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: whiteColor.withOpacity(0.1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: "Contractor Name",
                        textColor: whiteColor.withOpacity(0.5),
                        textSize: 12,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          CustomText(
                            text: contractorName.toLowerCase(),
                            textColor: whiteColor,
                            textSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          const SizedBox(width: 8),
                          CustomText(
                            text: "($contractorType)",
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CustomText(
                      text: "Payroll Approval",
                      textColor: whiteColor,
                      textSize: 14,
                    ),
                    Obx(() => CustomSwitch(
                          isActive: adpCompleted.value,
                          disabled: isCoordinator,
                          onChanged: (value) {
                            if (!canManageGusto) {
                              // Assuming same permission as Gusto for now
                              CustomWidgets.errorSnackBar(
                                  content:
                                      "You don't have permission to manage Payroll status.");
                              return;
                            }
                            if (isThirdPartyOrOutsource) {
                              CustomWidgets.errorSnackBar(
                                  content:
                                      "Payroll status is not applicable for this contractor type.");
                              return;
                            }

                            submittedContractorsController.hitToggleADP(
                                value: contractorId);
                            adpCompleted.value = value;
                            onRemarkUpdated?.call();
                          },
                        )),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CustomText(
                      text: "HR Approved",
                      textColor: whiteColor,
                      textSize: 14,
                    ),
                    Obx(() => CustomSwitch(
                          isActive: gustoApproved.value,
                          disabled: isCoordinator,
                          onChanged: (value) {
                            if (!canManageGusto) {
                              CustomWidgets.errorSnackBar(
                                  content:
                                      "You don't have permission to manage HR approval.");
                              return;
                            }
                            if (isThirdPartyOrOutsource) {
                              CustomWidgets.errorSnackBar(
                                  content:
                                      "HR approval is not applicable for this contractor type.");
                              return;
                            }
                            if (!isApproved) {
                              CustomWidgets.errorSnackBar(
                                  content:
                                      "You have to verify contractor first.");
                              return;
                            }
                            if (contractorType.isEmpty ||
                                contractorType.toLowerCase() == 'na') {
                              CustomWidgets.errorSnackBar(
                                  content:
                                      "You have to assign contractor type first.");
                              return;
                            }

                            CustomAlertDialog.showAlertDialog(
                              onTap: () async {
                                Get.back();
                                await submittedContractorsController
                                    .hitToggleGustoContractor(
                                        value: contractorId);
                                gustoApproved.value = value;
                                onRemarkUpdated?.call();
                              },
                              title: "Alert!",
                              subTitle:
                                  "Are you sure you want to ${value ? "approve" : "unapprove"} $contractorName?",
                              btnText: "Proceed",
                            );
                          },
                        )),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CustomText(
                      text: "Verify Profile",
                      textColor: whiteColor,
                      textSize: 14,
                    ),
                    Obx(() => CustomSwitch(
                          isActive: approved.value,
                          onChanged: (value) {
                            CustomAlertDialog.showAlertDialog(
                              onTap: () async {
                                Get.back();
                                await submittedContractorsController
                                    .hitUpdateContractorsIsApproveApi(
                                        id: contractorId);
                                approved.value = value;
                                onRemarkUpdated?.call();
                              },
                              title: "Alert!",
                              subTitle:
                                  "Are you sure you want to ${value ? "verify" : "unverify"} $contractorName?",
                              btnText: "Proceed",
                            );
                          },
                        )),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CustomText(
                      text: "Enable Profile",
                      textColor: whiteColor,
                      textSize: 14,
                    ),
                    Obx(() => CustomSwitch(
                          isActive: active.value,
                          onChanged: (value) {
                            CustomAlertDialog.showAlertDialog(
                              onTap: () async {
                                Get.back();
                                await submittedContractorsController
                                    .hitUpdateContractorsIsActiveApi(
                                        id: contractorId, value: value);
                                active.value = value;
                                onRemarkUpdated?.call();
                              },
                              title: "Alert!",
                              subTitle:
                                  "Are you sure you want to ${value ? "enable" : "disable"} $contractorName?",
                              btnText: "Proceed",
                            );
                          },
                        )),
                  ],
                ),
                const SizedBox(height: 30),
                CustomStrokeBtn(
                  onTap: () => Get.back(),
                  title: "Close",
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
