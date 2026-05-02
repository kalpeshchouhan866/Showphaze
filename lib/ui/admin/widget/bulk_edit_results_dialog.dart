import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:sizer/sizer.dart';

class BulkEditResultsDialog extends StatelessWidget {
  final Map<String, dynamic> responseData;
  const BulkEditResultsDialog({super.key, required this.responseData});

  static Future<void> show(Map<String, dynamic> responseData) async {
    await Get.dialog(BulkEditResultsDialog(responseData: responseData));
  }

  /// Shows a single combined dialog when both contractor and PO status
  /// updates were performed in the same bulk edit operation.
  static Future<void> showCombined({
    Map<String, dynamic>? contractorResult,
    Map<String, dynamic>? poStatusResult,
  }) async {
    await Get.dialog(
      _CombinedBulkEditResultsDialog(
        contractorResult: contractorResult,
        poStatusResult: poStatusResult,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: Colors.black,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: blackColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: pinkColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: CustomText(
                text: "Bulk Edit Results",
                textColor: whiteColor,
                textSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 1.h),
            Expanded(
              child: BulkEditSectionView(
                data: responseData,
                showLabel: false,
              ),
            ),
            SizedBox(height: 1.h),
            CustomButton(
              onTap: () => Get.back(),
              color: pinkColor,
              title: "Close",
            ),
          ],
        ),
      ),
    );
  }
}

/// A reusable widget that displays the summary counts and a toggleable details list
/// for a bulk edit operation.
class BulkEditSectionView extends StatefulWidget {
  final Map<String, dynamic> data;
  final String? label;
  final bool showLabel;

  const BulkEditSectionView({
    super.key,
    required this.data,
    this.label,
    this.showLabel = true,
  });

  @override
  State<BulkEditSectionView> createState() => _BulkEditSectionViewState();
}

class _BulkEditSectionViewState extends State<BulkEditSectionView> {
  late bool showSuccess;

  @override
  void initState() {
    super.initState();
    final summary = widget.data['summary'] ?? {};
    final int successfullyUpdated =
        summary['successfullyUpdated'] ?? summary['updated'] ?? 0;
    final int alreadyUpdated = summary['alreadyUpdated'] ?? 0;
    final int failedCount = summary['failedCount'] ?? summary['failed'] ?? 0;

    // Show success details by default only if there are no failures and some successes exist
    if (failedCount == 0 && successfullyUpdated > 0) {
      showSuccess = true;
    } else {
      showSuccess = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final summary = data['summary'] ?? {};
    final errors = data['errors'] as List<dynamic>? ?? [];
    final successDetails = data['successDetails'] as List<dynamic>? ?? [];

    final int successfullyUpdated =
        summary['successfullyUpdated'] ?? summary['updated'] ?? 0;
    final int alreadyUpdated = summary['alreadyUpdated'] ?? 0;
    final int failedCount = summary['failedCount'] ?? summary['failed'] ?? 0;

    // Only newly successful updates will have details shown
    final onlySuccessDetails = [...successDetails];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showLabel && widget.label != null) ...[
          CustomText(
            text: widget.label!,
            textColor: pinkColor,
            textSize: 12,
            fontWeight: FontWeight.w600,
          ),
          const SizedBox(height: 8),
        ],
        if (data['message'] != null)
          Center(
            child: CustomText(
              text: data['message'],
              textColor: whiteColor,
              textSize: 11,
              textAlign: TextAlign.center,
            ),
          ),
        if (alreadyUpdated > 0)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: CustomText(
                text: "Already updated: $alreadyUpdated",
                textColor: Colors.yellow,
                textSize: 10,
              ),
            ),
          ),
        const SizedBox(height: 12),
        // Success / Failed counts as toggle buttons
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: InkWell(
                onTap: () => setState(() => showSuccess = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: showSuccess ? greenColor : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    color: showSuccess
                        ? greenColor.withOpacity(0.1)
                        : Colors.transparent,
                  ),
                  child: Column(
                    children: [
                      const CustomText(
                        text: "Success",
                        textColor: greenColor,
                        textSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      CustomText(
                        text: "$successfullyUpdated",
                        textColor: whiteColor,
                        textSize: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: () => setState(() => showSuccess = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: !showSuccess
                            ? Colors.redAccent
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    color: !showSuccess
                        ? Colors.redAccent.withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Column(
                    children: [
                      const CustomText(
                        text: "Failed",
                        textColor: Colors.redAccent,
                        textSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      CustomText(
                        text: "$failedCount",
                        textColor: whiteColor,
                        textSize: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (onlySuccessDetails.isNotEmpty || errors.isNotEmpty) ...[
          const SizedBox(height: 16),
          CustomText(
            text: showSuccess ? "Success Details:" : "Error Details:",
            textColor: showSuccess ? greenColor : orangeColor,
            textSize: 12,
            fontWeight: FontWeight.bold,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _buildDetailsList(showSuccess ? onlySuccessDetails : errors,
                isError: !showSuccess),
          ),
        ],
      ],
    );
  }

  Widget _buildDetailsList(List<dynamic> items, {required bool isError}) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: CustomText(
            text: isError ? "No errors found." : "No success details found.",
            textColor: whiteColor.withOpacity(0.5),
            textSize: 11,
          ),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final dynamic details = item['successes'] ??
            item['details'] ??
            item['errors'] ??
            item['error'] ??
            [];
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
                color: isError
                    ? Colors.redAccent.withOpacity(0.5)
                    : greenColor.withOpacity(0.5),
                width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text:
                    "${item['name'] ?? 'Unknown'} (${item['profileId'] ?? 'N/A'})",
                textColor: whiteColor,
                textSize: 11,
                fontWeight: FontWeight.bold,
              ),
              const SizedBox(height: 4),
              CustomText(
                text: details is List ? details.join('\n') : details.toString(),
                textColor: isError ? Colors.redAccent : greenColor,
                textSize: 10,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Internal widget used by [BulkEditResultsDialog.showCombined].
class _CombinedBulkEditResultsDialog extends StatelessWidget {
  final Map<String, dynamic>? contractorResult;
  final Map<String, dynamic>? poStatusResult;

  const _CombinedBulkEditResultsDialog({
    this.contractorResult,
    this.poStatusResult,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: Colors.black,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: blackColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: pinkColor, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: CustomText(
                text: "Bulk Edit Results",
                textColor: whiteColor,
                textSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            Flexible(
              child: Column(
                children: [
                  if (contractorResult != null)
                    Expanded(
                      child: BulkEditSectionView(
                        label: "Contractor Update",
                        data: contractorResult!,
                      ),
                    ),
                  if (contractorResult != null && poStatusResult != null)
                    Divider(color: Colors.white24, height: 3.h),
                  if (poStatusResult != null)
                    Expanded(
                      child: BulkEditSectionView(
                        label: "PO Status Update",
                        data: poStatusResult!,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 2.h),
            CustomButton(
              onTap: () => Get.back(),
              color: pinkColor,
              title: "Close",
            ),
          ],
        ),
      ),
    );
  }
}
