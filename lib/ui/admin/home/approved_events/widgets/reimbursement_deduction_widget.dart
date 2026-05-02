import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/reimbursement_deduction_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../../network/model/admin_model/reimbursement_deduction_model.dart';
import '../../../../../routes/Routes.dart';
import '../../helper/contractor_compliance_helper.dart';
import '../controller/admin_approved_event_and_positions_controller.dart';
import '../deduction_detail_screen.dart';
import '../reimbursement_detail_screen.dart';

class ReimbursementDeductionWidget extends StatefulWidget {
  final String eventId;
  final VoidCallback? onRefresh;

  const ReimbursementDeductionWidget({
    super.key,
    required this.eventId,
    this.onRefresh,
  });

  @override
  State<ReimbursementDeductionWidget> createState() =>
      _ReimbursementDeductionWidgetState();
}

class _ReimbursementDeductionWidgetState
    extends State<ReimbursementDeductionWidget> {
  final ScrollController _reimbursementScrollController = ScrollController();
  final ScrollController _deductionScrollController = ScrollController();
  final ScrollController _reimbursementHorizontalScrollController =
      ScrollController();
  final ScrollController _deductionHorizontalScrollController =
      ScrollController();
  final positionsController =
      Get.find<AdminApprovedEventAndPositionsController>();

  late ReimbursementDeductionController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(ReimbursementDeductionController());
    _loadData();
    _setupScrollListeners();
  }

  void _loadData() {
    controller.fetchReimbursementsAndDeductions(eventId: widget.eventId);
  }

  void _setupScrollListeners() {
    _reimbursementScrollController.addListener(() {
      if (_reimbursementScrollController.position.pixels >=
          _reimbursementScrollController.position.maxScrollExtent - 100) {
        controller.loadMoreReimbursements();
      }
    });

    _deductionScrollController.addListener(() {
      if (_deductionScrollController.position.pixels >=
          _deductionScrollController.position.maxScrollExtent - 100) {
        controller.loadMoreDeductions();
      }
    });
  }

  @override
  void dispose() {
    _reimbursementScrollController.dispose();
    _deductionScrollController.dispose();
    _reimbursementHorizontalScrollController.dispose();
    _deductionHorizontalScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(
          child: CustomWidgets.cupertino(),
        );
      }

      return RefreshIndicator(
        backgroundColor: pinkColor,
        color: whiteColor,
        onRefresh: () async {
          controller.resetPagination();
          await controller.fetchReimbursementsAndDeductions(
            eventId: widget.eventId,
          );
          if (widget.onRefresh != null) {
            widget.onRefresh!();
          }
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SizedBox(height: 2.h),

              // Reimbursements Section
              _buildReimbursementsSection(),

              SizedBox(height: 3.h),

              // Deductions Section
              _buildDeductionsSection(),

              SizedBox(height: 2.h),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildReimbursementsSection() {
    // Group reimbursements - special handling for N/A contractors
    Map<String, List<ReimbursementModel>> groupedReimbursements = {};

    for (var reimbursement in controller.reimbursements) {
      final contractorName =
          controller.getContractorName(reimbursement.contractorId);

      // For N/A contractors, group by position instead
      if (contractorName == 'N/A') {
        final positionKey =
            '${reimbursement.contractorId}_${reimbursement.positionId ?? 'no_position'}';
        if (!groupedReimbursements.containsKey(positionKey)) {
          groupedReimbursements[positionKey] = [];
        }
        groupedReimbursements[positionKey]!.add(reimbursement);
      } else {
        // For normal contractors, group by contractorId as before
        if (!groupedReimbursements.containsKey(reimbursement.contractorId)) {
          groupedReimbursements[reimbursement.contractorId] = [];
        }
        groupedReimbursements[reimbursement.contractorId]!.add(reimbursement);
      }
    }

    return _buildSection(
      title: "Reimbursements",
      scrollController: _reimbursementScrollController,
      horizontalScrollController: _reimbursementHorizontalScrollController,
      itemCount: groupedReimbursements.length,
      isLoadingMore: controller.isLoadingMoreReimbursements.value,
      hasMore: controller.hasMoreReimbursements.value,
      onAdd: () {
        _showAddReimbursementDialog();
      },
      itemBuilder: (index) {
        final groupKey = groupedReimbursements.keys.elementAt(index);
        final reimbursementsList = groupedReimbursements[groupKey]!;
        final contractorId = reimbursementsList.first.contractorId;
        final contractorName = controller.getContractorName(contractorId);
        final contractorObj = controller.allContractors
            .firstWhereOrNull((c) => c.id == contractorId);
        final bool isCompliant =
            ContractorComplianceHelper.isContractorCompliant(contractorObj);

        // Combine all types for this group
        final types = reimbursementsList
            .map((r) => r.reImbursementType)
            .where((type) => type.isNotEmpty && type.toLowerCase() != 'none')
            .toSet()
            .join(", ");

        // Get position names - for N/A, show only this group's position
        final positionNames = reimbursementsList
            .map((r) {
              final name = r.positionName ?? '';
              final suffix = r.positionOrder ?? 0;
              if (name.isEmpty) return '';
              return suffix > 0 ? '$name-$suffix' : name;
            })
            .where((name) => name.isNotEmpty)
            .toSet()
            .join(", ");

        // Get status counts
        final acceptedCount = reimbursementsList
            .where((r) => r.reImbursementStatus.toLowerCase() == 'accepted')
            .length;

        final pendingCount = reimbursementsList
            .where((r) => r.reImbursementStatus.toLowerCase() == 'pending')
            .length;

        final rejectedCount = reimbursementsList
            .where((r) => r.reImbursementStatus.toLowerCase() == 'rejected')
            .length;

        // Build status string
        List<String> statusParts = [];
        if (acceptedCount > 0) {
          statusParts.add("Accepted: $acceptedCount");
        }
        if (pendingCount > 0) {
          statusParts.add("Pending: $pendingCount");
        }
        if (rejectedCount > 0) {
          statusParts.add("Rejected: $rejectedCount");
        }

        final status =
            statusParts.isNotEmpty ? statusParts.join(", ") : "No Status";

        return _buildTableRow(
          contractorName: contractorName,
          isCompliant: isCompliant,
          positionName: positionNames.isEmpty ? "N/A" : positionNames,
          type: types.isEmpty ? "none" : types,
          status: status,
          onViewDetails: () {
            print("View Reimbursement Details for contractor: $contractorId");
            _showContractorReimbursements(contractorName, reimbursementsList);
          },
        );
      },
      typeLabel: "Reimbursement Type",
      emptyMessage: "No reimbursements available",
    );
  }

  void _showContractorReimbursements(
    String contractorName,
    List<ReimbursementModel> reimbursements,
  ) {
    final contractorId = reimbursements.first.contractorId;

    // Update to include suffix
    final positionNames = reimbursements
        .map((r) {
          final name = r.positionName ?? '';
          final suffix = r.positionOrder ?? 0;
          if (name.isEmpty) return '';
          return suffix > 0 ? '$name-$suffix' : name;
        })
        .where((name) => name.isNotEmpty)
        .toSet()
        .join(", ");

    Get.toNamed(
      Routes.reimbursementDetailScreen,
      arguments: {
        'contractorName': contractorName,
        'contractorId': contractorId,
        'eventId': widget.eventId,
        'reimbursements': reimbursements,
        'positionName': positionNames,
      },
    );
  }

  void _showAddReimbursementDialog() {
    String? selectedContractorId;
    String? selectedContractorName;
    String? selectedPositionId;
    String? selectedPositionName;
    String? positionName;
    bool isDropdownOpen = false;
    bool isPositionDropdownOpen = false;
    List<Map<String, String>> contractorPositions = [];
    String? selectedPositionStartDate;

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
                        text: "Add Reimbursement",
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

                  // Select Position (NOW FIRST)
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
                      // Load positions - filtered by contractor if selected
                      contractorPositions = [];
                      for (var session in positionsController.sessionsList) {
                        final sessionId = session.sId ?? '';
                        final positions =
                            positionsController.sessionPositions[sessionId] ??
                                [];

                        for (var position in positions) {
                          if (position.isBackupPosition != true) {
                            final posContractorId =
                                position.assignedContractor?.id ?? '';

                            // Filter by selected contractor if one is selected
                            if (selectedContractorId != null &&
                                posContractorId != selectedContractorId) {
                              continue;
                            }

                            // Check if contractor is provisional
                            final isProvisionalContractor =
                                position.outSourceContractorId != null
                                    ? position.outSourceContractorId
                                            ?.isProvisionalContractor ??
                                        false
                                    : position.assignedContractor
                                            ?.isProvisionalContractor ??
                                        false;

                            // Skip positions with provisional contractors
                            if (isProvisionalContractor) {
                              continue;
                            }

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
                        isDropdownOpen = false;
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
                                // Update contractor from position
                                if (position['contractorId'] != null &&
                                    position['contractorId']!.isNotEmpty) {
                                  selectedContractorId =
                                      position['contractorId'];
                                  selectedContractorName =
                                      position['contractorName'];
                                } else {
                                  selectedContractorId = null;
                                  selectedContractorName = null;
                                }

                                selectedPositionId = position['id'];
                                positionName = position['name'];
                                selectedPositionName =
                                    '${position['name'] ?? ""}'
                                    '${position['positionOrder'] != null && position['positionOrder'] != "0" ? " -${position['positionOrder']}" : ""} - ${CustomWidgets.formattedStringDates(position['startDate'] ?? '')}';
                                isPositionDropdownOpen = false;
                                selectedPositionStartDate =
                                    position['startDate'];
                              });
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
                      child: Center(
                        child: CustomText(
                          text: selectedContractorId != null
                              ? "No positions available for this contractor"
                              : "No positions available",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: 2.h),

                  // Select Contractor (NOW SECOND AND OPTIONAL)
                  const CustomText(
                    text: "Select Contractor (Optional)",
                    textColor: whiteColor,
                    textSize: 12,
                    fontWeight: FontWeight.w300,
                  ),
                  SizedBox(height: 1.h),

                  // Contractor Dropdown Field
                  InkWell(
                    onTap: () {
                      setState(() {
                        isDropdownOpen = !isDropdownOpen;
                        isPositionDropdownOpen = false;
                      });
                    },
                    child: Container(
                      height: 6.h,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        border: Border.all(color: whiteColor, width: 0.8),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              selectedContractorName ?? "Select Contractor",
                              style: TextStyle(
                                fontSize: isTab() ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                                color: selectedContractorName == null
                                    ? lightWhiteColor
                                    : whiteColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            isDropdownOpen
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: whiteColor,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Contractor Dropdown List
                  if (isDropdownOpen) ...[
                    SizedBox(height: 1.h),
                    Container(
                      constraints: BoxConstraints(maxHeight: 30.h),
                      decoration: BoxDecoration(
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(8),
                        color: blackColor,
                      ),
                      child: Obx(() {
                        Map<String, String> contractorsFromPositions = {};

                        for (var session in positionsController.sessionsList) {
                          final sessionId = session.sId ?? '';
                          final positions =
                              positionsController.sessionPositions[sessionId] ??
                                  [];

                          for (var position in positions) {
                            if (position.isBackupPosition != true) {
                              final contractor = position.assignedContractor;

                              if (contractor != null) {
                                final contractorId = contractor.id ?? '';

                                // Filter by selected position if one is selected
                                if (selectedPositionId != null) {
                                  final posId = position.sId ?? '';
                                  if (posId != selectedPositionId) {
                                    continue;
                                  }
                                }

                                String contractorName = '';
                                if (contractor.preferredName != null &&
                                    contractor.preferredName!.isNotEmpty) {
                                  contractorName = contractor.preferredName!;
                                } else {
                                  final firstName = contractor.firstName ?? '';
                                  final lastName = contractor.lastName ?? '';
                                  contractorName =
                                      '$firstName $lastName'.trim();
                                }

                                // Append profileId if available
                                final profileId = contractor.profileId;
                                if (profileId != null && profileId.isNotEmpty) {
                                  contractorName =
                                      '$contractorName ($profileId)';
                                }

                                if (contractorId.isNotEmpty &&
                                    contractorName.isNotEmpty) {
                                  contractorsFromPositions[contractorId] =
                                      contractorName;
                                }
                              }
                            }
                          }
                        }

                        if (positionsController.sessionsList.isNotEmpty &&
                            positionsController.sessionPositions.isEmpty) {
                          return CustomWidgets.cupertino();
                        }

                        if (contractorsFromPositions.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: EdgeInsets.all(20.0),
                              child: CustomText(
                                text: selectedPositionId != null
                                    ? "No contractor assigned to this position"
                                    : "No contractors available",
                                textColor: whiteColor,
                                textSize: 12,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(8),
                          itemCount: contractorsFromPositions.length,
                          itemBuilder: (context, index) {
                            final contractorId =
                                contractorsFromPositions.keys.elementAt(index);
                            final contractorName =
                                contractorsFromPositions[contractorId]!;

                            return InkWell(
                              onTap: () {
                                setState(() {
                                  selectedContractorId = contractorId;
                                  selectedContractorName = contractorName;
                                  isDropdownOpen = false;

                                  // Clear position selection when contractor changes
                                  if (selectedPositionId != null) {
                                    // Check if current position belongs to this contractor
                                    bool positionBelongsToContractor = false;
                                    for (var session
                                        in positionsController.sessionsList) {
                                      final sessionId = session.sId ?? '';
                                      final positions = positionsController
                                              .sessionPositions[sessionId] ??
                                          [];

                                      for (var position in positions) {
                                        if (position.sId ==
                                            selectedPositionId) {
                                          final posContractorId =
                                              position.assignedContractor?.id ??
                                                  '';
                                          if (posContractorId == contractorId) {
                                            positionBelongsToContractor = true;
                                            break;
                                          }
                                        }
                                      }
                                      if (positionBelongsToContractor) break;
                                    }

                                    // Clear position if it doesn't belong to new contractor
                                    if (!positionBelongsToContractor) {
                                      selectedPositionId = null;
                                      selectedPositionName = null;
                                      positionName = null;
                                    }
                                  }
                                });
                              },
                              child: Container(
                                margin: EdgeInsets.only(bottom: 1.h),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  border: Border.all(color: pinkColor),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: CustomText(
                                  text: contractorName,
                                  textColor: whiteColor,
                                  textSize: 10,
                                ),
                              ),
                            );
                          },
                        );
                      }),
                    ),
                  ],

                  SizedBox(height: 3.h),

                  // Create Reimbursement Button
                  InkWell(
                    onTap: () {
                      // Validation: Position is mandatory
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

                      final contractorId = selectedContractorId;
                      final contractorName = selectedContractorName;
                      final positionId = selectedPositionId;

                      Get.back();
                      Get.toNamed(
                        Routes.reimbursementDetailScreen,
                        arguments: {
                          'contractorName': contractorName,
                          'contractorId': contractorId,
                          'eventId': widget.eventId,
                          'positionId': positionId,
                          'positionName': positionName,
                          'isNewDraft': true,
                          'positionStartDate': selectedPositionStartDate,
                          'reimbursements': contractorId != null
                              ? controller.reimbursements
                                  .where((r) => r.contractorId == contractorId)
                                  .toList()
                              : <ReimbursementModel>[],
                        },
                      )?.then((_) {
                        // _loadData();
                      });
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
                          text: "Create Reimbursement",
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

// Add this helper method to the class
  String _getContractorDisplayName(dynamic contractor) {
    if (contractor == null) return '';

    String name = '';
    if (contractor.preferredName != null &&
        contractor.preferredName!.isNotEmpty) {
      name = contractor.preferredName!;
    } else {
      final firstName = contractor.firstName ?? '';
      final lastName = contractor.lastName ?? '';
      name = '$firstName $lastName'.trim();
    }

    final profileId = contractor.profileId;
    return "$name${profileId != null ? ' ($profileId)' : ''}";
  }

  void _showAddDeductionDialog() {
    String? selectedContractorId;
    String? selectedContractorName;
    String? selectedPositionId;
    String? selectedPositionName;
    String? positionName;
    bool isDropdownOpen = false;
    bool isPositionDropdownOpen = false;
    List<Map<String, String>> contractorPositions = [];
    String? selectedPositionStartDate;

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
                        text: "Add Deductions",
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

                  // Select Position (NOW FIRST)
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
                      // Load positions - filtered by contractor if selected
                      contractorPositions = [];
                      for (var session in positionsController.sessionsList) {
                        final sessionId = session.sId ?? '';
                        final positions =
                            positionsController.sessionPositions[sessionId] ??
                                [];

                        for (var position in positions) {
                          if (position.isBackupPosition != true) {
                            final posContractorId =
                                position.assignedContractor?.id ?? '';

                            // Filter by selected contractor if one is selected
                            if (selectedContractorId != null &&
                                posContractorId != selectedContractorId) {
                              continue;
                            }

                            // Check if contractor is provisional
                            final isProvisionalContractor =
                                position.outSourceContractorId != null
                                    ? position.outSourceContractorId
                                            ?.isProvisionalContractor ??
                                        false
                                    : position.assignedContractor
                                            ?.isProvisionalContractor ??
                                        false;

                            // Skip positions with provisional contractors
                            if (isProvisionalContractor) {
                              continue;
                            }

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
                        isDropdownOpen = false;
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
                                // Update contractor from position
                                if (position['contractorId'] != null &&
                                    position['contractorId']!.isNotEmpty) {
                                  selectedContractorId =
                                      position['contractorId'];
                                  selectedContractorName =
                                      position['contractorName'];
                                } else {
                                  selectedContractorId = null;
                                  selectedContractorName = null;
                                }

                                selectedPositionId = position['id'];
                                positionName = position['name'];
                                selectedPositionName =
                                    '${position['name'] ?? ""}'
                                    '${position['positionOrder'] != null && position['positionOrder'] != "0" ? " -${position['positionOrder']}" : ""} - ${CustomWidgets.formattedStringDates(position['startDate'] ?? '')}';
                                isPositionDropdownOpen = false;
                                selectedPositionStartDate =
                                    position['startDate'];
                              });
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
                      child: Center(
                        child: CustomText(
                          text: selectedContractorId != null
                              ? "No positions available for this contractor"
                              : "No positions available",
                          textColor: whiteColor,
                          textSize: 12,
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: 2.h),

                  // Select Contractor (NOW SECOND AND OPTIONAL)
                  const CustomText(
                    text: "Select Contractor (Optional)",
                    textColor: whiteColor,
                    textSize: 12,
                    fontWeight: FontWeight.w300,
                  ),
                  SizedBox(height: 1.h),

                  // Contractor Dropdown Field
                  InkWell(
                    onTap: () {
                      setState(() {
                        isDropdownOpen = !isDropdownOpen;
                        isPositionDropdownOpen = false;
                      });
                    },
                    child: Container(
                      height: 6.h,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        border: Border.all(color: whiteColor, width: 0.8),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              selectedContractorName ?? "Select Contractor",
                              style: TextStyle(
                                fontSize: isTab() ? 8.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                                color: selectedContractorName == null
                                    ? lightWhiteColor
                                    : whiteColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(
                            isDropdownOpen
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: whiteColor,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Contractor Dropdown List
                  if (isDropdownOpen) ...[
                    SizedBox(height: 1.h),
                    Container(
                      constraints: BoxConstraints(maxHeight: 30.h),
                      decoration: BoxDecoration(
                        border: Border.all(color: pinkColor),
                        borderRadius: BorderRadius.circular(8),
                        color: blackColor,
                      ),
                      child: Obx(() {
                        Map<String, String> contractorsFromPositions = {};

                        for (var session in positionsController.sessionsList) {
                          final sessionId = session.sId ?? '';
                          final positions =
                              positionsController.sessionPositions[sessionId] ??
                                  [];

                          for (var position in positions) {
                            if (position.isBackupPosition != true) {
                              final contractor = position.assignedContractor;

                              if (contractor != null) {
                                final contractorId = contractor.id ?? '';

                                // Filter by selected position if one is selected
                                if (selectedPositionId != null) {
                                  final posId = position.sId ?? '';
                                  if (posId != selectedPositionId) {
                                    continue;
                                  }
                                }

                                String contractorName = '';
                                if (contractor.preferredName != null &&
                                    contractor.preferredName!.isNotEmpty) {
                                  contractorName = contractor.preferredName!;
                                } else {
                                  final firstName = contractor.firstName ?? '';
                                  final lastName = contractor.lastName ?? '';
                                  contractorName =
                                      '$firstName $lastName'.trim();
                                }

                                // Append profileId if available
                                final profileId = contractor.profileId;
                                if (profileId != null && profileId.isNotEmpty) {
                                  contractorName =
                                      '$contractorName ($profileId)';
                                }

                                if (contractorId.isNotEmpty &&
                                    contractorName.isNotEmpty) {
                                  contractorsFromPositions[contractorId] =
                                      contractorName;
                                }
                              }
                            }
                          }
                        }

                        if (positionsController.sessionsList.isNotEmpty &&
                            positionsController.sessionPositions.isEmpty) {
                          return CustomWidgets.cupertino();
                        }

                        if (contractorsFromPositions.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: EdgeInsets.all(20.0),
                              child: CustomText(
                                text: selectedPositionId != null
                                    ? "No contractor assigned to this position"
                                    : "No contractors available",
                                textColor: whiteColor,
                                textSize: 12,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(8),
                          itemCount: contractorsFromPositions.length,
                          itemBuilder: (context, index) {
                            final contractorId =
                                contractorsFromPositions.keys.elementAt(index);
                            final contractorName =
                                contractorsFromPositions[contractorId]!;

                            return InkWell(
                              onTap: () {
                                setState(() {
                                  selectedContractorId = contractorId;
                                  selectedContractorName = contractorName;
                                  isDropdownOpen = false;

                                  // Clear position selection when contractor changes
                                  if (selectedPositionId != null) {
                                    // Check if current position belongs to this contractor
                                    bool positionBelongsToContractor = false;
                                    for (var session
                                        in positionsController.sessionsList) {
                                      final sessionId = session.sId ?? '';
                                      final positions = positionsController
                                              .sessionPositions[sessionId] ??
                                          [];

                                      for (var position in positions) {
                                        if (position.sId ==
                                            selectedPositionId) {
                                          final posContractorId =
                                              position.assignedContractor?.id ??
                                                  '';
                                          if (posContractorId == contractorId) {
                                            positionBelongsToContractor = true;
                                            break;
                                          }
                                        }
                                      }
                                      if (positionBelongsToContractor) break;
                                    }

                                    // Clear position if it doesn't belong to new contractor
                                    if (!positionBelongsToContractor) {
                                      selectedPositionId = null;
                                      selectedPositionName = null;
                                      positionName = null;
                                    }
                                  }
                                });
                              },
                              child: Container(
                                margin: EdgeInsets.only(bottom: 1.h),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  border: Border.all(color: pinkColor),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: CustomText(
                                  text: contractorName,
                                  textColor: whiteColor,
                                  textSize: 10,
                                ),
                              ),
                            );
                          },
                        );
                      }),
                    ),
                  ],

                  SizedBox(height: 3.h),

                  // Create Deduction Button
                  InkWell(
                    onTap: () {
                      // Validation: Position is mandatory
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

                      final contractorId = selectedContractorId;
                      final contractorName = selectedContractorName;
                      final positionId = selectedPositionId;

                      Get.back();
                      Get.toNamed(
                        Routes.deductionDetailScreen,
                        arguments: {
                          'contractorName': contractorName,
                          'contractorId': contractorId,
                          'eventId': widget.eventId,
                          'positionId': positionId,
                          'positionName': positionName,
                          'isNewDraft': true,
                          'positionStartDate': selectedPositionStartDate,
                          'deductions': contractorId != null
                              ? controller.deductions
                                  .where((d) => d.contractorId == contractorId)
                                  .toList()
                              : <DeductionModel>[],
                        },
                      )?.then((_) {
                        // _loadData();
                      });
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
                          text: "Create Deduction",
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

  Widget _buildDeductionsSection() {
    // Group deductions - special handling for N/A contractors
    Map<String, List<DeductionModel>> groupedDeductions = {};

    for (var deduction in controller.deductions) {
      final contractorName =
          controller.getContractorName(deduction.contractorId);

      // For N/A contractors, group by position instead
      if (contractorName == 'N/A') {
        final positionKey =
            '${deduction.contractorId}_${deduction.positionId ?? 'no_position'}';
        if (!groupedDeductions.containsKey(positionKey)) {
          groupedDeductions[positionKey] = [];
        }
        groupedDeductions[positionKey]!.add(deduction);
      } else {
        // For normal contractors, group by contractorId as before
        if (!groupedDeductions.containsKey(deduction.contractorId)) {
          groupedDeductions[deduction.contractorId] = [];
        }
        groupedDeductions[deduction.contractorId]!.add(deduction);
      }
    }

    return _buildSection(
      title: "Deductions",
      scrollController: _deductionScrollController,
      horizontalScrollController: _deductionHorizontalScrollController,
      itemCount: groupedDeductions.length,
      isLoadingMore: controller.isLoadingMoreDeductions.value,
      hasMore: controller.hasMoreDeductions.value,
      onAdd: () {
        _showAddDeductionDialog();
      },
      itemBuilder: (index) {
        final groupKey = groupedDeductions.keys.elementAt(index);
        final deductionsList = groupedDeductions[groupKey]!;
        final contractorId = deductionsList.first.contractorId;
        final contractorName = controller.getContractorName(contractorId);
        final contractorObj = controller.allContractors
            .firstWhereOrNull((c) => c.id == contractorId);
        final bool isCompliant =
            ContractorComplianceHelper.isContractorCompliant(contractorObj);

        // Combine all category types for this group
        final types = deductionsList
            .map((d) => d.deductionCategoryType)
            .where((type) => type.isNotEmpty)
            .toSet()
            .join(", ");

        // Get position names - for N/A, show only this group's position
        final positionNames = deductionsList
            .map((d) {
              final name = d.positionName ?? '';
              final suffix = d.positionOrder ?? 0;
              if (name.isEmpty) return '';
              return suffix > 0 ? '$name-$suffix' : name;
            })
            .where((name) => name.isNotEmpty)
            .toSet()
            .join(", ");

        // Get status
        final status = 'Accepted';

        return _buildTableRow(
          contractorName: contractorName,
          isCompliant: isCompliant,
          positionName: positionNames.isEmpty ? "N/A" : positionNames,
          type: types,
          status: status,
          onViewDetails: () {
            print("View Deduction Details for contractor: $contractorId");
            _showContractorDeductions(contractorName, deductionsList);
          },
        );
      },
      typeLabel: "Deduction Type",
      emptyMessage: "No deductions available",
    );
  }

  void _showContractorDeductions(
    String contractorName,
    List<DeductionModel> deductions,
  ) {
    final contractorId = deductions.first.contractorId;

    // Update to include suffix
    final positionNames = deductions
        .map((d) {
          final name = d.positionName ?? '';
          final suffix = d.positionOrder ?? 0;
          if (name.isEmpty) return '';
          return suffix > 0 ? '$name-$suffix' : name;
        })
        .where((name) => name.isNotEmpty)
        .toSet()
        .join(", ");

    Get.toNamed(
      Routes.deductionDetailScreen,
      arguments: {
        'contractorName': contractorName,
        'contractorId': contractorId,
        'eventId': widget.eventId,
        'deductions': deductions,
        'positionName': positionNames,
      },
    );
  }

  Widget _buildSection({
    required String title,
    required ScrollController scrollController,
    required ScrollController horizontalScrollController,
    required int itemCount,
    required bool isLoadingMore,
    required bool hasMore,
    required VoidCallback onAdd,
    required Widget Function(int) itemBuilder,
    required String typeLabel,
    required String emptyMessage,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title with Add Button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(
              text: title,
              textColor: whiteColor,
              fontWeight: FontWeight.w600,
              textSize: 16,
            ),
            InkWell(
              onTap: onAdd,
              child: Container(
                height: 4.h,
                width: 9.w,
                margin: const EdgeInsets.only(bottom: 5),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [
                        Color(0xFFFF00FF),
                        Color(0xFF8F00FF),
                      ],
                      begin: FractionalOffset(0.0, 0.0),
                      end: FractionalOffset(1.0, 0.0),
                      stops: [0.0, 1.0],
                      tileMode: TileMode.clamp),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: whiteColor),
                ),
                child: const Center(
                  child: Icon(
                    Icons.add,
                    color: whiteColor,
                    size: 25,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 1.5.h),

        // Table with scrollbar below using Stack
        Column(
          children: [
            // Table Container
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: whiteColor.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(8),
                color: Colors.black.withOpacity(0.3),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  controller: horizontalScrollController,
                  child: SizedBox(
                    width: 165.w,
                    child: Column(
                      children: [
                        // Header Row
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 3.w, vertical: 1.5.h),
                          decoration: BoxDecoration(
                            color: whiteColor.withOpacity(0.05),
                            border: Border(
                              bottom: BorderSide(
                                  color: whiteColor.withOpacity(0.2)),
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 35.w,
                                child: const CustomText(
                                  text: "Contractor Name",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  textSize: 11,
                                  maxlines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(
                                width: 35.w,
                                child: const CustomText(
                                  text: "Position Name",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  textSize: 11,
                                  maxlines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(
                                width: 42.w,
                                child: CustomText(
                                  text: typeLabel,
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  textSize: 11,
                                  maxlines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(
                                width: 25.w,
                                child: const CustomText(
                                  text: "Status",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  textSize: 11,
                                  maxlines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(
                                width: 20.w,
                                child: const CustomText(
                                  text: "Action",
                                  textColor: whiteColor,
                                  fontWeight: FontWeight.w500,
                                  textSize: 11,
                                  maxlines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Scrollable Data Rows
                        itemCount == 0
                            ? Center(
                                child: Padding(
                                  padding: EdgeInsets.all(2.h),
                                  child: CustomText(
                                    text: emptyMessage,
                                    textColor: whiteColor.withOpacity(0.5),
                                    textSize: 12,
                                  ),
                                ),
                              )
                            : Container(
                                constraints: BoxConstraints(
                                  maxHeight: isTab() ? 30.h : 40.h,
                                ),
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  controller: scrollController,
                                  itemCount:
                                      itemCount + (isLoadingMore ? 1 : 0),
                                  itemBuilder: (context, index) {
                                    if (index == itemCount) {
                                      return Center(
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 2.h),
                                          child:
                                              const CircularProgressIndicator(
                                            color: pinkColor,
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      );
                                    }
                                    return itemBuilder(index);
                                  },
                                ),
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Custom Scrollbar Track below table
            SizedBox(height: 0.8.h),
            _buildCustomScrollbar(horizontalScrollController),

            // "Scroll right to see more" text
            SizedBox(height: 0.5.h),
            const Center(
              child: CustomText(
                text: "Scroll right to see more",
                textColor: whiteColor,
                textSize: 10,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ],
    );
  }

// Add this helper method to the class
  Widget _buildCustomScrollbar(ScrollController controller) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        double scrollFraction = 0.0;
        double thumbWidthFraction = 0.3; // Default thumb width

        // Safe check - only access position properties when controller is ready
        bool isControllerReady = controller.hasClients &&
            controller.positions.isNotEmpty &&
            controller.position.hasContentDimensions;

        if (isControllerReady) {
          final maxExtent = controller.position.maxScrollExtent;
          if (maxExtent > 0) {
            scrollFraction = controller.offset / maxExtent;
            thumbWidthFraction = controller.position.viewportDimension /
                (controller.position.viewportDimension + maxExtent);
            thumbWidthFraction = thumbWidthFraction.clamp(0.1, 1.0);
          }
        }

        return GestureDetector(
          onHorizontalDragUpdate: (details) {
            if (isControllerReady && controller.position.maxScrollExtent > 0) {
              final double trackWidth = MediaQuery.of(context).size.width - 6.w;
              final double thumbWidth = trackWidth * thumbWidthFraction;
              final double availableTrack = trackWidth - thumbWidth;

              if (availableTrack > 0) {
                final double delta = details.delta.dx /
                    availableTrack *
                    controller.position.maxScrollExtent;
                final double newOffset = (controller.offset + delta)
                    .clamp(0.0, controller.position.maxScrollExtent);
                controller.jumpTo(newOffset);
              }
            }
          },
          child: Container(
            height: 8,
            margin: EdgeInsets.symmetric(horizontal: 3.w),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double trackWidth = constraints.maxWidth;
                final double thumbWidth =
                    (trackWidth * thumbWidthFraction).clamp(24.0, trackWidth);
                final double availableTrack = trackWidth - thumbWidth;
                final double thumbPosition = availableTrack * scrollFraction;

                return Stack(
                  children: [
                    Positioned(
                      left: thumbPosition.isNaN ? 0 : thumbPosition,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: thumbWidth.isNaN ? 24.0 : thumbWidth,
                        decoration: BoxDecoration(
                          color: pinkColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildTableRow({
    required String contractorName,
    bool isCompliant = true,
    required String positionName,
    required String type,
    required String status,
    required VoidCallback onViewDetails,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: whiteColor.withOpacity(0.1)),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 35.w, // Match header width
            child: CustomText(
              text: contractorName,
              textColor: isCompliant ? whiteColor : Colors.yellow,
              textSize: 11,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(
            width: 35.w, // Match header width
            child: CustomText(
              text: positionName,
              textColor: whiteColor,
              textSize: 11,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(
            width: 42.w, // Match header width
            child: CustomText(
              text: type,
              textColor: whiteColor,
              textSize: 11,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(
            width: 25.w, // Match header width
            child: CustomText(
              text: status,
              textColor: whiteColor,
              textSize: 11,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(
            width: 20.w, // Match header width
            child: InkWell(
              onTap: onViewDetails,
              child: const CustomText(
                text: "View Details",
                textColor: greenColor,
                textSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
