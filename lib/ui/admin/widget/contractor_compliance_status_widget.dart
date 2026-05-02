import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/widgets/colors.dart';

import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class ContractorComplianceStatusWidget extends StatelessWidget {
  final dynamic model;
  final double? fontSize;
  const ContractorComplianceStatusWidget(
      {Key? key, required this.model, this.fontSize})
      : super(key: key);

  void _showCompliancePopup({
    required BuildContext context,
    required TapDownDetails details,
    required bool isPersonalInfo,
    required String? workMarketId,
    required bool showWorkMarketId,
    required bool isSmsConsent,
    required bool isSmsConsentThroughSms,
    required bool isAgreementAccepted,
    required bool isRoleInformationAdded,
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
                _buildComplianceRow("Personal Information", isPersonalInfo),
                if (showWorkMarketId) ...[
                  SizedBox(height: 1.h),
                  _buildWorkMarketIdRow(workMarketId),
                ],
                SizedBox(height: 1.h),
                _buildComplianceRow(
                    "Role Information Added", isRoleInformationAdded),
                SizedBox(height: 1.h),
                _buildComplianceRow("SMS Consent", isSmsConsent),
                SizedBox(height: 1.h),
                _buildComplianceRow(
                    "SMS Consent Through SMS", isSmsConsentThroughSms),
                SizedBox(height: 1.h),
                _buildComplianceRow("Agreement Accepted", isAgreementAccepted),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildComplianceRow(String title, bool isCompleted) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: CustomText(
            text: title,
            textColor: whiteColor,
            textSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(width: 2.w),
        Icon(
          isCompleted ? Icons.check : Icons.close,
          color: isCompleted ? greenColor : redColor,
          size: 16,
        )
      ],
    );
  }

  Widget _buildWorkMarketIdRow(String? id) {
    final hasId = id != null && id.isNotEmpty;
    return Row(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Expanded(
          child: CustomText(
            text: "WorkMarket ID",
            textColor: whiteColor,
            textSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(width: 2.w),
        hasId
            ? Icon(
                Icons.check,
                color: greenColor,
                size: 16,
              )
            : const Icon(
                Icons.close,
                color: redColor,
                size: 16,
              ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isPersonalInfo = model.isPersonalInformationAdded ?? false;
    String? workMarketId = model.workBookId as String?;
    bool isSmsConsent = model.smsPermissionStatus ?? false;
    bool isSmsConsentThroughSms = model.smsConsentStatusBySms ?? false;
    bool isAgreementAccepted = model.isAgreementAccepted ?? false;
    bool isRoleInformationAdded = model.isRoleInformationAdded ?? false;

    // WorkMarket ID only applies to 1099 and V.C. contractor types
    final String? contractorType =
        (model.contractorType as String?)?.toLowerCase();
    final bool showWorkMarketId =
        contractorType == '1099' || contractorType == 'v.c.';
    final bool workMarketIdOk =
        !showWorkMarketId || (workMarketId != null && workMarketId.isNotEmpty);

    bool isCompleted = isPersonalInfo &&
        isSmsConsent &&
        isSmsConsentThroughSms &&
        workMarketIdOk &&
        isAgreementAccepted &&
        isRoleInformationAdded;

    final userRole = Get.find<Storage>().restoreUserData().userRole;
    final bool isContractorUser = userRole == 'contractor';

    if (isContractorUser) {
      if (isCompleted) {
        return const SizedBox.shrink();
      }
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (details) {
          _showCompliancePopup(
            context: context,
            details: details,
            isPersonalInfo: isPersonalInfo,
            workMarketId: workMarketId,
            showWorkMarketId: showWorkMarketId,
            isSmsConsent: isSmsConsent,
            isSmsConsentThroughSms: isSmsConsentThroughSms,
            isAgreementAccepted: isAgreementAccepted,
            isRoleInformationAdded: isRoleInformationAdded,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: outSourceContainerColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomText(
                text: "Onboarding Incomplete!!",
                textColor: outSourceTextColor,
                textSize: fontSize ?? (isTab() ? 10 : 9),
                fontWeight: FontWeight.w600,
              ),
              SizedBox(width: 2.w),
              Icon(
                Icons.info_outline,
                color: outSourceTextColor,
                size: 16,
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomText(
          text: "Status:",
          textColor: model.isContractorRestricted == true
              ? restrictedColor
              : (model.isContractorFlagged ?? false)
                  ? flaggedColor
                  : whiteColor,
          fontWeight: FontWeight.w400,
          textSize: fontSize ?? (isTab() ? 10 : 9),
        ),
        SizedBox(width: 1.w),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            _showCompliancePopup(
              context: context,
              details: details,
              isPersonalInfo: isPersonalInfo,
              workMarketId: workMarketId,
              showWorkMarketId: showWorkMarketId,
              isSmsConsent: isSmsConsent,
              isSmsConsentThroughSms: isSmsConsentThroughSms,
              isAgreementAccepted: isAgreementAccepted,
              isRoleInformationAdded: isRoleInformationAdded,
            );
          },
          child: CustomText(
            text: isCompleted ? "Completed" : "Pending",
            textColor: isCompleted ? greenColor : complianceYellow,
            textSize: fontSize ?? (isTab() ? 10 : 9),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
