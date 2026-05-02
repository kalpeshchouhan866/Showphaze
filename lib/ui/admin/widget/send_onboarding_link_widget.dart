import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/user_model.dart';
import 'package:showphaze/storage/get_storage.dart';
import 'package:showphaze/ui/admin/onboarding_links/controller/onboarding_links_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_switch.dart';

class SendOnboardingLinkWidget extends StatelessWidget {
  final String? contractorType;
  final bool sendOnboardingLink;
  final Function(bool?) onChanged;

  // Customization props
  final EdgeInsetsGeometry padding;
  final double textSize;
  final double linkMessageTextSize;
  final bool useCheckbox;
  final bool showDivider;
  final Widget? customRowLayout;

  const SendOnboardingLinkWidget({
    super.key,
    required this.contractorType,
    required this.sendOnboardingLink,
    required this.onChanged,
    this.padding = const EdgeInsets.only(top: 8.0),
    this.textSize = 12.0,
    this.linkMessageTextSize = 16.0,
    this.useCheckbox = true,
    this.showDivider = false,
    this.customRowLayout,
  });

  @override
  Widget build(BuildContext context) {
    if (contractorType == null || contractorType == 'w2') {
      return const SizedBox();
    }

    final OnboardingLinksController onboardingLinksController =
        Get.put(OnboardingLinksController());
    final UserModel userModel =
        Get.find<Storage>().restoreUserData() ?? UserModel();

    return Obx(() {
      var linkData = onboardingLinksController.contractorTypeLinks
          .firstWhereOrNull(
              (element) => element.contractorType == contractorType);
      bool hasLink = linkData?.link.isNotEmpty ?? false;

      bool showAddLinkMessage = false;
      bool showContactPayrollMessage = false;

      if (userModel.userRole == "admin") {
        if (userModel.canManageGusto == true) {
          if (userModel.addAdpLink == true) {
            showAddLinkMessage = true;
          } else {
            showContactPayrollMessage = true;
          }
        }
      } else {
        showAddLinkMessage = true;
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!hasLink && userModel.userRole != "FreelanceEC") ...[
            if (showAddLinkMessage)
              Padding(
                padding: padding,
                child: InkWell(
                  onTap: () {
                    if (Get.isDialogOpen == true ||
                        Get.isBottomSheetOpen == true) {
                      Navigator.pop(context);
                    }
                    Get.toNamed('/adminOnboardingLinksScreen');
                  },
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              'No onboarding link is currently set up for this contractor type. ',
                          style: TextStyle(
                            color: whiteColor,
                            fontSize: linkMessageTextSize,
                            fontFamily: 'Kanit',
                          ),
                        ),
                        TextSpan(
                          text: 'Click here',
                          style: TextStyle(
                            color: pinkColor,
                            fontSize: linkMessageTextSize,
                            decoration: TextDecoration.underline,
                            decorationColor: pinkColor,
                            fontFamily: 'Kanit',
                          ),
                        ),
                        TextSpan(
                          text: ' to add.',
                          style: TextStyle(
                            color: whiteColor,
                            fontSize: linkMessageTextSize,
                            fontFamily: 'Kanit',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (showContactPayrollMessage)
              Padding(
                padding: padding,
                child: CustomText(
                  text:
                      "No onboarding link is currently set up for this contractor type. Please contact payroll to add/update links.",
                  textColor: whiteColor,
                  textSize:
                      linkMessageTextSize == 16.0 ? 12.0 : linkMessageTextSize,
                ),
              ),
          ],
          if (hasLink &&
              (userModel.userRole != "admin" ||
                  userModel.canManageGusto == true))
            Padding(
              padding: EdgeInsets.only(
                  left: padding.horizontal / 2,
                  top: useCheckbox ? padding.vertical / 2 : 14.0,
                  bottom: useCheckbox
                      ? 0.0
                      : (padding is EdgeInsets
                          ? (padding as EdgeInsets).bottom
                          : 8.0)),
              child: customRowLayout ??
                  Row(
                    children: [
                      if (useCheckbox) ...[
                        Checkbox(
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          value: sendOnboardingLink,
                          activeColor: pinkColor,
                          side: const BorderSide(color: whiteColor),
                          onChanged: onChanged,
                        ),
                        Expanded(
                          child: CustomText(
                            text: "Send an onboarding link to contractor",
                            textColor: whiteColor,
                            textSize: textSize,
                          ),
                        ),
                      ] else ...[
                        Expanded(
                          flex: 3,
                          child: CustomText(
                              text: "Send Onboarding Link",
                              textColor: whiteColor,
                              textSize: textSize),
                        ),
                        Expanded(
                          flex: 2,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: CustomSwitch(
                              isActive: sendOnboardingLink,
                              onChanged: (val) => onChanged(val ?? false),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
            ),
          if (showDivider)
            const Divider(color: Colors.white24, height: 10, thickness: 0.5),
        ],
      );
    });
  }
}
