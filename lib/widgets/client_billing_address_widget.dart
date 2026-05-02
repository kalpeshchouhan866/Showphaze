import 'package:flutter/material.dart';
import 'package:showphaze/widgets/client_company_and_billing_widget/billing_contact_profile_chip.dart';
import 'package:showphaze/widgets/client_company_and_billing_widget/build_billing_form_widget.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class ClientBillingAddressWidget extends StatefulWidget {
  final List<Map<String, String>> estimateProfiles;
  final List<Map<String, String>> depositInvoiceProfiles;
  final List<Map<String, String>> invoiceProfiles;
  final TextEditingController coiAddressController;
  final TextEditingController billingFullNameController;
  final TextEditingController billingEmailController;
  final TextEditingController billingPhoneController;

  const ClientBillingAddressWidget(
      {super.key,
      required this.estimateProfiles,
      required this.depositInvoiceProfiles,
      required this.invoiceProfiles,
      required this.coiAddressController,
      required this.billingFullNameController,
      required this.billingEmailController,
      required this.billingPhoneController});

  @override
  State<ClientBillingAddressWidget> createState() =>
      _ClientBillingAddressWidgetState();
}

class _ClientBillingAddressWidgetState
    extends State<ClientBillingAddressWidget> {
  bool showAddToAllForm = false;
  bool showEstimateForm = false;
  bool showDepositInvoiceForm = false;
  bool showInvoiceForm = false;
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CustomText(
                text: "Billing Informations:",
                textColor: pinkColor,
                textSize: 13,
                fontWeight: FontWeight.w400,
              ),
              customAddButton(
                text: "Add to all",
                onTap: () {
                  setState(() {
                    showAddToAllForm = !showAddToAllForm;
                    if (showAddToAllForm) {
                      // Clear form when opening
                      widget.billingFullNameController.clear();
                      widget.billingEmailController.clear();
                      widget.billingPhoneController.clear();
                    }
                  });
                },
              ),
            ],
          ),

          // Add to all form
          if (showAddToAllForm) ...[
            SizedBox(height: 1.h),
            BuildBillingFormWidget(
                billingFullNameController: widget.billingFullNameController,
                billingEmailController: widget.billingEmailController,
                billingPhoneController: widget.billingPhoneController,
                onConfirm: () {
                  if (widget.billingFullNameController.text.trim().isEmpty) {
                    CustomWidgets.errorSnackBar(
                        content: "Please enter full name");
                    return;
                  }
                  if (widget.billingEmailController.text.trim().isEmpty) {
                    CustomWidgets.errorSnackBar(content: "Please enter email");
                    return;
                  }
                  if (!CustomWidgets.validateEmail(
                      widget.billingEmailController.text.trim())) {
                    CustomWidgets.errorSnackBar(
                        content: "Please enter valid email");
                    return;
                  }
                  if (widget.billingPhoneController.text.trim().isEmpty) {
                    CustomWidgets.errorSnackBar(
                        content: "Please enter phone number");
                    return;
                  }

                  // Add to all sections
                  Map<String, String> profile = {
                    'name': widget.billingFullNameController.text.trim(),
                    'email': CustomWidgets.sanitizeEmail(
                        widget.billingEmailController.text),
                    'phone': widget.billingPhoneController.text.trim(),
                  };

                  setState(() {
                    widget.estimateProfiles.add(profile);
                    widget.depositInvoiceProfiles.add(profile);
                    widget.invoiceProfiles.add(profile);
                    showAddToAllForm = false;
                    widget.billingFullNameController.clear();
                    widget.billingEmailController.clear();
                    widget.billingPhoneController.clear();
                  });
                },
                onCancel: () {
                  setState(() {
                    showAddToAllForm = false;
                    widget.billingFullNameController.clear();
                    widget.billingEmailController.clear();
                    widget.billingPhoneController.clear();
                  });
                })
          ],

          SizedBox(
            height: 2.h,
          ),
          billingTextFields(
              "Estimate Profile",
              widget.estimateProfiles,
              () {
                setState(() {
                  showEstimateForm = !showEstimateForm;
                  if (showEstimateForm) {
                    widget.billingFullNameController.clear();
                    widget.billingEmailController.clear();
                    widget.billingPhoneController.clear();
                  }
                });
              },
              showEstimateForm,
              (index) {
                setState(() {
                  widget.estimateProfiles.removeAt(index);
                });
              }),
          SizedBox(
            height: 1.h,
          ),
          billingTextFields(
              "Deposit Invoice Profile",
              widget.depositInvoiceProfiles,
              () {
                setState(() {
                  showDepositInvoiceForm = !showDepositInvoiceForm;
                  if (showDepositInvoiceForm) {
                    widget.billingFullNameController.clear();
                    widget.billingEmailController.clear();
                    widget.billingPhoneController.clear();
                  }
                });
              },
              showDepositInvoiceForm,
              (index) {
                setState(() {
                  widget.depositInvoiceProfiles.removeAt(index);
                });
              }),
          SizedBox(
            height: 1.h,
          ),
          billingTextFields(
              "Invoice Profile",
              widget.invoiceProfiles,
              () {
                setState(() {
                  showInvoiceForm = !showInvoiceForm;
                  if (showInvoiceForm) {
                    widget.billingFullNameController.clear();
                    widget.billingEmailController.clear();
                    widget.billingPhoneController.clear();
                  }
                });
              },
              showInvoiceForm,
              (index) {
                setState(() {
                  widget.invoiceProfiles.removeAt(index);
                });
              }),
        ],
      ),
    );
  }

  Widget billingTextFields(
    String title,
    List<Map<String, String>> profiles,
    VoidCallback onAddTap,
    bool showForm,
    Function(int) onRemove,
  ) {
    // Determine which profile list this is for
    bool isEstimate = title == "Estimate Profile";
    bool isDepositInvoice = title == "Deposit Invoice Profile";
    bool isInvoice = title == "Invoice Profile";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(
              text: "$title:",
              textSize: 11,
              textColor: whiteColor,
            ),
            customAddButton(text: "Add", onTap: onAddTap)
          ],
        ),
        SizedBox(
          height: 1.h,
        ),

        // Show form if active
        if (showForm) ...[
          BuildBillingFormWidget(
            billingFullNameController: widget.billingFullNameController,
            billingEmailController: widget.billingEmailController,
            billingPhoneController: widget.billingPhoneController,
            onConfirm: () {
              if (widget.billingFullNameController.text.trim().isEmpty) {
                CustomWidgets.errorSnackBar(content: "Please enter full name");
                return;
              }
              if (widget.billingEmailController.text.trim().isEmpty) {
                CustomWidgets.errorSnackBar(content: "Please enter email");
                return;
              }
              if (!CustomWidgets.validateEmail(
                  widget.billingEmailController.text.trim())) {
                CustomWidgets.errorSnackBar(
                    content: "Please enter valid email");
                return;
              }
              if (widget.billingPhoneController.text.trim().isEmpty) {
                CustomWidgets.errorSnackBar(
                    content: "Please enter phone number");
                return;
              }

              // Add to specific section
              Map<String, String> profile = {
                'name': widget.billingFullNameController.text.trim(),
                'email': CustomWidgets.sanitizeEmail(
                    widget.billingEmailController.text),
                'phone': widget.billingPhoneController.text.trim(),
              };

              setState(() {
                if (isEstimate) {
                  widget.estimateProfiles.add(profile);
                  showEstimateForm = false;
                } else if (isDepositInvoice) {
                  widget.depositInvoiceProfiles.add(profile);
                  showDepositInvoiceForm = false;
                } else if (isInvoice) {
                  widget.invoiceProfiles.add(profile);
                  showInvoiceForm = false;
                }
                widget.billingFullNameController.clear();
                widget.billingEmailController.clear();
                widget.billingPhoneController.clear();
              });
            },
            onCancel: () {
              setState(() {
                if (isEstimate) {
                  showEstimateForm = false;
                } else if (isDepositInvoice) {
                  showDepositInvoiceForm = false;
                } else if (isInvoice) {
                  showInvoiceForm = false;
                }
                widget.billingFullNameController.clear();
                widget.billingEmailController.clear();
                widget.billingPhoneController.clear();
              });
            },
          ),
          SizedBox(height: 1.h),
        ],

        // Display profiles or "No profile added" message
        if (profiles.isEmpty)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: darkGreen,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: dimGray),
            ),
            child: CustomText(
              text: "No $title Added",
              textColor: whiteColor,
              textSize: 11,
            ),
          )
        else
          BillingContactProfileChip(
            profiles: profiles,
            onRemove: (index) => onRemove(index),
          )
        // Wrap(
        //   spacing: 8,
        //   runSpacing: 8,
        //   children: profiles.asMap().entries.map((entry) {
        //     int index = entry.key;
        //     Map<String, String> profile = entry.value;
        //     return InkWell(
        //       onTapDown: (details) {
        //         showMenu(
        //           color: blackColor,
        //           context: Get.context!,
        //           shape: RoundedRectangleBorder(
        //             borderRadius: BorderRadius.circular(8),
        //             side: const BorderSide(color: pinkColor, width: 1.5),
        //           ),
        //           position: RelativeRect.fromLTRB(
        //               details.globalPosition.dx,
        //               details.globalPosition.dy,
        //               details.globalPosition.dx,
        //               details.globalPosition.dy),
        //           items: [
        //             PopupMenuItem(
        //               height: 0,
        //               enabled: false,
        //               child: ListTile(
        //                 horizontalTitleGap: 0,
        //                 minTileHeight: 0,
        //                 title: Row(
        //                   children: [
        //                     CustomText(
        //                       text: "Name:",
        //                       textSize: 10,
        //                       textColor: pinkColor,
        //                     ),
        //                     SizedBox(width: 2.w),
        //                     CustomText(
        //                       text: profile['name'] ?? '',
        //                       textSize: 10,
        //                       textColor: whiteColor,
        //                     ),
        //                   ],
        //                 ),
        //               ),
        //             ),
        //             PopupMenuItem(
        //               height: 0,
        //               enabled: false,
        //               child: ListTile(
        //                 horizontalTitleGap: 0,
        //                 minTileHeight: 0,
        //                 title: Row(
        //                   children: [
        //                     CustomText(
        //                       text: "Phone:",
        //                       textSize: 10,
        //                       textColor: pinkColor,
        //                     ),
        //                     SizedBox(width: 2.w),
        //                     CustomText(
        //                       text: profile['phone'] ?? '',
        //                       textSize: 10,
        //                       textColor: whiteColor,
        //                     ),
        //                   ],
        //                 ),
        //               ),
        //             ),
        //             PopupMenuItem(
        //               height: 0,
        //               enabled: false,
        //               child: ListTile(
        //                 horizontalTitleGap: 0,
        //                 minTileHeight: 0,
        //                 title: Row(
        //                   children: [
        //                     CustomText(
        //                       text: "Email:",
        //                       textSize: 10,
        //                       textColor: pinkColor,
        //                     ),
        //                     SizedBox(width: 2.w),
        //                     CustomText(
        //                       text: profile['email'] ?? '',
        //                       textSize: 10,
        //                       textColor: whiteColor,
        //                     ),
        //                   ],
        //                 ),
        //               ),
        //             ),
        //           ],
        //         );
        //       },
        //       child: Container(
        //         padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        //         decoration: BoxDecoration(
        //           color: pinkColor,
        //           borderRadius: BorderRadius.circular(6),
        //           border: Border.all(color: pinkColor),
        //         ),
        //         child: Row(
        //           mainAxisSize: MainAxisSize.min,
        //           children: [
        //             CustomText(
        //               text: profile['name'] ?? '',
        //               textColor: whiteColor,
        //               textSize: 10,
        //             ),
        //             SizedBox(width: 6),
        //             InkWell(
        //               onTap: () => onRemove(index),
        //               child: Icon(
        //                 Icons.close,
        //                 color: whiteColor,
        //                 size: 16,
        //               ),
        //             ),
        //           ],
        //         ),
        //       ),
        //     );
        //   }).toList(),
        // ),
      ],
    );
  }

  Widget customAddButton({required String text, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: pinkColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(
              Icons.add,
              color: whiteColor,
              size: 18,
            ),
            CustomText(
              text: text,
              textColor: whiteColor,
              textSize: 12,
            ),
          ],
        ),
      ),
    );
  }
}
