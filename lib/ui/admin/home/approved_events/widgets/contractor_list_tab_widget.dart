import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/assigned_contractors.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/ui/admin/contractors/contractors_controlller.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/widget/bulk_edit_contractors_dialog.dart';
import 'package:showphaze/ui/admin/widget/contractor_list.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';
import 'package:showphaze/services/api_service.dart';
import 'download_contractor_list_dialouge.dart';

class ContractorListTabWidget extends StatefulWidget {
  final String? eventId;
  final AdminApprovedEventAndPositionsController
      approvedEventAndPositionsController;

  const ContractorListTabWidget({
    super.key,
    required this.eventId,
    required this.approvedEventAndPositionsController,
  });

  @override
  State<ContractorListTabWidget> createState() =>
      _ContractorListTabWidgetState();
}

class _ContractorListTabWidgetState extends State<ContractorListTabWidget> {
  bool isTab() {
    return SizerUtil.deviceType == DeviceType.tablet;
  }

  List<String> selectedFilter = [];
  List<String> selectedContractorTypeFilter = [];
  final TextEditingController searchController = TextEditingController();
  String searchQuery = "";
  late SubmitContractors _contractorController;

  int get filterCount {
    return selectedFilter.length + selectedContractorTypeFilter.length;
  }

  @override
  void initState() {
    super.initState();
    _contractorController = Get.put(SubmitContractors());
    // Reset multi-select when entering this screen
    widget.approvedEventAndPositionsController.isMultiSelectMode.value = false;
    widget.approvedEventAndPositionsController.selectedContractorIds.clear();
  }

  @override
  void dispose() {
    searchController.dispose();
    // Reset multi-select on exit
    widget.approvedEventAndPositionsController.isMultiSelectMode.value = false;
    widget.approvedEventAndPositionsController.selectedContractorIds.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final event = widget
          .approvedEventAndPositionsController.newRequestDetailModel.value;
      final eventData = event.eventData ?? EventData();
      final contactInformationData =
          event.contactInformationData ?? ContactInformationData();
      final AssignedContractors assignContractors =
          widget.approvedEventAndPositionsController.assignedContractor.value;
      final client = event.client ?? Client();
      final sessionData = event.sessionData ?? [];

      if (widget
          .approvedEventAndPositionsController.isContractorListLoading.value) {
        return CustomWidgets.cupertino();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Upload Button
              InkWell(
                onTap: () {
                  widget.approvedEventAndPositionsController
                      .hitExportConsolidatedPayrollApi(
                    eventId: widget.eventId ?? "",
                    filter: selectedFilter.isNotEmpty
                        ? selectedFilter.join(",")
                        : null,
                    contractorType: selectedContractorTypeFilter.isNotEmpty
                        ? selectedContractorTypeFilter.join(",")
                        : null,
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: pinkColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.download, color: whiteColor, size: 18),
                      SizedBox(width: 1.w),
                      const CustomText(
                        text: "Payroll Data",
                        textColor: whiteColor,
                        fontWeight: FontWeight.w500,
                        textSize: 12,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              // Bulk select toggle
              Obx(() => InkWell(
                    onTap: () {
                      final ctrl = widget.approvedEventAndPositionsController;
                      ctrl.isMultiSelectMode.value =
                          !ctrl.isMultiSelectMode.value;
                      if (!ctrl.isMultiSelectMode.value) {
                        ctrl.selectedContractorIds.clear();
                      }
                    },
                    child: Container(
                      height: 4.h,
                      width: 4.h,
                      decoration: BoxDecoration(
                        color: widget.approvedEventAndPositionsController
                                .isMultiSelectMode.value
                            ? pinkColor
                            : blackColor.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: whiteColor),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.checklist,
                          color: whiteColor,
                          size: isTab() ? 28 : 25,
                        ),
                      ),
                    ),
                  )),
              SizedBox(width: 2.w),
              // Filter Icon with Badge
              InkWell(
                onTapDown: (details) {
                  _showFilterMenu(details.globalPosition);
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 4.h,
                      width: 4.h,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF00FF), Color(0xFF8F00FF)],
                          begin: FractionalOffset(0.0, 0.0),
                          end: FractionalOffset(1.0, 0.0),
                          stops: [0.0, 1.0],
                          tileMode: TileMode.clamp,
                        ),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: whiteColor),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.filter_list,
                          color: whiteColor,
                          size: isTab() ? 3.4.h : 25,
                        ),
                      ),
                    ),
                    if (filterCount > 0)
                      Positioned(
                        top: -10,
                        right: -4,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: pinkColor,
                            border: Border.all(color: whiteColor),
                          ),
                          child: CustomText(
                            text: filterCount.toString(),
                            textSize: 9,
                            textColor: whiteColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          // Search Bar using CustomTextField
          CustomTextField(
            controller: searchController,
            iscrossbtn: true,
            hintText: "Search here",
            prefixIcon: "assets/images/ic_search.png",
            onChanged: (value) {
              setState(() {
                searchQuery = (value ?? "").trim().toLowerCase();
              });
              return value;
            },
          ),
          SizedBox(height: 1.h),
          Expanded(
            child: Column(
              children: [
                // ── Select All row (visible only in multi-select mode) ──

                // ── Contractor list inside a Stack so the FAB floats above it ──
                Expanded(
                  child: Stack(
                    children: [
                      RefreshIndicator(
                        backgroundColor: pinkColor,
                        color: whiteColor,
                        onRefresh: () async {
                          await widget.approvedEventAndPositionsController
                              .hitGetAssignedContractorsForEventApi(
                                  widget.eventId);
                        },
                        child: ContractorInformationWidget(
                          assignContractors: AssignedContractors(
                            status: assignContractors.status,
                            message: assignContractors.message,
                            success: assignContractors.success,
                            total: assignContractors.total,
                            contractors:
                                assignContractors.contractors?.where((c) {
                              final matchesSearch = (c.contractorName ?? "")
                                      .toLowerCase()
                                      .contains(searchQuery) ||
                                  (c.mobile ?? "")
                                      .toLowerCase()
                                      .contains(searchQuery) ||
                                  (c.email ?? "")
                                      .toLowerCase()
                                      .contains(searchQuery) ||
                                  (c.profileId ?? "")
                                      .toLowerCase()
                                      .contains(searchQuery) ||
                                  (c.positionNames ?? []).any((pos) =>
                                      (pos.positionName ?? "")
                                          .toLowerCase()
                                          .contains(searchQuery));

                              bool matchesType = true;
                              if (selectedContractorTypeFilter.isNotEmpty) {
                                matchesType = selectedContractorTypeFilter.any(
                                    (type) =>
                                        type.toLowerCase() ==
                                        (c.contractorType ?? '').toLowerCase());
                              }

                              bool matchesPayroll = true;
                              if (selectedFilter.isNotEmpty) {
                                matchesPayroll =
                                    (c.positionNames ?? []).any((pos) {
                                  final poStatus = pos.latestPODocId?.poStatus;
                                  if (poStatus != null) {
                                    return selectedFilter
                                        .contains(poStatus.toLowerCase());
                                  }
                                  return false;
                                });
                              }

                              return matchesSearch &&
                                  matchesType &&
                                  matchesPayroll;
                            }).toList(),
                          ),
                          eventData: eventData,
                          eventId: widget.eventId,
                          approvedEventController:
                              widget.approvedEventAndPositionsController,
                        ),
                      ),
                      // ── Floating Bulk Edit button (FAB style) ──
                      Obx(() {
                        final ctrl = widget.approvedEventAndPositionsController;
                        if (!ctrl.isMultiSelectMode.value ||
                            ctrl.selectedContractorIds.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return Positioned(
                            bottom: 16,
                            right: 0,
                            child: InkWell(
                              onTap: () {
                                BulkEditContractorsDialog.show(
                                  context,
                                  eventController: ctrl,
                                  contractorController: _contractorController,
                                  eventId: widget.eventId ?? "",
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFFF00FF),
                                        Color(0xFF8F00FF),
                                      ],
                                      begin: FractionalOffset(0.0, 0.0),
                                      end: FractionalOffset(1.0, 0.0),
                                      stops: [0.0, 1.0],
                                      tileMode: TileMode.clamp),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.edit, color: whiteColor),
                                    const SizedBox(width: 8),
                                    Text(
                                        "Bulk Edit (${ctrl.selectedContractorIds.length})",
                                        style:
                                            const TextStyle(color: whiteColor)),
                                  ],
                                ),
                              ),
                            ));
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 1.h),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    ApiService.downloadSignInSheetPDF(
                      eventId: widget.eventId ?? "",
                      fileName: "sign-in-sheet-${widget.eventId}",
                    );
                  },
                  child: Container(
                    height: 5.5.h,
                    decoration: BoxDecoration(
                      color: pinkColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.download, color: whiteColor, size: 18),
                        SizedBox(width: 2.w),
                        const CustomText(
                          text: "Sign In Sheet",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w500,
                          textSize: 12,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: InkWell(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => DownloadContractorListDialog(
                        client: client,
                        approvedEventAndPositionsController:
                            widget.approvedEventAndPositionsController,
                        sessionData: sessionData,
                        eventData: eventData,
                      ),
                    );
                  },
                  child: Container(
                    height: 5.5.h,
                    width: 5.5.h,
                    decoration: BoxDecoration(
                      color: pinkColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.download, color: whiteColor, size: 22),
                        CustomText(
                          text: "Contractor List",
                          textColor: whiteColor,
                          fontWeight: FontWeight.w500,
                          textSize: 12,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  void _showFilterMenu(Offset offset) {
    showMenu(
      color: blackColor,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: pinkColor),
      ),
      position:
          RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
      items: [
        PopupMenuItem(
          enabled: false,
          padding: EdgeInsets.zero,
          child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setModalState) {
            Widget buildCheckboxItem(
                String value, String label, List<String> filterList) {
              return InkWell(
                onTap: () {
                  // Update main state
                  setState(() {
                    if (filterList.contains(value)) {
                      filterList.remove(value);
                    } else {
                      filterList.add(value);
                    }
                  });
                  // Update modal UI
                  setModalState(() {});
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Row(
                    children: [
                      Checkbox(
                        visualDensity:
                            const VisualDensity(horizontal: -4, vertical: -4),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        activeColor: pinkColor,
                        side: const BorderSide(color: pinkColor),
                        value: filterList.contains(value),
                        onChanged: (bool? newValue) {
                          setState(() {
                            if (newValue == true) {
                              filterList.add(value);
                            } else {
                              filterList.remove(value);
                            }
                          });
                          setModalState(() {});
                        },
                      ),
                      SizedBox(width: 0.5.h),
                      CustomText(
                          text: label, textSize: 10, textColor: whiteColor),
                    ],
                  ),
                ),
              );
            }

            return Container(
              width: 70.w,
              constraints: BoxConstraints(maxHeight: 60.h),
              child: SingleChildScrollView(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CustomText(
                        text: "PO Status Options",
                        textColor: pinkColor,
                        fontWeight: FontWeight.w500,
                        textSize: 12,
                      ),
                      SizedBox(height: 0.5.h),
                      buildCheckboxItem('approved', 'Approved', selectedFilter),
                      buildCheckboxItem(
                          'auto-approved', 'Auto Approved', selectedFilter),
                      buildCheckboxItem('paid', 'Paid', selectedFilter),
                      SizedBox(height: 1.5.h),
                      const CustomText(
                        text: "Contractor Type Options",
                        textColor: pinkColor,
                        fontWeight: FontWeight.w500,
                        textSize: 12,
                      ),
                      SizedBox(height: 0.5.h),
                      buildCheckboxItem(
                          '1099', '1099', selectedContractorTypeFilter),
                      buildCheckboxItem(
                          'W2', 'W2', selectedContractorTypeFilter),
                      buildCheckboxItem(
                          'V.C.', 'V.C.', selectedContractorTypeFilter),
                      buildCheckboxItem('OutSourced', 'OutSourced',
                          selectedContractorTypeFilter),
                      buildCheckboxItem('Third Party', 'Third Party',
                          selectedContractorTypeFilter),
                      buildCheckboxItem(
                          'NA', 'NA', selectedContractorTypeFilter),
                      SizedBox(height: 1.5.h),
                      Align(
                        alignment: Alignment.centerRight,
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              selectedFilter.clear();
                              selectedContractorTypeFilter.clear();
                            });
                            Get.back();
                          },
                          child: const CustomText(
                            text: "Clear all",
                            textColor: pinkColor,
                            textSize: 11,
                            underline: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
