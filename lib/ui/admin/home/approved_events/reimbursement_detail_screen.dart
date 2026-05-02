import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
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

class ReimbursementDetailScreen extends StatefulWidget {
  const ReimbursementDetailScreen({super.key});

  @override
  State<ReimbursementDetailScreen> createState() =>
      _ReimbursementDetailScreenState();
}

class _ReimbursementDetailScreenState extends State<ReimbursementDetailScreen> {
  String? _selectedPositionStartDate;
  late String? contractorName; // Changed to nullable
  bool isFromPO = false;
  late String? positionName; // Added positionName
  late String? contractorId;
  late String eventId;
  String? positionId;
  bool isNewDraft = false;
  late List<ReimbursementModel> reimbursements;
  final Map<String, bool> _expandedReimbursements = {};
  // Track which reimbursement's category suggestions are showing
  final Map<String, bool> _showPendingCategorySuggestions = {};

  String _linkType = 'contractor';

  final Map<String, TextEditingController> _approvedAmountControllers = {};
  final Map<String, TextEditingController> _categoryControllers = {};
  final Map<String, bool> _clientInvoiceValues = {};

  // Initialize controller
  final ReimbursementDeductionController controller =
      Get.put<ReimbursementDeductionController>(
          ReimbursementDeductionController());

  final positionsController = Get.put<AdminApprovedEventAndPositionsController>(
      AdminApprovedEventAndPositionsController());

  bool _showCategorySuggestions = false;
  final FocusNode _categoryFocusNode = FocusNode();

  bool _showDraft = false;
  bool _isDraftExpanded = false;
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _approvedAmountController =
      TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  bool _addToClientInvoice = true;
  final List<File> _selectedImages = [];

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>;
    isFromPO = args['isFromPO'] as bool? ?? false;
    contractorName = args['contractorName'] as String?;
    positionName = args['positionName'] as String?;
    contractorId = args['contractorId'] as String?;
    eventId = args['eventId'] as String;
    positionId = args['positionId'] as String?;

    final fetchOnInit = args['fetchOnInit'] as bool? ?? false;

    if (fetchOnInit) {
      // Fetch data after screen builds
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _fetchPositionReimbursements();
      });
      reimbursements = [];
    } else {
      reimbursements = (args['reimbursements'] as List<ReimbursementModel>?)
              ?.reversed
              .toList() ??
          [];
    }

    // Check if coming from "Create Reimbursement" dialog
    // Check if coming from "Create Reimbursement" dialog
    isNewDraft = args['isNewDraft'] as bool? ?? false;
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
    controller.fetchCategories(type: 'reimbursement');
  }

  Future<void> _fetchPositionReimbursements() async {
    if (positionId == null || eventId.isEmpty) return;

    final positionReimbursements =
        await controller.fetchReimbursementsForPosition(
      eventId: eventId,
      positionId: positionId!,
      contractorId: contractorId,
    );

    setState(() {
      reimbursements = positionReimbursements.reversed.toList();
    });
  }

  @override
  void dispose() {
    _dateController.dispose();
    _categoryController.dispose();
    _approvedAmountController.dispose();
    _notesController.dispose();
    _selectedImages.clear();
    _categoryFocusNode.dispose();

    // Dispose all pending reimbursement controllers
    _approvedAmountControllers
        .forEach((key, controller) => controller.dispose());
    _categoryControllers.forEach((key, controller) => controller.dispose());

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayReimbursements = isFromPO
        ? reimbursements
            .where((r) => r.reImbursementStatus.toLowerCase() != 'pending')
            .toList()
        : reimbursements;
    // Calculate totals
    double pendingAmount = reimbursements
        .where((r) => r.reImbursementStatus.toLowerCase() != 'accepted')
        .fold(0.0, (sum, r) => sum + r.approvedAmount);

    double approvedAmount = reimbursements
        .where((r) => r.reImbursementStatus.toLowerCase() == 'accepted')
        .fold(0.0, (sum, r) => sum + r.approvedAmount);

    double claimedAmount =
        reimbursements.fold(0.0, (sum, r) => sum + r.claimAmount);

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
                                  text: "Reimbursement Record",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w600,
                                  textSize: 14,
                                ),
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
                                        _approvedAmountController.text = "0";
                                        _notesController.clear();
                                        _addToClientInvoice = true;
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
                            SizedBox(height: 2.h),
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
                            // if (positionName != null &&
                            //     positionName!.isNotEmpty)
                            //   Row(
                            //     children: [
                            //       const CustomText(
                            //         text: "Position Name: ",
                            //         textColor: greenColor,
                            //         fontWeight: FontWeight.w500,
                            //         textSize: 12,
                            //       ),
                            //       CustomText(
                            //         text: positionName ?? "",
                            //         textColor: whiteColor,
                            //         fontWeight: FontWeight.w500,
                            //         textSize: 12,
                            //       ),
                            //     ],
                            //   ),
                            SizedBox(height: 1.h),
                            // Amount Summary
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildAmountInfo("Pending Amount:",
                                    "\$${pendingAmount.toStringAsFixed(2)}"),
                                SizedBox(height: 0.5.h),
                                _buildAmountInfo("Approved Amount:",
                                    "\$${approvedAmount.toStringAsFixed(2)}"),
                                SizedBox(height: 0.5.h),
                                _buildAmountInfo("Claimed Amount:",
                                    "\$${claimedAmount.toStringAsFixed(2)}"),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // List of Reimbursements
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount:
                            displayReimbursements.length + (_showDraft ? 1 : 0),
                        itemBuilder: (context, index) {
                          // Show draft card first if active
                          if (_showDraft && index == 0) {
                            return Padding(
                              padding: EdgeInsets.only(top: 2.h),
                              child: _buildDraftCard(),
                            );
                          }

                          // Adjust index for reimbursements
                          final reimbursementIndex =
                              _showDraft ? index - 1 : index;
                          final reimbursement =
                              displayReimbursements[reimbursementIndex];
                          return _buildReimbursementCard(reimbursement);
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
              // color: dimGray.withOpacity(0.7),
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
                                text: positionName != null &&
                                        positionName!.isNotEmpty
                                    ? positionName!
                                    : "No position selected",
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
                  // Date of Expense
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
                    heading: "Date of Expense*",
                    borderColor: pinkColor,
                    hintText: 'MM/DD/YYYY',
                  ),

                  SizedBox(height: 1.5.h),
                  if (positionId == null || positionId!.isEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CustomText(
                          text: "Position*",
                          textColor: whiteColor,
                          textSize: 11,
                        ),
                        SizedBox(height: 0.5.h),
                        InkWell(
                          onTap: () {
                            // Load all positions when opening dropdown
                            List<Map<String, String>> draftPositions = [];
                            for (var session
                                in positionsController.sessionsList) {
                              final sessionId = session.sId ?? '';
                              final positions = positionsController
                                      .sessionPositions[sessionId] ??
                                  [];

                              for (var position in positions) {
                                if (position.isBackupPosition != true) {
                                  draftPositions.add({
                                    'id': position.sId ?? '',
                                    'name': position.positionName ??
                                        'Unknown Position',
                                    'positionOrder':
                                        position.positionOrder.toString(),
                                    'sessionName': session.sessionName ??
                                        'Unknown Session',
                                    'startDate': position.startDate ?? '',
                                    'contractorId':
                                        position.assignedContractor?.id ?? '',
                                    'contractorName': _getContractorDisplayName(
                                        position.assignedContractor),
                                  });
                                }
                              }
                            }

                            // Show position selection dialog
                            _showDraftPositionDialog(draftPositions);
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 3.w, vertical: 1.5.h),
                            decoration: BoxDecoration(
                              border: Border.all(color: pinkColor),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: CustomText(
                                    text: positionName ?? "Select Position",
                                    textColor: positionName == null
                                        ? whiteColor.withOpacity(0.5)
                                        : whiteColor,
                                    textSize: 11,
                                  ),
                                ),
                                const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: whiteColor,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 1.5.h),
                      ],
                    ),

                  // Category
                  // Category with TextField and Suggestions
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
                            // InkWell(
                            //   onTap: () {
                            //     setState(() {
                            //       _showCategorySuggestions =
                            //           !_showCategorySuggestions;
                            //     });
                            //   },
                            //   child: Icon(
                            //     _showCategorySuggestions
                            //         ? Icons.keyboard_arrow_up
                            //         : Icons.keyboard_arrow_down,
                            //     color: whiteColor,
                            //     size: 20,
                            //   ),
                            // ),
                          ],
                        ),
                      ),

                      SizedBox(height: 1.h),

                      // Suggestions List
                      if (_showCategorySuggestions)
                        Obx(() {
                          final categories = controller.reimbursementCategories;

                          // Filter categories based on input
                          final filteredCategories = _categoryController
                                  .text.isEmpty
                              ? categories
                              : categories
                                  .where((cat) => cat.toLowerCase().contains(
                                      _categoryController.text.toLowerCase()))
                                  .toList();

                          if (filteredCategories.isEmpty) {
                            return const SizedBox
                                .shrink(); // Just hide the list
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
                                                .reimbursementCategoriesData
                                                .firstWhereOrNull(
                                                    (c) => c.name == category);

                                            if (categoryObj != null) {
                                              CustomAlertDialog.showAlertDialog(
                                                onTap: () async {
                                                  Get.back();
                                                  await controller
                                                      .deleteCategory(
                                                    categoryId: categoryObj.id,
                                                    type: 'reimbursement',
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

                  // Approved Amount
                  CustomTextField(
                    controller: _approvedAmountController,
                    textInputType: TextInputType.number,
                    heading: "Approved Amount*",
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

                  // Images section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CustomText(
                            text: "Images",
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                          SizedBox(width: 2.w),
                          IconButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: pinkColor,
                            ),
                            onPressed: () async {
                              await _selectImage();
                            },
                            icon: const Icon(
                              Icons.add_photo_alternate,
                              color: whiteColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_selectedImages.isNotEmpty)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _selectedImages.map((image) {
                            return GestureDetector(
                              onTap: () {
                                _showImageDialog(image);
                              },
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(color: pinkColor),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(
                                        image,
                                        width: 60,
                                        height: 60,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: -8,
                                    right: -8,
                                    child: IconButton(
                                      style: IconButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        backgroundColor: whiteColor,
                                        minimumSize: Size(4.w, 2.h),
                                      ),
                                      icon: const Icon(
                                        Icons.close,
                                        color: darkGreyColor,
                                        size: 16,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _selectedImages.remove(image);
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ),

                  SizedBox(height: 1.5.h),

                  // Checkbox
                  Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Checkbox(
                          value: _addToClientInvoice,
                          onChanged: (value) {
                            setState(() {
                              _addToClientInvoice = value ?? false;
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

                  // Add Reimbursement Button
                  // Add Reimbursement Button
                  CustomButton(
                    width: 60.w,
                    onTap: () async {
                      // Validate and save reimbursement
                      if (_dateController.text.isEmpty ||
                          _categoryController.text.isEmpty ||
                          _approvedAmountController.text.isEmpty ||
                          _approvedAmountController.text == "0") {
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
                      final success = await controller.addReimbursementByAdmin(
                        eventId: eventId,
                        contractorId: contractorId ?? '',
                        reimbursementType: 'Other',
                        expanseDate: formattedDate,
                        claimAmount: _approvedAmountController.text,
                        approvedAmount: _approvedAmountController.text,
                        reimbursementCategoryType: _categoryController.text,
                        reimburseAddInClientInvoice: _addToClientInvoice,
                        notes: _notesController.text,
                        images:
                            _selectedImages.isNotEmpty ? _selectedImages : null,
                        positionId:
                            positionId!, // COMPULSORY - using ! to assert it's not null
                        isLinkToContractor: isLinkedToContractor,
                        isReimbursementAttachedToPosition: isLinkedToPosition,
                      );

                      if (success) {
                        // Update local list with fresh data from controller
                        final updatedReimbursements = contractorId != null
                            ? controller.reimbursements
                                .where((r) => r.contractorId == contractorId)
                                .toList()
                            : <ReimbursementModel>[];

                        setState(() {
                          reimbursements = updatedReimbursements;
                          _showDraft = false;
                          // Clear fields
                          _dateController.clear();
                          _categoryController.clear();
                          _approvedAmountController.text = "0";
                          _notesController.clear();
                          _addToClientInvoice = false;
                          _selectedImages.clear();
                          _linkType = 'contractor';
                        });
                      }

                      if (isNewDraft) {
                        Future.delayed(const Duration(milliseconds: 800), () {
                          Get.back();
                        });
                      }
                    },
                    color: pinkColor,
                    title: "Add Reimbursement",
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
                    _approvedAmountController.text = "0";
                    _notesController.clear();
                    _addToClientInvoice = true;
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

  Widget _buildAmountInfo(String label, String amount) {
    return Row(
      children: [
        CustomText(
          text: label,
          textColor: greenColor,
          textSize: 11,
          fontWeight: FontWeight.w500,
        ),
        SizedBox(width: 2.w),
        CustomText(
          text: amount,
          textColor: whiteColor,
          textSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ],
    );
  }

  Widget _buildReimbursementCard(ReimbursementModel reimbursement) {
    final isExpanded = _expandedReimbursements[reimbursement.id] ?? false;
    final isPending =
        reimbursement.reImbursementStatus.toLowerCase() == 'pending';

    // Initialize controllers for pending reimbursements
    if (isPending) {
      if (!_approvedAmountControllers.containsKey(reimbursement.id)) {
        _approvedAmountControllers[reimbursement.id] = TextEditingController(
          text: reimbursement.approvedAmount.toStringAsFixed(0),
        );
      }
      if (!_categoryControllers.containsKey(reimbursement.id)) {
        _categoryControllers[reimbursement.id] = TextEditingController(
          text: reimbursement.reImbursementCategoryType.isNotEmpty
              ? reimbursement.reImbursementCategoryType
              : reimbursement.reImbursementType,
        );
      }
      if (!_clientInvoiceValues.containsKey(reimbursement.id)) {
        _clientInvoiceValues[reimbursement.id] =
            reimbursement.reImburseAddInClientInvoice;
      }
    }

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
                _expandedReimbursements[reimbursement.id] = !isExpanded;
              });
            },
            child: Container(
              padding: EdgeInsets.all(3.w),
              child: Row(
                children: [
                  // Left side - Type and Date
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text:
                              reimbursement.reImbursementCategoryType.isNotEmpty
                                  ? reimbursement.reImbursementCategoryType
                                  : reimbursement.reImbursementType,
                          textColor: whiteColor,
                          textSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(height: 0.5.h),
                        CustomText(
                          text: CustomWidgets.formattedStringDates(
                              reimbursement.expanseDate),
                          textColor: whiteColor,
                          textSize: isTab() ? 3.8.sp : 10,
                        ),
                      ],
                    ),
                  ),

                  // Status
                  // Status
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                    decoration: BoxDecoration(
                      color: reimbursement.reImbursementStatus.toLowerCase() ==
                              'accepted'
                          ? greenColor.withOpacity(0.2)
                          : reimbursement.reImbursementStatus.toLowerCase() ==
                                  'rejected'
                              ? redColor.withOpacity(0.2)
                              : orangeColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: CustomText(
                      text: reimbursement.reImbursementStatus,
                      textColor: reimbursement.reImbursementStatus
                                  .toLowerCase() ==
                              'accepted'
                          ? greenColor
                          : reimbursement.reImbursementStatus.toLowerCase() ==
                                  'rejected'
                              ? redColor
                              : orangeColor,
                      textSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  SizedBox(width: 2.w),

                  // Actions
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          CustomAlertDialog.showAlertDialog(
                            onTap: () async {
                              Get.back();
                              final success =
                                  await controller.deleteReimbursementDeduction(
                                id: reimbursement.id,
                                eventId: eventId,
                              );

                              if (success) {
                                // Clean up controllers and state
                                _approvedAmountControllers[reimbursement.id]
                                    ?.dispose();
                                _approvedAmountControllers
                                    .remove(reimbursement.id);
                                _categoryControllers[reimbursement.id]
                                    ?.dispose();
                                _categoryControllers.remove(reimbursement.id);
                                _clientInvoiceValues.remove(reimbursement.id);
                                _showPendingCategorySuggestions
                                    .remove(reimbursement.id); // Add this line

                                // Update local list
                                final updatedReimbursements = controller
                                    .reimbursements
                                    .where(
                                        (r) => r.contractorId == contractorId)
                                    .toList();

                                setState(() {
                                  reimbursements = updatedReimbursements;
                                });
                              }
                            },
                            title: "Delete Reimbursement",
                            subTitle:
                                "Are you sure you want to remove this reimbursement?",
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
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                // Close category suggestions when tapping outside
                if (_showPendingCategorySuggestions[reimbursement.id] == true) {
                  setState(() {
                    _showPendingCategorySuggestions[reimbursement.id] = false;
                  });
                }
              },
              child: Container(
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: whiteColor.withOpacity(0.2)),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Reimbursement ID and Position
                    _buildDetailRow(
                      "Reimbursement ID:",
                      reimbursement.id,
                    ),
                    if (reimbursement.positionName != null &&
                        reimbursement.positionStartDate != null)
                      _buildDetailRow(
                        "Position:",
                        "${reimbursement.positionName}${reimbursement.positionOrder != null && reimbursement.positionOrder! > 0 ? '-${reimbursement.positionOrder}' : ''}  ${CustomWidgets.formattedStringDates(reimbursement.positionStartDate!)}",
                      ),

                    SizedBox(height: 1.h),

                    // Type Dropdown
                    _buildDropdownField(
                      label: "Type*",
                      value: reimbursement.reImbursementType.isEmpty
                          ? "none"
                          : reimbursement.reImbursementType,
                      items: [
                        "Other",
                        "Parking",
                        "Equipment",
                      ],
                    ),

                    SizedBox(height: 1.h),

                    // Explanation TextField (only if not empty)
                    if (reimbursement.explanation != null &&
                        reimbursement.explanation!.isNotEmpty)
                      Column(
                        children: [
                          _buildTextField(
                            label: "Explanation*",
                            initialValue: reimbursement.explanation!,
                          ),
                          SizedBox(height: 1.h),
                        ],
                      ),

                    // Gear Description (only if not empty)
                    if (reimbursement.gearDescription != null &&
                        reimbursement.gearDescription!.isNotEmpty)
                      Column(
                        children: [
                          _buildTextField(
                            label: "Gear Description*",
                            initialValue: reimbursement.gearDescription!,
                          ),
                          SizedBox(height: 1.h),
                        ],
                      ),

                    // Date of Expense
                    _buildDateField(
                      label: "Date of Expense*",
                      date: reimbursement.expanseDate,
                    ),

                    SizedBox(height: 1.h),

                    // Claimed Amount
                    _buildAmountField(
                      label: "Claimed Amount*",
                      amount: reimbursement.claimAmount,
                    ),

                    SizedBox(height: 1.h),

// Approved Amount - EDITABLE if pending
                    if (isPending)
                      _buildEditableAmountField(
                        label: "Approved Amount*",
                        controller:
                            _approvedAmountControllers[reimbursement.id]!,
                      )
                    else
                      _buildAmountField(
                        label: "Approved Amount*",
                        amount: reimbursement.approvedAmount,
                      ),

                    SizedBox(height: 1.h),

                    // Notes
                    _buildTextField(
                      label: "Notes",
                      initialValue: reimbursement.notes ?? '',
                      maxLines: 3,
                    ),

                    SizedBox(height: 1.h),

                    // Images (only if exists)
                    if (reimbursement.parkingImage != null &&
                        reimbursement.parkingImage!.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CustomText(
                            text: "Images",
                            textColor: whiteColor,
                            textSize: 11,
                          ),
                          SizedBox(height: 1.h),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children:
                                reimbursement.parkingImage!.map((imageData) {
                              return GestureDetector(
                                onTap: () {
                                  _showNetworkImageDialog(imageData.url ?? '');
                                },
                                child: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: pinkColor),
                                    image: DecorationImage(
                                      image: NetworkImage(imageData.url ?? ''),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          SizedBox(height: 1.h),
                        ],
                      ),

// Category - EDITABLE if pending (ONLY ONE - remove duplicate)
                    if (isPending)
                      _buildEditableCategoryField(
                        label: "Category*",
                        categoryController:
                            _categoryControllers[reimbursement.id]!,
                        reimbursementId: reimbursement.id,
                      )
                    else
                      _buildTextField(
                        label: "Category",
                        initialValue:
                            reimbursement.reImbursementCategoryType.isNotEmpty
                                ? reimbursement.reImbursementCategoryType
                                : reimbursement.reImbursementType,
                      ),

                    SizedBox(height: 1.h),

                    // Checkbox - EDITABLE if pending
                    Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: Checkbox(
                            value: isPending
                                ? _clientInvoiceValues[reimbursement.id] ??
                                    false
                                : reimbursement.reImburseAddInClientInvoice,
                            onChanged: isPending
                                ? (value) {
                                    setState(() {
                                      _clientInvoiceValues[reimbursement.id] =
                                          value ?? false;
                                    });
                                  }
                                : null,
                            side: const BorderSide(color: whiteColor),
                            checkColor: Colors.black,
                            fillColor: MaterialStateProperty.resolveWith(
                              (states) =>
                                  states.contains(MaterialState.selected)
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

                    // Green message based on attachment
                    CustomText(
                      text: reimbursement.isReimbursementAttachedToPosition
                          ? "This reimbursement is linked to a position. If the contractor assigned to this position changes, the reimbursement will automatically transfer to the new contractor."
                          : "This reimbursement is linked directly to the contractor.",
                      textColor: greenColor,
                      textSize: 9,
                    ),

                    // Accept/Reject buttons (only for Pending status)
                    if (isPending)
                      Column(
                        children: [
                          SizedBox(height: 2.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Accept Button
                              Expanded(
                                child: CustomButton(
                                  onTap: () {
                                    // Get updated values
                                    final approvedAmount =
                                        _approvedAmountControllers[
                                                    reimbursement.id]
                                                ?.text ??
                                            reimbursement.approvedAmount
                                                .toString();
                                    final category =
                                        _categoryControllers[reimbursement.id]
                                                ?.text ??
                                            reimbursement
                                                .reImbursementCategoryType;
                                    final addToClientInvoice =
                                        _clientInvoiceValues[
                                                reimbursement.id] ??
                                            reimbursement
                                                .reImburseAddInClientInvoice;

                                    // Show confirmation dialog
                                    CustomAlertDialog.showAlertDialog(
                                      onTap: () async {
                                        Get.back();
                                        final success = await controller
                                            .updateReimbursementStatus(
                                          eventId: eventId,
                                          reimbursementDeductionId:
                                              reimbursement.id,
                                          status: "Accepted",
                                          approvedAmount: approvedAmount,
                                          categoryType: category,
                                          addToClientInvoice:
                                              addToClientInvoice,
                                        );

                                        if (success) {
                                          // Clean up controllers
                                          _approvedAmountControllers[
                                                  reimbursement.id]
                                              ?.dispose();
                                          _approvedAmountControllers
                                              .remove(reimbursement.id);
                                          _categoryControllers[reimbursement.id]
                                              ?.dispose();
                                          _categoryControllers
                                              .remove(reimbursement.id);
                                          _clientInvoiceValues
                                              .remove(reimbursement.id);
                                          _showPendingCategorySuggestions
                                              .remove(reimbursement.id);

                                          // Update local list
                                          final updatedReimbursements =
                                              controller.reimbursements
                                                  .where((r) =>
                                                      r.contractorId ==
                                                      contractorId)
                                                  .toList();

                                          setState(() {
                                            reimbursements =
                                                updatedReimbursements;
                                          });
                                        }
                                      },
                                      title: "Approve Reimbursement",
                                      subTitle:
                                          "Are you sure you want to approve the reimbursement?",
                                      btnText: "Accept",
                                    );
                                  },
                                  color: greenColor,
                                  title: "Accept",
                                ),
                              ),
                              SizedBox(width: 3.w),
                              // Reject Button
                              Expanded(
                                child: CustomButton(
                                  onTap: () {
                                    _showRejectReasonDialog(reimbursement);
                                  },
                                  color: redColor,
                                  title: "Reject",
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEditableAmountField({
    required String label,
    required TextEditingController controller,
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
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.0.h),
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
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    color: whiteColor,
                    fontSize: 16,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEditableCategoryField({
    required String label,
    required TextEditingController categoryController,
    required String reimbursementId,
  }) {
    final showSuggestions =
        _showPendingCategorySuggestions[reimbursementId] ?? false;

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
              Expanded(
                child: TextField(
                  controller: categoryController,
                  style: const TextStyle(
                    color: whiteColor,
                    fontSize: 16,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Type or select category',
                    hintStyle: TextStyle(
                      color: whiteColor.withOpacity(0.5),
                      fontSize: 16,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onTap: () {
                    setState(() {
                      // Close other open suggestions first
                      _showPendingCategorySuggestions.forEach((key, value) {
                        if (key != reimbursementId) {
                          _showPendingCategorySuggestions[key] = false;
                        }
                      });
                      _showPendingCategorySuggestions[reimbursementId] = true;
                    });
                  },
                  onChanged: (value) {
                    setState(() {
                      // Trigger rebuild to filter suggestions
                    });
                  },
                ),
              ),
              InkWell(
                onTap: () {
                  setState(() {
                    _showPendingCategorySuggestions[reimbursementId] =
                        !showSuggestions;
                  });
                },
                child: Icon(
                  showSuggestions
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: whiteColor,
                  size: 20,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 1.h),

        // Suggestions List
        if (showSuggestions)
          Obx(() {
            final categories = controller.reimbursementCategories;

            // Filter categories based on input
            final filteredCategories = categoryController.text.isEmpty
                ? categories
                : categories
                    .where((cat) => cat
                        .toLowerCase()
                        .contains(categoryController.text.toLowerCase()))
                    .toList();

            if (filteredCategories.isEmpty) {
              return const SizedBox.shrink();
            }

            return Container(
              constraints: BoxConstraints(maxHeight: 20.h),
              decoration: BoxDecoration(
                border: Border.all(color: pinkColor.withOpacity(0.5)),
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
                        categoryController.text = category;
                        _showPendingCategorySuggestions[reimbursementId] =
                            false;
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                  .reimbursementCategoriesData
                                  .firstWhereOrNull((c) => c.name == category);

                              if (categoryObj != null) {
                                CustomAlertDialog.showAlertDialog(
                                  onTap: () async {
                                    Get.back();
                                    await controller.deleteCategory(
                                      categoryId: categoryObj.id,
                                      type: 'reimbursement',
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

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
  }) {
    // Check if value exists in items, if not show as "Other"
    final displayValue = value.isEmpty
        ? "none"
        : items.contains(value)
            ? value
            : "Other";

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
                text: displayValue,
                textColor: whiteColor,
                textSize: 11,
              ),
              const Icon(Icons.arrow_drop_down, color: whiteColor, size: 20),
            ],
          ),
        ),
      ],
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
                text: initialValue.isEmpty
                    ? "Add ${label.toLowerCase()}"
                    : initialValue,
                textColor: initialValue.isEmpty
                    ? whiteColor.withOpacity(0.3)
                    : whiteColor,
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

  Future<void> _selectImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _selectedImages.add(File(image.path));
      });
    }
  }

  void _showImageDialog(File image) {
    Get.dialog(
      Dialog(
        backgroundColor: whiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  image,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNetworkImageDialog(String imageUrl) {
    Get.dialog(
      Dialog(
        backgroundColor: whiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        color: pinkColor,
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(Icons.error, color: redColor, size: 50),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLinkTypeSection() {
    final bool hasContractor = contractorId != null && contractorId!.isNotEmpty;
    final bool hasPosition = positionId != null && positionId!.isNotEmpty;

    // Neither selected
    if (!hasContractor && !hasPosition) {
      return const CustomText(
        text: "This reimbursement is not linked to any contractor or position.",
        textColor: greenColor,
        textSize: 9,
      );
    }

    // Only contractor selected
    if (hasContractor && !hasPosition) {
      return const CustomText(
        text: "This reimbursement is linked directly to the contractor.",
        textColor: greenColor,
        textSize: 9,
      );
    }

    // Only position selected
    if (!hasContractor && hasPosition) {
      return const CustomText(
        text:
            "This reimbursement is linked directly to the position. If the contractor assigned to this position changes, the reimbursement will automatically transfer to the new contractor.",
        textColor: greenColor,
        textSize: 9,
      );
    }

    // Both selected - show radio buttons
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CustomText(
          text: "Link this reimbursement to:",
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

        // Position option
      ],
    );
  }

  void _showRejectReasonDialog(ReimbursementModel reimbursement) {
    final TextEditingController reasonController = TextEditingController();

    Get.dialog(
      Dialog(
        backgroundColor: blackColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: pinkColor, width: 2),
        ),
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: CustomText(
                  text: "Reason for the changes",
                  textColor: whiteColor,
                  textSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  border: Border.all(color: whiteColor.withOpacity(0.5)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: reasonController,
                  maxLines: 5,
                  style: const TextStyle(
                    color: whiteColor,
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter reason...',
                    hintStyle: TextStyle(
                      color: whiteColor.withOpacity(0.5),
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomButton(
                    width: 30.w,
                    onTap: () async {
                      if (reasonController.text.isEmpty) {
                        CustomWidgets.errorSnackBar(
                          content: "Please enter a reason",
                        );
                        return;
                      }

                      Get.back(); // Close dialog

                      final category =
                          _categoryControllers[reimbursement.id]?.text ??
                              reimbursement.reImbursementCategoryType;

                      final success =
                          await controller.updateReimbursementStatus(
                        eventId: eventId,
                        reimbursementDeductionId: reimbursement.id,
                        status: "Rejected",
                        categoryType: category,
                        rejectReason: reasonController.text,
                      );

                      if (success) {
                        // Clean up controllers
                        _approvedAmountControllers[reimbursement.id]?.dispose();
                        _approvedAmountControllers.remove(reimbursement.id);
                        _categoryControllers[reimbursement.id]?.dispose();
                        _categoryControllers.remove(reimbursement.id);
                        _clientInvoiceValues.remove(reimbursement.id);
                        _showPendingCategorySuggestions
                            .remove(reimbursement.id);

                        // Update local list
                        final updatedReimbursements = controller.reimbursements
                            .where((r) => r.contractorId == contractorId)
                            .toList();

                        setState(() {
                          reimbursements = updatedReimbursements;
                        });
                      }
                    },
                    color: pinkColor,
                    title: "Save Edits",
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDraftPositionDialog(List<Map<String, String>> positions) {
    Get.dialog(
      Dialog(
        backgroundColor: blackColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: pinkColor, width: 2),
        ),
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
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
              Container(
                constraints: BoxConstraints(maxHeight: 40.h),
                decoration: BoxDecoration(
                  border: Border.all(color: pinkColor),
                  borderRadius: BorderRadius.circular(8),
                  color: blackColor,
                ),
                child: positions.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: CustomText(
                            text: "No positions available",
                            textColor: whiteColor,
                            textSize: 12,
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(8),
                        itemCount: positions.length,
                        itemBuilder: (context, index) {
                          final position = positions[index];

                          return InkWell(
                            onTap: () {
                              final startDate = position['startDate'];
                              setState(() {
                                // Update position
                                positionId = position['id'];
                                positionName = position['name'];

                                // Update contractor from position if available
                                if (position['contractorId'] != null &&
                                    position['contractorId']!.isNotEmpty) {
                                  contractorId = position['contractorId'];
                                  contractorName = position['contractorName'];
                                }

                                // Prefill date from position start date
                                if (startDate != null && startDate.isNotEmpty) {
                                  try {
                                    final date = DateTime.parse(startDate);
                                    _dateController.text =
                                        "${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}";
                                  } catch (e) {
                                    // Keep existing date if parsing fails
                                  }
                                }
                              });
                              Get.back();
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
                                    textColor:
                                        (position['contractorName'] != null &&
                                                position['contractorName']!
                                                    .isNotEmpty)
                                            ? whiteColor.withOpacity(0.7)
                                            : Colors.orange.withOpacity(0.7),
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
          ),
        ),
      ),
    );
  }

  String _getContractorDisplayName(dynamic contractor) {
    if (contractor == null) return '';

    String name;
    if (contractor.preferredName != null &&
        contractor.preferredName!.isNotEmpty) {
      name = contractor.preferredName!;
    } else {
      final firstName = contractor.firstName ?? '';
      final lastName = contractor.lastName ?? '';
      name = '$firstName $lastName'.trim();
    }

    final profileId = contractor.profileId;
    return '$name${(profileId != null && profileId.toString().isNotEmpty) ? ' ($profileId)' : ''}';
  }

  void _showDraftPositionSelectionDialog() {
    String? selectedContractorId;
    String? selectedContractorName;
    String? selectedPositionId;
    String? selectedPositionName;
    String? selectedPosName;
    String? selectedPositionOrder;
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

                  // Select Position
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
                          // Filter: only show positions with matching contractorId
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

                  // Position Dropdown List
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

                      // Update screen state with selected values
                      this.setState(() {
                        positionId = selectedPositionId;
                        positionName = selectedPosName != null &&
                                selectedPosName!.isNotEmpty
                            ? '$selectedPosName${selectedPositionOrder != null && selectedPositionOrder != "0" ? '-$selectedPositionOrder' : ''}'
                            : selectedPosName;

                        // Now show the draft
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
                        _approvedAmountController.text = "0";
                        _notesController.clear();
                        _addToClientInvoice = true;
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
}
