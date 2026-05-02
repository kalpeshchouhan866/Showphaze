import 'package:flutter/material.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:showphaze/widgets/client_company_and_billing_widget/billing_contact_profile_chip.dart';
import 'package:showphaze/widgets/client_company_and_billing_widget/build_billing_form_widget.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class AddressAndBillingSection extends StatefulWidget {
  final bool isCOIAddressEnable;
  final Function(bool) onCOIAddressChanged;

  final bool isBillingAddressEnable;
  final Function(bool) onBillingAddressChanged;

  final TextEditingController coiAddressController;
  final String googleAPIKey;

  // Billing profiles
  final List<Map<String, String>> estimateProfiles;
  final List<Map<String, String>> depositInvoiceProfiles;
  final List<Map<String, String>> invoiceProfiles;

  final Function(List<Map<String, String>>) onEstimateProfilesChanged;
  final Function(List<Map<String, String>>) onDepositInvoiceProfilesChanged;
  final Function(List<Map<String, String>>) onInvoiceProfilesChanged;

  final bool isCheckboxesDisabled;

  const AddressAndBillingSection({
    super.key,
    required this.isCOIAddressEnable,
    required this.onCOIAddressChanged,
    required this.isBillingAddressEnable,
    required this.onBillingAddressChanged,
    required this.coiAddressController,
    required this.googleAPIKey,
    required this.estimateProfiles,
    required this.depositInvoiceProfiles,
    required this.invoiceProfiles,
    required this.onEstimateProfilesChanged,
    required this.onDepositInvoiceProfilesChanged,
    required this.onInvoiceProfilesChanged,
    this.isCheckboxesDisabled = false,
  });

  @override
  State<AddressAndBillingSection> createState() =>
      _AddressAndBillingSectionState();
}

class _AddressAndBillingSectionState extends State<AddressAndBillingSection> {
  late TextEditingController _billingFullNameController;
  late TextEditingController _billingEmailController;
  late TextEditingController _billingPhoneController;

  bool showAddToAllForm = false;
  bool showEstimateForm = false;
  bool showDepositInvoiceForm = false;
  bool showInvoiceForm = false;

  @override
  void initState() {
    super.initState();
    _billingFullNameController = TextEditingController();
    _billingEmailController = TextEditingController();
    _billingPhoneController = TextEditingController();
  }

  @override
  void dispose() {
    _billingFullNameController.dispose();
    _billingEmailController.dispose();
    _billingPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // COI Address Checkbox
        Row(
          children: [
            Checkbox(
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              value: widget.isCOIAddressEnable,
              activeColor: pinkColor,
              side: BorderSide(color: whiteColor),
              onChanged: widget.isCheckboxesDisabled
                  ? null
                  : (value) => widget.onCOIAddressChanged(value ?? false),
            ),
            Expanded(
              child: CustomText(
                text: "Use same address for COI as company Address",
                textColor: whiteColor,
                textSize: 12,
              ),
            ),
          ],
        ),

        if (!widget.isCOIAddressEnable) ...[
          SizedBox(height: 1.h),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "COI Address",
                style: TextStyle(
                  color: whiteColor,
                  fontWeight: FontWeight.w300,
                  fontSize: 12.sp,
                ),
              ),
              SizedBox(height: 0.5.h),
              GooglePlaceAutoCompleteTextField(
                boxDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: whiteColor),
                ),
                isCrossBtnShown: false,
                textEditingController: widget.coiAddressController,
                googleAPIKey: widget.googleAPIKey,
                textInputAction: TextInputAction.next,
                inputDecoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: "Type COI address",
                  hintStyle: TextStyle(
                    color: Colors.grey,
                    fontSize: isTab() ? 8.sp : 12.sp,
                    fontWeight: FontWeight.w400,
                  ),
                  constraints: const BoxConstraints(maxHeight: 48),
                ),
                containerHorizontalPadding: 15,
                textStyle: TextStyle(
                  color: whiteColor,
                  fontSize: isTab() ? 8.sp : 12.sp,
                  fontWeight: FontWeight.w400,
                ),
                debounceTime: 800,
                isLatLngRequired: true,
                getPlaceDetailWithLatLng: (prediction) async {
                  widget.coiAddressController.text =
                      prediction.description ?? '';
                },
                itemClick: (prediction) {
                  widget.coiAddressController.selection =
                      TextSelection.fromPosition(
                    TextPosition(
                        offset: widget.coiAddressController.text.length),
                  );
                },
              ),
            ],
          ),
        ],

        SizedBox(height: 1.h),

        // Billing Information Checkbox
        Row(
          children: [
            Checkbox(
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              value: widget.isBillingAddressEnable,
              activeColor: pinkColor,
              side: BorderSide(color: whiteColor),
              onChanged: widget.isCheckboxesDisabled
                  ? null
                  : (value) => widget.onBillingAddressChanged(value ?? false),
            ),
            Expanded(
              child: CustomText(
                text: "Use contact information as Billing information",
                textColor: whiteColor,
                textSize: 12,
              ),
            ),
          ],
        ),

        if (!widget.isBillingAddressEnable) ...[
          SizedBox(height: 1.h),
          Container(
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
                    CustomText(
                      text: "Billing Informations:",
                      textColor: pinkColor,
                      textSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                    _buildAddButton(
                      text: "Add to all",
                      onTap: () {
                        setState(() {
                          showAddToAllForm = !showAddToAllForm;
                          if (showAddToAllForm) _clearBillingControllers();
                        });
                      },
                    ),
                  ],
                ),
                if (showAddToAllForm) ...[
                  SizedBox(height: 1.h),
                  BuildBillingFormWidget(
                    billingFullNameController: _billingFullNameController,
                    billingEmailController: _billingEmailController,
                    billingPhoneController: _billingPhoneController,
                    onConfirm: () {
                      final profile = _validateAndGetProfile();
                      if (profile != null) {
                        setState(() {
                          widget.onEstimateProfilesChanged(
                              [...widget.estimateProfiles, profile]);
                          widget.onDepositInvoiceProfilesChanged(
                              [...widget.depositInvoiceProfiles, profile]);
                          widget.onInvoiceProfilesChanged(
                              [...widget.invoiceProfiles, profile]);
                          showAddToAllForm = false;
                          _clearBillingControllers();
                        });
                      }
                    },
                    onCancel: () {
                      setState(() {
                        showAddToAllForm = false;
                        _clearBillingControllers();
                      });
                    },
                  ),
                  // _buildBillingForm(
                  //   onConfirm: () {
                  //     final profile = _validateAndGetProfile();
                  //     if (profile != null) {
                  //       setState(() {
                  //         widget.onEstimateProfilesChanged(
                  //             [...widget.estimateProfiles, profile]);
                  //         widget.onDepositInvoiceProfilesChanged(
                  //             [...widget.depositInvoiceProfiles, profile]);
                  //         widget.onInvoiceProfilesChanged(
                  //             [...widget.invoiceProfiles, profile]);
                  //         showAddToAllForm = false;
                  //         _clearBillingControllers();
                  //       });
                  //     }
                  //   },
                  //   onCancel: () {
                  //     setState(() {
                  //       showAddToAllForm = false;
                  //       _clearBillingControllers();
                  //     });
                  //   },
                  // ),
                ],
                SizedBox(height: 2.h),
                _buildProfileSection(
                  title: "Estimate Profile",
                  profiles: widget.estimateProfiles,
                  showForm: showEstimateForm,
                  onAddTap: () => setState(() {
                    showEstimateForm = !showEstimateForm;
                    if (showEstimateForm) _clearBillingControllers();
                  }),
                  onConfirm: () {
                    final profile = _validateAndGetProfile();
                    if (profile != null) {
                      setState(() {
                        widget.onEstimateProfilesChanged(
                            [...widget.estimateProfiles, profile]);
                        showEstimateForm = false;
                        _clearBillingControllers();
                      });
                    }
                  },
                  onCancel: () => setState(() {
                    showEstimateForm = false;
                    _clearBillingControllers();
                  }),
                  onRemove: (index) {
                    final updated = List.of(widget.estimateProfiles)
                      ..removeAt(index);
                    widget.onEstimateProfilesChanged(updated);
                  },
                ),
                SizedBox(height: 1.h),
                _buildProfileSection(
                  title: "Deposit Invoice Profile",
                  profiles: widget.depositInvoiceProfiles,
                  showForm: showDepositInvoiceForm,
                  onAddTap: () => setState(() {
                    showDepositInvoiceForm = !showDepositInvoiceForm;
                    if (showDepositInvoiceForm) _clearBillingControllers();
                  }),
                  onConfirm: () {
                    final profile = _validateAndGetProfile();
                    if (profile != null) {
                      setState(() {
                        widget.onDepositInvoiceProfilesChanged(
                            [...widget.depositInvoiceProfiles, profile]);
                        showDepositInvoiceForm = false;
                        _clearBillingControllers();
                      });
                    }
                  },
                  onCancel: () => setState(() {
                    showDepositInvoiceForm = false;
                    _clearBillingControllers();
                  }),
                  onRemove: (index) {
                    final updated = List.of(widget.depositInvoiceProfiles)
                      ..removeAt(index);
                    widget.onDepositInvoiceProfilesChanged(updated);
                  },
                ),
                SizedBox(height: 1.h),
                _buildProfileSection(
                  title: "Invoice Profile",
                  profiles: widget.invoiceProfiles,
                  showForm: showInvoiceForm,
                  onAddTap: () => setState(() {
                    showInvoiceForm = !showInvoiceForm;
                    if (showInvoiceForm) _clearBillingControllers();
                  }),
                  onConfirm: () {
                    final profile = _validateAndGetProfile();
                    if (profile != null) {
                      setState(() {
                        widget.onInvoiceProfilesChanged(
                            [...widget.invoiceProfiles, profile]);
                        showInvoiceForm = false;
                        _clearBillingControllers();
                      });
                    }
                  },
                  onCancel: () => setState(() {
                    showInvoiceForm = false;
                    _clearBillingControllers();
                  }),
                  onRemove: (index) {
                    final updated = List.of(widget.invoiceProfiles)
                      ..removeAt(index);
                    widget.onInvoiceProfilesChanged(updated);
                  },
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _clearBillingControllers() {
    _billingFullNameController.clear();
    _billingEmailController.clear();
    _billingPhoneController.clear();
  }

  Map<String, String>? _validateAndGetProfile() {
    final name = _billingFullNameController.text.trim();
    final email = _billingEmailController.text.trim();
    final phone = _billingPhoneController.text.trim();

    if (name.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter full name");
      return null;
    }
    if (email.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter email");
      return null;
    }
    if (!CustomWidgets.validateEmail(email)) {
      CustomWidgets.errorSnackBar(content: "Please enter valid email");
      return null;
    }
    if (phone.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please enter phone number");
      return null;
    }
    if (phone.replaceAll("-", "").trim().length < 10) {
      CustomWidgets.errorSnackBar(content: "Please enter valid phone number");
      return null;
    }

    return {'name': name, 'email': email, 'phone': phone};
  }

  Widget _buildAddButton({required String text, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: pinkColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, color: whiteColor, size: 18),
            CustomText(text: text, textColor: whiteColor, textSize: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection({
    required String title,
    required List<Map<String, String>> profiles,
    required bool showForm,
    required VoidCallback onAddTap,
    required VoidCallback onConfirm,
    required VoidCallback onCancel,
    required Function(int) onRemove,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(text: "$title:", textSize: 11, textColor: whiteColor),
            _buildAddButton(text: "Add", onTap: onAddTap),
          ],
        ),
        SizedBox(height: 1.h),
        if (showForm) ...[
          BuildBillingFormWidget(
            billingFullNameController: _billingFullNameController,
            billingEmailController: _billingEmailController,
            billingPhoneController: _billingPhoneController,
            onConfirm: onConfirm,
            onCancel: onCancel,
          ),
          SizedBox(height: 1.h),
        ],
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
          ),
      ],
    );
  }
}
