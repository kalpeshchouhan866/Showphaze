import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:showphaze/network/model/admin_model/non_taxable_charge_model.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../network/model/estimate_response_model.dart';
import 'controller/non_taxable_charge_controller.dart';

class NonTaxableChargeDetailScreen extends StatefulWidget {
  const NonTaxableChargeDetailScreen({super.key});

  @override
  State<NonTaxableChargeDetailScreen> createState() =>
      _NonTaxableChargeDetailScreenState();
}

class _NonTaxableChargeDetailScreenState
    extends State<NonTaxableChargeDetailScreen> {
  late String eventId;
  late List<dynamic> charges; // Changed to dynamic to support both model types
  final Map<String, bool> _expandedCharges = {};

  final NonTaxableChargeController nonTaxableChargeController =
      Get.put(NonTaxableChargeController());

  bool _showDraft = false;
  bool _isDraftExpanded = false;
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  bool _showCategorySuggestions = false;
  final FocusNode _categoryFocusNode = FocusNode();
  bool showDraftOnOpen = false;
  bool isClient = false; // ADD THIS FLAG

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>;
    eventId = args['eventId'] as String;

    final chargesList = args['charges'] as List?;
    charges = chargesList ?? []; // Keep as dynamic list

    // Check if this is client view
    isClient = args['isClient'] as bool? ?? false; // ADD THIS

    // Check if draft should be shown on open
    showDraftOnOpen = args['showDraftOnOpen'] as bool? ?? false;
    if (showDraftOnOpen && !isClient) {
      // Only show draft for admin
      _showDraft = true;
      _isDraftExpanded = true;
    }

    // Fetch non-taxable categories only for admin
    if (!isClient) {
      nonTaxableChargeController.fetchNonTaxableCategories();
    }
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _dateController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _categoryFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Calculate total amount - handle both model types
    double totalAmount = charges.fold(0.0, (sum, c) {
      if (c is NonTaxableChargeModel) {
        return sum + c.nonTaxableAmount;
      } else if (c is NonTaxableCharge) {
        return sum + c.nonTaxableAmount;
      }
      return sum;
    });

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: CustomBackgroundContainer(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
          child: Column(
            children: [
              // Toolbar
              CommonToolBar(),
              SizedBox(height: 2.h),

              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Header Section
                      Container(
                        padding: EdgeInsets.all(3.w),
                        decoration: BoxDecoration(
                          border: Border.all(color: pinkColor, width: 2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const CustomText(
                                  text: "Non Taxable Charges",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w600,
                                  textSize: 14,
                                ),
                                // ONLY SHOW ADD NEW BUTTON FOR ADMIN
                                if (!isClient)
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        _showDraft = true;
                                        _isDraftExpanded = true;
                                        _categoryController.clear();
                                        _dateController.clear();
                                        _amountController.clear();
                                        _notesController.clear();
                                      });
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 4.w,
                                        vertical: 1.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: pinkColor,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.add,
                                              color: whiteColor, size: 16),
                                          SizedBox(width: 1.w),
                                          const CustomText(
                                            text: "Add New",
                                            textColor: whiteColor,
                                            textSize: 11,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: 2.h),
                            // // Total Amount
                            // Row(
                            //   children: [
                            //     const CustomText(
                            //       text: "Total Amount: ",
                            //       textColor: greenColor,
                            //       fontWeight: FontWeight.w500,
                            //       textSize: 12,
                            //     ),
                            //     CustomText(
                            //       text: "\$${totalAmount.toStringAsFixed(2)}",
                            //       textColor: whiteColor,
                            //       fontWeight: FontWeight.w500,
                            //       textSize: 12,
                            //     ),
                            //   ],
                            // ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // List of Charges
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: charges.length + (_showDraft ? 1 : 0),
                        itemBuilder: (context, index) {
                          // Show draft card first if active (admin only)
                          if (_showDraft && index == 0) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 2.h),
                              child: _buildDraftCard(),
                            );
                          }

                          // Adjust index for charges
                          final chargeIndex = _showDraft ? index - 1 : index;
                          final charge = charges[chargeIndex];
                          return _buildChargeCard(charge);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDraftCard() {
    return GestureDetector(
      onTap: () {
        if (_showCategorySuggestions) {
          setState(() {
            _showCategorySuggestions = false;
          });
          _categoryFocusNode.unfocus();
        }
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: EdgeInsets.only(bottom: 1.5.h),
            decoration: BoxDecoration(
              border: Border.all(color: pinkColor, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Theme(
              data:
                  Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: _isDraftExpanded,
                onExpansionChanged: (expanded) {
                  setState(() {
                    _isDraftExpanded = expanded;
                  });
                },
                childrenPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                tilePadding: const EdgeInsets.symmetric(horizontal: 8),
                iconColor: pinkColor,
                collapsedIconColor: pinkColor,
                backgroundColor: Colors.transparent,
                collapsedBackgroundColor: Colors.transparent,
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 15, vertical: 6),
                      decoration: BoxDecoration(
                        color: whiteColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const CustomText(
                        text: "Draft",
                        textColor: blackColor,
                        fontWeight: FontWeight.w600,
                        textSize: 11,
                      ),
                    ),
                  ],
                ),
                children: [
                  // Category with TextField and Suggestions (like reimbursement)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CustomText(
                        text: "Category*",
                        textColor: whiteColor,
                        textSize: 11,
                      ),
                      SizedBox(height: 0.5.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 3.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          border: Border.all(color: pinkColor),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _categoryController,
                                focusNode: _categoryFocusNode,
                                style: const TextStyle(
                                  color: whiteColor,
                                  fontSize: 15,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Type or select category',
                                  hintStyle: TextStyle(
                                    color: whiteColor.withOpacity(0.5),
                                    fontSize: 15,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                onTap: () {
                                  setState(() {
                                    _showCategorySuggestions = true;
                                  });
                                },
                                onChanged: (value) {
                                  setState(() {
                                    // Trigger rebuild to filter suggestions
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 1.h),

                      // Suggestions List (like reimbursement)
                      if (_showCategorySuggestions)
                        Obx(() {
                          final categories =
                              nonTaxableChargeController.nonTaxableCategories;

                          // Filter categories based on input
                          final filteredCategories = _categoryController
                                  .text.isEmpty
                              ? categories
                              : categories
                                  .where((cat) => cat.toLowerCase().contains(
                                      _categoryController.text.toLowerCase()))
                                  .toList();

                          if (filteredCategories.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return Container(
                            constraints: BoxConstraints(maxHeight: 20.h),
                            decoration: BoxDecoration(
                              border:
                                  Border.all(color: pinkColor.withOpacity(0.5)),
                              borderRadius: BorderRadius.circular(5),
                              color: Colors.black.withOpacity(0.5),
                            ),
                            child: ListView.builder(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: filteredCategories.length,
                              itemBuilder: (context, index) {
                                final category = filteredCategories[index];
                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      _categoryController.text = category;
                                      _showCategorySuggestions = false;
                                    });
                                    _categoryFocusNode.unfocus();
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.w,
                                      vertical: 1.h,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: whiteColor.withOpacity(0.1),
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: CustomText(
                                            text: category,
                                            textColor: whiteColor,
                                            textSize: 11,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () {
                                            // Find the category object to get its ID
                                            final categoryObj =
                                                nonTaxableChargeController
                                                    .nonTaxableCategoriesData
                                                    .firstWhereOrNull((c) =>
                                                        c.name == category);

                                            if (categoryObj != null) {
                                              CustomAlertDialog.showAlertDialog(
                                                onTap: () async {
                                                  Get.back();
                                                  await nonTaxableChargeController
                                                      .deleteNonTaxableCategory(
                                                    categoryId: categoryObj.id,
                                                  );
                                                },
                                                title: "Delete Category",
                                                subTitle:
                                                    "Are you sure you want to delete this category?",
                                                btnText: "Delete",
                                              );
                                            }
                                          },
                                          child: const Icon(
                                            Icons.delete,
                                            color: whiteColor,
                                            size: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        }),
                    ],
                  ),

                  SizedBox(height: 1.5.h),

                  // Date
                  InkWell(
                    onTap: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        setState(() {
                          _dateController.text =
                              "${picked.month.toString().padLeft(2, '0')}/${picked.day.toString().padLeft(2, '0')}/${picked.year}";
                        });
                      }
                    },
                    child: CustomTextField(
                      controller: _dateController,
                      enabled: false,
                      heading: "Date*",
                      borderColor: pinkColor,
                      hintText: 'MM/DD/YYYY',
                      suffixIcon: 'assets/images/ic_calender.png',
                    ),
                  ),

                  SizedBox(height: 1.5.h),

                  // Amount
                  CustomTextField(
                    controller: _amountController,
                    textInputType: TextInputType.number,
                    heading: "Amount*",
                    borderColor: pinkColor,
                    hintText: '\$0',
                    prefixText: '\$ ',
                  ),

                  SizedBox(height: 1.5.h),

                  // Notes
                  CustomTextField(
                    controller: _notesController,
                    heading: "Notes",
                    borderColor: pinkColor,
                    hintText: 'Add notes here',
                    maxLines: 3,
                  ),

                  SizedBox(height: 1.5.h),

                  // Green message
                  const CustomText(
                    text:
                        "This non-taxable charge will be added to the invoice",
                    textColor: greenColor,
                    textSize: 9,
                  ),

                  SizedBox(height: 2.h),

                  // Add Button
                  CustomButton(
                    width: 60.w,
                    onTap: () async {
                      // Validation
                      if (_categoryController.text.isEmpty) {
                        CustomWidgets.errorSnackBar(
                            content: "Please enter a category");
                        return;
                      }
                      if (_dateController.text.isEmpty) {
                        CustomWidgets.errorSnackBar(
                            content: "Please select a date");
                        return;
                      }
                      if (_amountController.text.isEmpty ||
                          _amountController.text == "0") {
                        CustomWidgets.errorSnackBar(
                            content: "Please enter an amount");
                        return;
                      }

                      // Parse date from MM/DD/YYYY to YYYY-MM-DD
                      final dateParts = _dateController.text.split('/');
                      final formattedDate =
                          '${dateParts[2]}-${dateParts[0].padLeft(2, '0')}-${dateParts[1].padLeft(2, '0')}';

                      // Call API
                      final success =
                          await nonTaxableChargeController.addNonTaxableCharge(
                        eventId: eventId,
                        categoryType: _categoryController.text,
                        date: formattedDate,
                        amount: _amountController.text,
                        notes: _notesController.text,
                        showDraftOnOpen: showDraftOnOpen,
                      );

                      if (success) {
                        // Update local list
                        setState(() {
                          if (!showDraftOnOpen) {
                            charges = nonTaxableChargeController
                                .nonTaxableCharges
                                .where((c) =>
                                    c.nonTaxableCategoryType ==
                                    charges.first.nonTaxableCategoryType)
                                .toList();
                          }
                          _showDraft = false;
                          // Clear fields
                          _categoryController.clear();
                          _dateController.clear();
                          _amountController.clear();
                          _notesController.clear();
                        });
                      }
                    },
                    color: pinkColor,
                    title: "Add Charges",
                  ),

                  SizedBox(height: 1.h),
                ],
              ),
            ),
          ),

          // Close button
          Positioned(
            top: -20,
            right: -6,
            child: Padding(
              padding: const EdgeInsets.only(right: 14.0),
              child: IconButton(
                style: IconButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: pinkColor,
                  minimumSize: Size(8.w, 4.h),
                ),
                onPressed: () {
                  setState(() {
                    _showDraft = false;
                    _categoryController.clear();
                    _dateController.clear();
                    _amountController.clear();
                    _notesController.clear();
                  });
                },
                icon: const Icon(
                  Icons.close,
                  color: whiteColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChargeCard(dynamic charge) {
    // Handle both NonTaxableChargeModel and NonTaxableCharge
    final String chargeId = charge is NonTaxableChargeModel
        ? charge.id
        : (charge as NonTaxableCharge).id ?? '';
    final String category = charge is NonTaxableChargeModel
        ? charge.nonTaxableCategoryType
        : (charge as NonTaxableCharge).nonTaxableCategoryType;
    final String date = charge is NonTaxableChargeModel
        ? charge.nonTaxableDate
        : (charge as NonTaxableCharge).nonTaxableDate ?? '';
    final double amount = charge is NonTaxableChargeModel
        ? charge.nonTaxableAmount
        : (charge as NonTaxableCharge).nonTaxableAmount;
    final String notes = charge is NonTaxableChargeModel
        ? charge.nonTaxableNotes
        : (charge as NonTaxableCharge).nonTaxableNotes ?? '';

    final isExpanded = _expandedCharges[chargeId] ?? false;

    return Container(
      margin: EdgeInsets.only(bottom: 1.5.h),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        border: Border.all(color: whiteColor.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // Header row (always visible)
          InkWell(
            onTap: () {
              setState(() {
                _expandedCharges[chargeId] = !isExpanded;
              });
            },
            child: Container(
              padding: EdgeInsets.all(3.w),
              child: Row(
                children: [
                  // Left side - Category and Date
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: category,
                          textColor: whiteColor,
                          textSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(height: 0.5.h),
                        CustomText(
                          text: CustomWidgets.formattedStringDates(date),
                          textColor: whiteColor,
                          textSize: isTab() ? 3.8.sp : 10,
                        ),
                      ],
                    ),
                  ),

                  // Status
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                    decoration: BoxDecoration(
                      color: greenColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const CustomText(
                      text: "Applied",
                      textColor: greenColor,
                      textSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  SizedBox(width: 2.w),

                  // Actions
                  Row(
                    children: [
                      // ONLY SHOW DELETE BUTTON FOR ADMIN
                      if (!isClient)
                        InkWell(
                          onTap: () {
                            CustomAlertDialog.showAlertDialog(
                              onTap: () async {
                                Get.back();

                                final success = await nonTaxableChargeController
                                    .deleteNonTaxableCharge(
                                  chargeId: chargeId,
                                  eventId: eventId,
                                );

                                if (success) {
                                  setState(() {
                                    charges.removeWhere((c) {
                                      if (c is NonTaxableChargeModel) {
                                        return c.id == chargeId;
                                      } else if (c is NonTaxableCharge) {
                                        return c.id == chargeId;
                                      }
                                      return false;
                                    });
                                  });

                                  if (charges.isEmpty) {
                                    Get.back();
                                  }
                                }
                              },
                              title: "Delete Charge",
                              subTitle:
                                  "Are you sure you want to remove this non-taxable charge?",
                              btnText: "Delete",
                            );
                          },
                          child: const Icon(
                            Icons.delete,
                            color: whiteColor,
                            size: 24,
                          ),
                        ),
                      if (!isClient) SizedBox(width: 2.w),
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: whiteColor,
                        size: 20,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Expanded content
          if (isExpanded)
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: whiteColor.withOpacity(0.2)),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Charge ID
                  _buildDetailRow(
                    "Non Taxable Charge ID:",
                    chargeId,
                  ),

                  SizedBox(height: 1.h),

                  // Category
                  _buildTextField(
                    label: "Category*",
                    initialValue: category,
                  ),

                  SizedBox(height: 1.h),

                  // Date
                  _buildDateField(
                    label: "Date*",
                    date: date,
                  ),

                  SizedBox(height: 1.h),

                  // Amount
                  _buildAmountField(
                    label: "Amount*",
                    amount: amount,
                  ),

                  SizedBox(height: 1.h),

                  // Notes
                  _buildTextField(
                    label: "Notes",
                    initialValue: notes.isEmpty ? "N/A" : notes,
                    maxLines: 3,
                  ),

                  SizedBox(height: 1.h),

                  // Green message
                  const CustomText(
                    text:
                        "This non-taxable charge will be added to the invoice",
                    textColor: greenColor,
                    textSize: 9,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 0.5.h),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: label,
              style: const TextStyle(
                color: whiteColor,
                fontSize: 11,
                fontWeight: FontWeight.w400,
              ),
            ),
            TextSpan(
              text: " $value",
              style: TextStyle(
                color: whiteColor.withOpacity(0.7),
                fontSize: 11,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String initialValue,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: label,
          textColor: whiteColor,
          textSize: 11,
        ),
        SizedBox(height: 0.5.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
          decoration: BoxDecoration(
            border: Border.all(color: pinkColor),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Row(
            children: [
              CustomText(
                text: initialValue,
                textColor: whiteColor,
                textSize: 11,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateField({
    required String label,
    required String date,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: label,
          textColor: whiteColor,
          textSize: 11,
        ),
        SizedBox(height: 0.5.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
          decoration: BoxDecoration(
            border: Border.all(color: pinkColor),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                text: CustomWidgets.formattedStringDates(date),
                textColor: whiteColor,
                textSize: 11,
              ),
              const Icon(Icons.calendar_today, color: whiteColor, size: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAmountField({
    required String label,
    required double amount,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: label,
          textColor: whiteColor,
          textSize: 11,
        ),
        SizedBox(height: 0.5.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
          decoration: BoxDecoration(
            border: Border.all(color: pinkColor),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Row(
            children: [
              const CustomText(
                text: "\$ ",
                textColor: whiteColor,
                textSize: 11,
              ),
              CustomText(
                text: amount.toStringAsFixed(2),
                textColor: whiteColor,
                textSize: 11,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
