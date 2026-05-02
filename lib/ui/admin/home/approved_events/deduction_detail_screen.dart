import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:showphaze/network/model/admin_model/reimbursement_deduction_model.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../widget/custom_alert_dialog.dart';
import 'controller/admin_approved_event_and_positions_controller.dart';
import 'controller/reimbursement_deduction_controller.dart';

class DeductionDetailScreen extends StatefulWidget {
  const DeductionDetailScreen({super.key});

  @override
  State<DeductionDetailScreen> createState() => _DeductionDetailScreenState();
}

class _DeductionDetailScreenState extends State<DeductionDetailScreen> {
  String? _selectedPositionStartDate;
  final positionsController = Get.put<AdminApprovedEventAndPositionsController>(
      AdminApprovedEventAndPositionsController());
  late String? positionName;
  late String? contractorName; // Changed to nullable
  late String? contractorId;
  late String eventId;
  bool? fromContractor = false;
  String? positionId;
  late List<DeductionModel> deductions;
  final Map<String, bool> _expandedDeductions = {};
  String _linkType = 'contractor';

  // Initialize controller
  final ReimbursementDeductionController controller =
      Get.put<ReimbursementDeductionController>(
          ReimbursementDeductionController());

  bool _showDraft = false;
  bool _isDraftExpanded = false;
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _deductAmountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  bool _deductFromClientInvoice = false;
  bool _showCategorySuggestions = false;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>;
    contractorName = args['contractorName'] as String?; // Now nullable
    positionName = args['positionName'] as String?;
    contractorId = args['contractorId'] as String?; // Now nullable
    eventId = args['eventId'] as String;
    deductions = args['deductions'] as List<DeductionModel>;
    positionId = args['positionId'] as String?;
    if (args['fromContractor'] != null) {
      fromContractor = args['fromContractor'] as bool?;
    }

    // Check if coming from "Create Deduction" dialog
// Check if coming from "Create Deduction" dialog
    final isNewDraft = args['isNewDraft'] as bool? ?? false;
    if (isNewDraft) {
      _showDraft = true;
      _isDraftExpanded = true;

      // Prefill date from position start date if available
      final positionStartDate = args['positionStartDate'] as String?;
      if (positionStartDate != null && positionStartDate.isNotEmpty) {
        try {
          final date = DateTime.parse(positionStartDate);
          _dateController.text =
              "${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}";
        } catch (e) {
          // Keep empty if parsing fails
        }
      }
    }

    // Fetch categories
    if (fromContractor == false) {
      controller.fetchCategories(type: 'deduction');
    }
  }

  @override
  void dispose() {
    _dateController.dispose(); // Add this
    _categoryController.dispose();
    _deductAmountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Calculate totals
    double totalAmount =
        deductions.fold(0.0, (sum, d) => sum + d.deductionAmount);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomWidgets.noAppBar(),
      body: CustomBackgroundContainer(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
          child: Column(
            children: [
              // Toolbar (stays fixed at top)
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
                                  text: "Deduction Records",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w600,
                                  textSize: 18,
                                ),
                                if (fromContractor == false)
                                  InkWell(
                                    onTap: () {
                                      // Check if there are multiple positions
                                      if (positionId == null ||
                                          positionId!.isEmpty) {
                                        // Show position selection dialog first
                                        _showDraftPositionSelectionDialog();
                                      } else {
                                        setState(() {
                                          _showDraft = true;
                                          _isDraftExpanded = false;
                                          // Reset fields
                                          _dateController.clear();
                                          _categoryController.clear();
                                          _deductAmountController.text = "0";
                                          _notesController.clear();
                                          _deductFromClientInvoice =
                                              false; // Change to true
                                        });
                                      }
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
                            SizedBox(height: 1.5.h),
                            if (contractorName != null &&
                                contractorName!.isNotEmpty)
                              Row(
                                children: [
                                  const CustomText(
                                    text: "Contractor Name: ",
                                    textColor: greenColor,
                                    fontWeight: FontWeight.w500,
                                    textSize: 12,
                                  ),
                                  Expanded(
                                    child: CustomText(
                                      text: contractorName!,
                                      textColor: whiteColor,
                                      fontWeight: FontWeight.w500,
                                      textSize: 12,
                                      overflow: TextOverflow.ellipsis,
                                      maxlines: 1,
                                    ),
                                  ),
                                ],
                              ),
                            SizedBox(height: 1.h),
                            Row(
                              children: [
                                const CustomText(
                                  text: "Total Deduction Amount: ",
                                  textColor: greenColor,
                                  textSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                                CustomText(
                                  text: "\$${totalAmount.toStringAsFixed(2)}",
                                  textColor: whiteColor,
                                  textSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // List of Deductions
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: deductions.length + (_showDraft ? 1 : 0),
                        itemBuilder: (context, index) {
                          // Show draft card first if active
                          if (_showDraft && index == 0) {
                            return Padding(
                              padding: EdgeInsets.only(top: 2.h),
                              child: _buildDraftCard(),
                            );
                          }

                          // Adjust index for deductions
                          final deductionIndex = _showDraft ? index - 1 : index;
                          final deduction = deductions[deductionIndex];
                          return _buildDeductionCard(deduction);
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const CustomText(
                      text: "",
                      textColor: whiteColor,
                      textSize: 10,
                    ),
                    SizedBox(width: 2.w),
                    const CustomText(
                      text: "",
                      textColor: whiteColor,
                      textSize: 10,
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 6),
                        decoration: BoxDecoration(
                          color: whiteColor,
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const CustomText(
                          text: "Draft",
                          textColor: blackColor,
                          fontWeight: FontWeight.w600,
                          textSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CustomText(
                        text: "Position*",
                        textColor: whiteColor,
                        textSize: 11,
                      ),
                      SizedBox(height: 0.5.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 3.w, vertical: 1.5.h),
                        decoration: BoxDecoration(
                          border: Border.all(color: pinkColor),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: CustomText(
                                text: positionName ?? "No position selected",
                                textColor: whiteColor,
                                textSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 1.5.h),
                  // Date of Deduction
                  CustomTextField(
                    controller: _dateController,
                    readOnly: true,
                    onTap: () {
                      showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      ).then((date) {
                        if (date != null) {
                          setState(() {
                            _dateController.text =
                                "${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}";
                          });
                        }
                      });
                      return null;
                    },
                    heading: "Date of Deduction*",
                    borderColor: pinkColor,
                    hintText: 'MM/DD/YYYY',
                  ),

                  SizedBox(height: 1.5.h),
                  // Category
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

                      // Suggestions List
                      if (_showCategorySuggestions)
                        Obx(() {
                          final categories = controller.deductionCategories;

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
                                            final categoryObj = controller
                                                .deductionCategoriesData
                                                .firstWhereOrNull(
                                                    (c) => c.name == category);

                                            if (categoryObj != null) {
                                              CustomAlertDialog.showAlertDialog(
                                                onTap: () async {
                                                  Get.back();
                                                  await controller
                                                      .deleteCategory(
                                                    categoryId: categoryObj.id,
                                                    type: 'deduction',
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

                  // Deduct Amount
                  CustomTextField(
                    controller: _deductAmountController,
                    textInputType: TextInputType.number,
                    heading: "Deduct Amount*",
                    borderColor: pinkColor,
                    hintText: '\$0',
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

                  // Checkbox
                  Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Checkbox(
                          value: _deductFromClientInvoice,
                          onChanged: (value) {
                            setState(() {
                              _deductFromClientInvoice = value ?? false;
                            });
                          },
                          side: const BorderSide(color: whiteColor),
                          checkColor: Colors.black,
                          fillColor: MaterialStateProperty.resolveWith(
                            (states) => states.contains(MaterialState.selected)
                                ? whiteColor
                                : Colors.transparent,
                          ),
                        ),
                      ),
                      SizedBox(width: 2.w),
                      const Expanded(
                        child: CustomText(
                          text: "Add this in client invoice",
                          textColor: whiteColor,
                          textSize: 11,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 1.h),

                  // Green message
                  _buildLinkTypeSection(),

                  SizedBox(height: 2.h),

                  // Add Deduction Button
                  // Add Deduction Button
                  CustomButton(
                    width: 60.w,
                    onTap: () async {
                      // Validate and save deduction
                      if (_dateController.text.isEmpty ||
                          _categoryController.text.isEmpty ||
                          _deductAmountController.text.isEmpty ||
                          _deductAmountController.text == "0") {
                        CustomWidgets.errorSnackBar(
                            content: "Please fill all required fields");
                        return;
                      }

                      // Validate positionId is present (COMPULSORY)
                      if (positionId == null || positionId!.isEmpty) {
                        CustomWidgets.errorSnackBar(
                            content: "Position is required");
                        return;
                      }

                      // Parse the date from MM/DD/YYYY to YYYY-MM-DD
                      final dateParts = _dateController.text.split('/');
                      final formattedDate =
                          '${dateParts[2]}-${dateParts[0]}-${dateParts[1]}';

                      // Determine link type based on contractor availability
                      final bool hasContractor =
                          contractorId != null && contractorId!.isNotEmpty;
                      final bool isLinkedToContractor =
                          hasContractor && _linkType == 'contractor';
                      final bool isLinkedToPosition =
                          !hasContractor || _linkType == 'position';

                      // Call API with positionId (COMPULSORY)
                      final success = await controller.addDeductionByAdmin(
                        eventId: eventId,
                        contractorId: contractorId ?? '',
                        deductionCategoryType: _categoryController.text,
                        deductionAmount: _deductAmountController.text,
                        deductionFromClientInvoice: _deductFromClientInvoice,
                        deductionNotes: _notesController.text,
                        positionId: positionId!, // COMPULSORY
                        deductionDate: formattedDate,
                        isLinkToContractor: isLinkedToContractor,
                        isDeductionAttachedToPosition: isLinkedToPosition,
                      );

                      if (success) {
                        // Update local list with fresh data from controller
                        final updatedDeductions = contractorId != null
                            ? controller.deductions
                                .where((d) => d.contractorId == contractorId)
                                .toList()
                            : <DeductionModel>[];

                        setState(() {
                          deductions = updatedDeductions;
                          _showDraft = false;
                          // Clear fields
                          _dateController.clear();
                          _categoryController.clear();
                          _deductAmountController.text = "0";
                          _notesController.clear();
                          _deductFromClientInvoice = false; // Change to true
                          _linkType = 'contractor';
                        });
                      }
                    },
                    color: pinkColor,
                    title: "Add Deduction",
                  ),

                  SizedBox(height: 1.h),
                ],
              ),
            ),
          ),
          // Delete button in top-right corner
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
                    // Clear all fields
                    _dateController.clear();
                    _categoryController.clear();
                    _deductAmountController.text = "0";
                    _notesController.clear();
                    _deductFromClientInvoice = false;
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

  Widget _buildDeductionCard(DeductionModel deduction) {
    final isExpanded = _expandedDeductions[deduction.id] ?? false;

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
                _expandedDeductions[deduction.id] = !isExpanded;
              });
            },
            child: Container(
              padding: EdgeInsets.all(3.w),
              child: Row(
                children: [
                  // Category name
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: deduction.deductionCategoryType.isNotEmpty
                              ? deduction.deductionCategoryType
                              : "none",
                          textColor: whiteColor,
                          textSize: 13,
                          fontWeight: FontWeight.w500,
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
                      text: "Deducted",
                      textColor: greenColor,
                      textSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  SizedBox(width: 2.w),

                  // Actions

                  Row(
                    children: [
                      if (fromContractor == false)
                        InkWell(
                          onTap: () {
                            CustomAlertDialog.showAlertDialog(
                              onTap: () async {
                                Get.back();
                                final success = await controller
                                    .deleteReimbursementDeduction(
                                  id: deduction.id,
                                  eventId: eventId,
                                );

                                if (success) {
                                  // Update local list
                                  final updatedDeductions = controller
                                      .deductions
                                      .where(
                                          (d) => d.contractorId == contractorId)
                                      .toList();

                                  setState(() {
                                    deductions = updatedDeductions;
                                  });
                                }
                              },
                              title: "Delete Deduction",
                              subTitle:
                                  "Are you sure you want to remove this deduction?",
                            );
                          },
                          child: const Icon(
                            Icons.delete,
                            color: whiteColor,
                            size: 24,
                          ),
                        ),
                      SizedBox(width: 2.w),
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

          // Expanded content (conditionally visible)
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
                  // Deduction ID
                  _buildDetailRow(
                    "Deduction ID:",
                    deduction.id,
                  ),
                  if (deduction.positionName != null &&
                      deduction.positionName.isNotEmpty)
                    Column(
                      children: [
                        SizedBox(height: 0.5.h),
                        _buildDetailRow(
                          "Position:",
                          "${deduction.positionName}${deduction.positionOrder != null && deduction.positionOrder! > 0 ? '-${deduction.positionOrder}' : ''}",
                        ),
                      ],
                    ),

                  SizedBox(height: 1.5.h),
                  if (deduction.deductionDate.isNotEmpty)
                    Column(
                      children: [
                        _buildDateField(
                          label: "Date of Deduction",
                          date: deduction.deductionDate,
                        ),
                        SizedBox(height: 1.5.h),
                      ],
                    ),

                  // Category
                  _buildTextField(
                    label: "Category",
                    initialValue: deduction.deductionCategoryType,
                  ),

                  SizedBox(height: 1.5.h),

                  // Deduct Amount
                  _buildAmountField(
                    label: "Deduct Amount",
                    amount: deduction.deductionAmount,
                  ),

                  SizedBox(height: 1.5.h),

                  // Notes
                  _buildTextField(
                    label: "Notes",
                    initialValue: deduction.deductionNotes ?? '',
                    maxLines: 3,
                  ),

                  SizedBox(height: 1.5.h),

                  // Checkbox
                  Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Checkbox(
                          value: deduction.deductionFromClientInvoice,
                          onChanged: (value) {
                            // Handle checkbox change
                          },
                          side: const BorderSide(color: whiteColor),
                          checkColor: Colors.black,
                          fillColor: MaterialStateProperty.resolveWith(
                            (states) => states.contains(MaterialState.selected)
                                ? whiteColor
                                : Colors.transparent,
                          ),
                        ),
                      ),
                      SizedBox(width: 2.w),
                      const Expanded(
                        child: CustomText(
                          text: "Add this in client invoice",
                          textColor: whiteColor,
                          textSize: 11,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 1.h),

                  // Green message
                  CustomText(
                    text: deduction.isReimbursementAttachedToPosition
                        ? "This deduction is linked to a position. If the contractor assigned to this position changes, the reimbursement will automatically transfer to the new contractor."
                        : "This deduction is linked directly to the contractor.",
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
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border.all(color: whiteColor.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(5),
          ),
          child: CustomText(
            text: initialValue.isEmpty
                ? "Add ${label.toLowerCase()}"
                : initialValue,
            textColor:
                initialValue.isEmpty ? whiteColor.withOpacity(0.3) : whiteColor,
            textSize: 11,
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
            color: Colors.transparent,
            border: Border.all(color: whiteColor.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CustomText(
                text: "\$ ",
                textColor: whiteColor,
                textSize: 11,
              ),
              CustomText(
                text: amount.toStringAsFixed(0),
                textColor: whiteColor,
                textSize: 11,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLinkTypeSection() {
    final bool hasContractor = contractorId != null && contractorId!.isNotEmpty;
    final bool hasPosition = positionId != null && positionId!.isNotEmpty;

    // Neither selected
    if (!hasContractor && !hasPosition) {
      return const CustomText(
        text: "This deduction is not linked to any contractor or position.",
        textColor: greenColor,
        textSize: 9,
      );
    }

    // Only contractor selected
    if (hasContractor && !hasPosition) {
      return const CustomText(
        text: "This deduction is linked directly to the contractor.",
        textColor: greenColor,
        textSize: 9,
      );
    }

    // Only position selected
    if (!hasContractor && hasPosition) {
      return const CustomText(
        text:
            "This deduction is linked directly to the position. If the contractor assigned to this position changes, the deduction will automatically transfer to the new contractor.",
        textColor: greenColor,
        textSize: 9,
      );
    }

    // Both selected - show radio buttons
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CustomText(
          text: "Link this deduction to:",
          textColor: whiteColor,
          textSize: 11,
          fontWeight: FontWeight.w500,
        ),
        SizedBox(height: 1.h),

        // Contractor option
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: InkWell(
                onTap: () {
                  setState(() {
                    _linkType = 'contractor';
                  });
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Radio<String>(
                      value: 'contractor',
                      groupValue: _linkType,
                      onChanged: (value) {
                        setState(() {
                          _linkType = value!;
                        });
                      },
                      activeColor: pinkColor,
                      fillColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return pinkColor;
                        }
                        return whiteColor;
                      }),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    CustomText(
                      text: "Contractor",
                      textColor: greenColor,
                      textSize: 9,
                    ),
                    SizedBox(width: 2.w),
                    Tooltip(
                        message:
                            "This reimbursement is linked directly to the contractor.",
                        decoration: BoxDecoration(
                          color: blackColor,
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                          border: Border.all(color: pinkColor),
                        ),
                        preferBelow: false,
                        triggerMode: TooltipTriggerMode.tap,
                        showDuration: Duration(seconds: 4),
                        child: Icon(
                          Icons.info_rounded,
                          color: whiteColor,
                        )),
                  ],
                ),
              ),
            ),
            SizedBox(width: 2.w),
            // Position option
            Expanded(
              child: InkWell(
                onTap: () {
                  setState(() {
                    _linkType = 'position';
                  });
                },
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Radio<String>(
                      value: 'position',
                      groupValue: _linkType,
                      onChanged: (value) {
                        setState(() {
                          _linkType = value!;
                        });
                      },
                      activeColor: pinkColor,
                      fillColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return pinkColor;
                        }
                        return whiteColor;
                      }),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    CustomText(
                      text: "Position",
                      textColor: greenColor,
                      textSize: 9,
                    ),
                    SizedBox(width: 2.w),
                    Tooltip(
                        message:
                            "This reimbursement is linked to a position. If the contractor assigned to this position changes, the reimbursement will automatically transfer to the new contractor.",
                        decoration: BoxDecoration(
                          color: blackColor,
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                          border: Border.all(color: pinkColor),
                        ),
                        preferBelow: false,
                        triggerMode: TooltipTriggerMode.tap,
                        showDuration: Duration(seconds: 4),
                        child: Icon(
                          Icons.info_rounded,
                          color: whiteColor,
                        )),
                  ],
                ),
              ),
            ),
          ],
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
            color: Colors.transparent,
            border: Border.all(color: whiteColor.withOpacity(0.3)),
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

  void _showDraftPositionSelectionDialog() {
    String? selectedContractorId;
    String? selectedContractorName;
    String? selectedPositionId;
    String? selectedPositionName;
    String? selectedPosName;
    bool isPositionDropdownOpen = false;
    List<Map<String, String>> contractorPositions = [];

    Get.dialog(
      Dialog(
        backgroundColor: blackColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: pinkColor, width: 2),
        ),
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CustomText(
                        text: "Select Position",
                        textColor: greenColor,
                        textSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(Icons.close, color: whiteColor),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),

                  const CustomText(
                    text: "Select Position *",
                    textColor: whiteColor,
                    textSize: 12,
                    fontWeight: FontWeight.w300,
                  ),
                  SizedBox(height: 1.h),

                  // Position Dropdown Field
                  InkWell(
                    onTap: () {
                      contractorPositions = [];
                      for (var session in positionsController.sessionsList) {
                        final sessionId = session.sId ?? '';
                        final positions =
                            positionsController.sessionPositions[sessionId] ??
                                [];

                        for (var position in positions) {
                          final posContractorId =
                              position.assignedContractor?.id ?? '';

                          if (position.isBackupPosition != true &&
                              contractorId != null &&
                              posContractorId == contractorId) {
                            contractorPositions.add({
                              'id': position.sId ?? '',
                              'name':
                                  position.positionName ?? 'Unknown Position',
                              'positionOrder':
                                  position.positionOrder.toString(),
                              'sessionName':
                                  session.sessionName ?? 'Unknown Session',
                              'startDate': position.startDate ?? '',
                              'contractorId': posContractorId,
                              'contractorName': _getContractorDisplayName(
                                  position.assignedContractor),
                            });
                          }
                        }
                      }

                      setState(() {
                        isPositionDropdownOpen = !isPositionDropdownOpen;
                      });
                    },
                    child: Container(
                      height: 6.h,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: whiteColor.withOpacity(0.8),
                          width: 0.8,
                        ),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              selectedPositionName ?? "Select Position",
                              style: TextStyle(
                                fontSize: isTab() ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                                color: selectedPositionName == null
                                    ? lightWhiteColor
                                    : whiteColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            isPositionDropdownOpen
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: whiteColor,
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (isPositionDropdownOpen &&
                      contractorPositions.isNotEmpty) ...[
                    SizedBox(height: 1.h),
                    Container(
                      constraints: BoxConstraints(maxHeight: 25.h),
                      decoration: BoxDecoration(
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(8),
                        color: blackColor,
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(8),
                        itemCount: contractorPositions.length,
                        itemBuilder: (context, index) {
                          final position = contractorPositions[index];

                          return InkWell(
                            onTap: () {
                              setState(() {
                                selectedContractorId = position['contractorId'];
                                selectedContractorName =
                                    position['contractorName'];
                                selectedPositionId = position['id'];
                                selectedPosName = position['name'];
                                selectedPositionName =
                                    '${position['name'] ?? ""}'
                                    '${position['positionOrder'] != null && position['positionOrder'] != "0" ? " -${position['positionOrder']}" : ""} - ${CustomWidgets.formattedStringDates(position['startDate'] ?? '')}';
                                isPositionDropdownOpen = false;
                              });
                              // Store the start date for prefilling
                              _selectedPositionStartDate =
                                  position['startDate'];
                            },
                            child: Container(
                              margin: EdgeInsets.only(bottom: 1.h),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: pinkColor.withOpacity(0.5)),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomText(
                                    text: "${position['name'] ?? ""}"
                                        "${position['positionOrder'] != null && position['positionOrder'] != "0" ? " -${position['positionOrder']}" : ""}",
                                    textColor: whiteColor,
                                    textSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  SizedBox(height: 0.3.h),
                                  CustomText(
                                    text:
                                        'Date: ${CustomWidgets.formattedStringDates(position['startDate'] ?? '')}',
                                    textColor: greenColor,
                                    textSize: 9,
                                  ),
                                  SizedBox(height: 0.3.h),
                                  CustomText(
                                    text: (position['contractorName'] != null &&
                                            position['contractorName']!
                                                .isNotEmpty)
                                        ? 'Contractor: ${position['contractorName']}'
                                        : 'Contractor: Not assigned',
                                    textColor: whiteColor.withOpacity(0.7),
                                    textSize: 9,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  if (isPositionDropdownOpen &&
                      contractorPositions.isEmpty) ...[
                    SizedBox(height: 1.h),
                    Container(
                      padding: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(8),
                        color: blackColor,
                      ),
                      child: const Center(
                        child: CustomText(
                          text: "No positions available for this contractor",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: 3.h),

                  // Continue Button
                  InkWell(
                    onTap: () {
                      if (selectedPositionId == null) {
                        Get.snackbar(
                          'Validation Error',
                          'Please select a position',
                          backgroundColor: Colors.red,
                          colorText: whiteColor,
                          snackPosition: SnackPosition.TOP,
                        );
                        return;
                      }

                      this.setState(() {
                        positionId = selectedPositionId;
                        positionName = selectedPosName;

                        _showDraft = true;
                        _isDraftExpanded = false;

                        // Prefill date from position start date
                        if (_selectedPositionStartDate != null &&
                            _selectedPositionStartDate!.isNotEmpty) {
                          try {
                            final date =
                                DateTime.parse(_selectedPositionStartDate!);
                            _dateController.text =
                                "${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}";
                          } catch (e) {
                            _dateController.clear();
                          }
                        } else {
                          _dateController.clear();
                        }

                        _categoryController.clear();
                        _deductAmountController.text = "0";
                        _notesController.clear();
                        _deductFromClientInvoice = false;
                      });

                      Get.back();
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF00FF), Color(0xFF8F00FF)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: CustomText(
                          text: "Continue",
                          textColor: whiteColor,
                          textSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  String _getContractorDisplayName(dynamic contractor) {
    if (contractor == null) return '';

    if (contractor.preferredName != null &&
        contractor.preferredName!.isNotEmpty) {
      return contractor.preferredName!;
    }

    final firstName = contractor.firstName ?? '';
    final lastName = contractor.lastName ?? '';
    return '$firstName $lastName'.trim();
  }
}
