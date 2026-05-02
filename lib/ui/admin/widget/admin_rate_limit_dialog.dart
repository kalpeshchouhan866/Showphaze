import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_rate_limit_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_approved_event_and_positions_controller.dart';
import 'package:showphaze/ui/admin/home/estimate/controller/estimateController.dart';
import 'package:showphaze/ui/admin/widget/controller/admin_rate_limit_controller.dart';
import 'package:showphaze/ui/admin/widget/custom_alert_dialog.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_dropdown.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

class AdminRateLimitDialog extends StatefulWidget {
  final String eventId;
  final EventRateList? eventRateList;
  final bool isFromEstimate;

  const AdminRateLimitDialog({
    super.key,
    required this.eventId,
    this.eventRateList,
    this.isFromEstimate = false,
  });

  @override
  State<AdminRateLimitDialog> createState() => _AdminRateLimitDialogState();
}

class _AdminRateLimitDialogState extends State<AdminRateLimitDialog> {
  late final AdminRateLimitController controller;

  String? selectedClient;
  AdminRateLimitModel? selectedClientModel;
  String? selectedTier;
  String? selectedRateId;
  String? selectedClientId;

  @override
  void initState() {
    super.initState();
    controller = Get.put(AdminRateLimitController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  Future<void> _initializeData() async {
    await controller.fetchNewRateList(isFromClient: true);

    if (!mounted) return;

    if (widget.eventRateList != null) {
      setState(() {
        selectedRateId = widget.eventRateList?.rateListId?.id;
        selectedClientId = widget.eventRateList?.rateListClientId?.id;

        final matchedItem = filteredRateListClient.firstWhereOrNull(
          (item) => item.id == selectedRateId,
        );

        if (matchedItem != null) {
          selectedClientModel = matchedItem;
          selectedClient = matchedItem.clientInfo?.companyName ??
              "${matchedItem.clientInfo?.firstName ?? ''} ${matchedItem.clientInfo?.lastName ?? ''}"
                  .trim();
          if (selectedClient?.isEmpty ?? true) {
            selectedClient = matchedItem.name ?? 'Master Rate List';
          }
        } else {
          selectedClient = 'Master Rate List';
        }

        selectedTier = getTierValue(widget.eventRateList?.tierRate ?? '');
      });
    } else {
      setState(() {
        selectedClient = "Master Rate List";
      });
    }
  }

  @override
  void dispose() {
    Get.delete<AdminRateLimitController>();
    super.dispose();
  }

  List<String> get tiers =>
      ['Tier 1', 'Tier 2', 'Tier 3', 'Premium Tier', 'Budget Tier'];

  List<AdminRateLimitModel> get filteredRateListClient {
    return controller.rateListClient.where((item) {
      final hasName = item.name != null && item.name!.isNotEmpty;
      final hasCompanyName = item.clientInfo?.companyName != null &&
          item.clientInfo!.companyName!.isNotEmpty &&
          item.clientInfo?.companyName != "";
      final hasFirstOrLastName = (item.clientInfo?.firstName != null &&
              item.clientInfo!.firstName!.isNotEmpty) ||
          (item.clientInfo?.lastName != null &&
              item.clientInfo!.lastName!.isNotEmpty);

      return hasName || hasCompanyName || hasFirstOrLastName;
    }).toList();
  }

  String? _getTierApiValue(String? tier) {
    if (tier == 'Tier 1') return 'clientAppliedTier1';
    if (tier == 'Tier 2') return 'clientAppliedTier2';
    if (tier == 'Tier 3') return 'clientAppliedTier3';
    if (tier == 'Premium Tier') return 'clientAppliedPremiumTier';
    if (tier == 'Budget Tier') return 'clientAppliedBudgetTier';
    return null;
  }

  void _onRefreshPressed() {
    CustomAlertDialog.showAlertDialog(
      onTap: () {
        Get.back();
        Get.back();

        final selectedTierValue = _getTierApiValue(selectedTier);

        final data = {
          'eventId': widget.eventId,
          'clientId': selectedClientId,
          if (selectedRateId != null) 'rateListId': selectedRateId,
          if (selectedClient != null &&
              selectedClient!.isNotEmpty &&
              selectedClient != 'Master Rate List')
            'search': selectedClient,
          if (selectedTierValue != null) 'tierRate': selectedTierValue,
          if (selectedClient == 'Master Rate List') 'isMaster': true
        };

        controller.addRateListDataOnRefresh(data, () async {
          if (widget.isFromEstimate) {
            await Get.put(Estimatecontroller())
                .hitGetSessionsApi(eventIds: widget.eventId, hideLoader: true);
          } else {
            await Get.put(AdminApprovedEventAndPositionsController())
                .fetchSessionPositions(
                    eventIds: widget.eventId, hideLoader: true);
          }

          CustomAlertDialog.showAlertDialog(
            onTap: () => Get.back(),
            title: "Success",
            subTitle: controller.successMessage.value,
            btnText: 'Ok',
            color: pinkColor,
          );
        });
      },
      title: "Warning",
      subTitle:
          "Are you sure, you wish to refresh the rate list? This action will update client and contractor default rate with the latest prices available on selected rate list!",
      btnText: 'Refresh',
      color: pinkColor,
    );
  }

  void _onSavePressed() {
    if (selectedClient != null &&
        selectedClient!.isNotEmpty &&
        selectedTier != null &&
        selectedTier!.isNotEmpty) {
      Navigator.pop(context);

      final selectedTierValue = _getTierApiValue(selectedTier);

      controller.addRateListData({
        'rateListId': selectedRateId,
        if (selectedClient == 'Master Rate List') 'isMaster': true,
        'clientId': selectedClientId,
        'eventId': widget.eventId,
        'tierRate': selectedTierValue,
      }, () async {
        if (widget.isFromEstimate) {
          await Get.put(Estimatecontroller())
              .hitGetActionRequiredDetailApi(widget.eventId);
          await Get.put(Estimatecontroller())
              .hitGetSessionsApi(eventIds: widget.eventId, hideLoader: true);
        } else {
          await Get.put(AdminApprovedEventAndPositionsController())
              .hitGetActionRequiredDetailApi(widget.eventId, isEventsTab: true);
          await Get.put(AdminApprovedEventAndPositionsController())
              .fetchSessionPositions(eventIds: widget.eventId);
        }
      });
    } else {
      CustomWidgets.errorSnackBar(
          content: "Please select Client, City and Tier");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        children: [
          AlertDialog(
            backgroundColor: blackColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: pinkColor, width: 1),
            ),
            insetPadding: const EdgeInsets.symmetric(horizontal: 12),
            titlePadding: const EdgeInsets.symmetric(horizontal: 16),
            title: Row(
              children: [
                const Expanded(
                  child: CustomText(
                    text: "Rate List Configurations",
                    textColor: whiteColor,
                    textSize: 14,
                  ),
                ),
                IconButton(
                  onPressed: _onRefreshPressed,
                  icon: const Icon(
                    Icons.refresh,
                    color: whiteColor,
                  ),
                )
              ],
            ),
            content: Obx(() {
              // Show loading indicator while data is being fetched
              if (controller.isLoadingRateList.value) {
                return SizedBox(
                  height: 150,
                  child: const Center(
                    child: CircularProgressIndicator(color: pinkColor),
                  ),
                );
              }

              // Show message if no data available
              if (filteredRateListClient.isEmpty) {
                return SizedBox(
                  height: 150,
                  child: const Center(
                    child: CustomText(
                      text: "No rate list available",
                      textColor: whiteColor,
                      textSize: 14,
                    ),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Client Dropdown
                  CommonDropdown<AdminRateLimitModel>(
                    heading: "Client",
                    hintText: "Select Client",
                    items: filteredRateListClient,
                    selectedValue: selectedClientModel,
                    selectedValueText: selectedClient,
                    displayText: (item) =>
                        item.name ??
                        ((item.clientInfo?.companyName?.isNotEmpty ?? false)
                                ? item.clientInfo?.companyName ?? ""
                                : "${item.clientInfo?.firstName ?? ""} ${item.clientInfo?.lastName ?? ""}")
                            .trim(),
                    onChanged: (value) {
                      setState(() {
                        selectedClientModel = value ?? AdminRateLimitModel();
                        selectedClientId = value?.clientId;
                        selectedRateId = value?.id;

                        // Update selectedClient text
                        if (value != null) {
                          selectedClient = value.name ??
                              ((value.clientInfo?.companyName?.isNotEmpty ??
                                          false)
                                      ? value.clientInfo?.companyName ?? ""
                                      : "${value.clientInfo?.firstName ?? ""} ${value.clientInfo?.lastName ?? ""}")
                                  .trim();
                        }
                      });
                    },
                  ),

                  SizedBox(height: 1.5.h),

                  // Tier Dropdown
                  CommonDropdown<String>(
                    heading: "Tier",
                    hintText: selectedClient == null || selectedClient!.isEmpty
                        ? "Select Client First"
                        : "Select Tier",
                    items: tiers,
                    selectedValue: selectedTier == null || selectedTier!.isEmpty
                        ? null
                        : selectedTier,
                    displayText: (item) => item,
                    onChanged: (value) {
                      if (selectedClient == null || selectedClient!.isEmpty) {
                        return;
                      }
                      setState(() {
                        selectedTier = value ?? '';
                      });
                    },
                  ),
                ],
              );
            }),
            actions: [
              CustomButton(
                onTap: _onSavePressed,
                title: "Save",
                color: pinkColor,
              ),
              SizedBox(height: 1.h),
              CustomStrokeBtn(
                onTap: () => Get.back(),
                title: "Close",
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void showAdminRateLimitDialog({
  required String eventId,
  EventRateList? eventRateList,
  bool isFromEstimate = false,
}) {
  showDialog(
    context: Get.context!,
    builder: (BuildContext context) {
      return AdminRateLimitDialog(
        eventId: eventId,
        eventRateList: eventRateList,
        isFromEstimate: isFromEstimate,
      );
    },
  );
}

String getTierValue(String tier) {
  switch (tier) {
    case 'clientAppliedTier1':
      return 'Tier 1';
    case 'clientAppliedTier2':
      return 'Tier 2';
    case 'clientAppliedTier3':
      return 'Tier 3';
    case 'clientAppliedPremiumTier':
      return 'Premium Tier';
    case 'clientAppliedBudgetTier':
      return 'Budget Tier';
    default:
      return 'Not Selected';
  }
}

Widget adminRateLimitRow(
  String eventId,
  EventRateList? eventRateList, {
  bool isFromEstimate = false,
}) {
  return Row(
    children: [
      const CustomText(
        text: "Rate List:",
        textColor: whiteColor,
        fontWeight: FontWeight.w500,
        textSize: 11,
      ),
      SizedBox(width: 2.w),
      InkWell(
        onTap: () {
          showAdminRateLimitDialog(
            eventId: eventId,
            eventRateList: eventRateList,
            isFromEstimate: isFromEstimate,
          );
        },
        child: CustomText(
          text: eventRateList != null
              ? getTierValue(eventRateList.tierRate ?? '')
              : 'Not Selected',
          textColor: pinkColor,
          textSize: 11,
        ),
      ),
    ],
  );
}
