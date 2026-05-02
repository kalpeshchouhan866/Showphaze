import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/network/model/event_freelancer_model.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:sizer/sizer.dart';

import '../controller/admin_freelance_ec_controller.dart';

class FreelancePositionsDialog extends StatefulWidget {
  final EventFreelancerModel freelancer;
  final String eventId;

  const FreelancePositionsDialog({
    Key? key,
    required this.freelancer,
    required this.eventId,
  }) : super(key: key);

  @override
  State<FreelancePositionsDialog> createState() =>
      _FreelancePositionsDialogState();
}

class _FreelancePositionsDialogState extends State<FreelancePositionsDialog> {
  bool applySameRate = true;
  final TextEditingController commonRateController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Rate controllers for each position
  List<TextEditingController> rateControllers = [];

  late AdminFreelanceEcController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<AdminFreelanceEcController>();
    _initializeControllers();
  }

  void _initializeControllers() {
    final positions = widget.freelancer.positionDetails ?? [];
    for (int i = 0; i < positions.length; i++) {
      final rate = positions[i].freelanceEcRate?.toString() ?? '0';
      rateControllers.add(TextEditingController(text: rate));
    }
    // Don't prefill common rate
    commonRateController.text = '';
  }

  @override
  void dispose() {
    commonRateController.dispose();
    _scrollController.dispose();
    for (var controller in rateControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  bool _isDateInFormat(String date) {
    try {
      DateFormat format = DateFormat('yyyy-MM-dd');
      format.parseStrict(date);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: pinkColor, width: 2),
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: appColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with close button
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CustomText(
                  text: "Positions",
                  textColor: deepkyBlueColor,
                  textSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
            SizedBox(height: 2.h),

            // Freelancer Name
            Row(
              children: [
                const CustomText(
                  text: "Name: ",
                  textColor: pinkColor,
                  textSize: 12,
                  fontWeight: FontWeight.w400,
                ),
                Flexible(
                  child: CustomText(
                    text: widget.freelancer.name ?? '-',
                    textColor: whiteColor,
                    textSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            // Freelancer Name
            Row(
              children: [
                const CustomText(
                  text: "Number of Positions: ",
                  textColor: pinkColor,
                  textSize: 12,
                  fontWeight: FontWeight.w400,
                ),
                Flexible(
                  child: CustomText(
                    text: "${widget.freelancer.positionDetails?.length ?? 0} ",
                    textColor: whiteColor,
                    textSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),

            // Apply Same Rate Toggle
            Row(
              children: [
                Transform.scale(
                  scale: 0.8,
                  child: Switch(
                    value: applySameRate,
                    onChanged: (value) {
                      setState(() {
                        applySameRate = value;
                        if (applySameRate) {
                          // When turning ON, apply common rate to all
                          String commonValue = commonRateController.text.isEmpty
                              ? '0'
                              : commonRateController.text;
                          for (var controller in rateControllers) {
                            controller.text = commonValue;
                          }
                        }
                      });
                    },
                    activeColor: pinkColor,
                    activeTrackColor: whiteColor,
                    inactiveThumbColor: Colors.grey,
                    inactiveTrackColor: Colors.white,
                  ),
                ),
                const Expanded(
                  child: CustomText(
                    text: 'Apply Same Rate For All Positions',
                    textColor: whiteColor,
                    textSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                if (applySameRate) ...[
                  SizedBox(width: 2.w),
                  const CustomText(
                    text: 'Common Rate:',
                    textColor: whiteColor,
                    textSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                  SizedBox(width: 1.w),
                  Container(
                    width: 20.w,
                    height: 4.h,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: whiteColor),
                      borderRadius: BorderRadius.circular(5),
                      color: Colors.transparent,
                    ),
                    child: Row(
                      children: [
                        const Text("\$",
                            style: TextStyle(
                              color: whiteColor,
                              fontSize: 12,
                            )),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Stack(
                            alignment: Alignment.centerRight,
                            children: [
                              TextFormField(
                                controller: commonRateController,
                                style: const TextStyle(
                                  color: whiteColor,
                                  fontSize: 12,
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                textInputAction: TextInputAction.done,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                  isDense: true,
                                  hintText: 'EC Rate',
                                  hintStyle: TextStyle(
                                    color: whiteColor.withOpacity(0.3),
                                    fontSize: 11,
                                  ),
                                ),
                                onChanged: (value) {
                                  // Apply to all rate controllers when common rate changes
                                  for (var controller in rateControllers) {
                                    controller.text = value;
                                  }

                                  // Call API for all positions with the same rate
                                  if (value.isNotEmpty) {
                                    controller.onCommonRateChanged(
                                      widget.freelancer.positionDetails ?? [],
                                      widget.eventId,
                                      value,
                                    );
                                  }
                                },
                              ),
                              // Show loading indicator when saving common rate
                              Obx(() {
                                if (controller.isSavingCommonRate.value) {
                                  return Padding(
                                    padding: const EdgeInsets.only(left: 4),
                                    child: SizedBox(
                                      width: 10,
                                      height: 10,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.5,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                pinkColor),
                                      ),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              }),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: 2.h),

            // Positions Table
            Expanded(
              child: _buildPositionsTable(),
            ),

            SizedBox(height: 1.h),
            const Center(
              child: CustomText(
                text: "Scroll right to see more",
                textColor: whiteColor,
                textSize: 9,
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 1.h),

            // Footer Buttons
            Row(
              children: [
                Expanded(
                  child: CustomStrokeBtn(
                    onTap: () => Get.back(),
                    title: "Close",
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: CustomButton(
                    onTap: () {
                      // Handle save action
                      Get.back();
                    },
                    color: pinkColor,
                    title: "Save Changes",
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPositionsTable() {
    final positions = widget.freelancer.positionDetails ?? [];

    List<DataColumn> columns = [
      _buildHeadingCell('Sr No'),
      _buildHeadingCell('Date'),
      _buildHeadingCell('Position Name'),
      _buildHeadingCell('Contractor'),
      _buildHeadingCell('EC Rate'),
    ];

    List<DataRow> allRows = [];

    // Add position rows directly without grouping
    for (int index = 0; index < positions.length; index++) {
      final position = positions[index];
      final row = _buildPositionRow(position, index, index + 1, positions);
      allRows.add(row);
    }

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        controller: _scrollController,
        child: DataTable(
          columnSpacing: 20,
          headingRowColor: WidgetStateProperty.all(pinkColor),
          headingRowHeight: 45,
          dataRowHeight: 50,
          columns: columns,
          rows: allRows,
        ),
      ),
    );
  }

  DataColumn _buildHeadingCell(String title) {
    return DataColumn(
      headingRowAlignment: MainAxisAlignment.center,
      label: CustomText(
        text: title,
        textColor: whiteColor,
        textSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  DataRow _buildPositionRow(position, int index, int srNumber, List positions) {
    final rowColor = index % 2 == 0 ? rowColor1 : rowColor2;

    String contractorName = 'null';
    if (position.assignedContractor != null) {
      if (position.assignedContractor!.preferredName != null &&
          position.assignedContractor!.preferredName!.isNotEmpty) {
        contractorName = position.assignedContractor!.preferredName!;
      } else {
        final firstName = position.assignedContractor!.firstName ?? '';
        final lastName = position.assignedContractor!.lastName ?? '';
        contractorName = '$firstName $lastName'.trim();
        if (contractorName.isEmpty) {
          contractorName = 'null';
        }
      }
    }

    // Ensure we have a controller for this index
    while (rateControllers.length <= index) {
      rateControllers.add(TextEditingController(text: '0'));
    }

    return DataRow(
      key: ValueKey(index),
      color: WidgetStatePropertyAll(rowColor),
      cells: [
        // Sr No
        DataCell(
          Center(
            child: CustomText(
              text: '$srNumber',
              textSize: 10,
              textColor: whiteColor,
            ),
          ),
        ),

        // Date
        DataCell(
          Center(
            child: CustomText(
              text: position.startDate != null
                  ? CustomWidgets.formattedStringDates(position.startDate!)
                  : '-',
              textColor: whiteColor,
              textSize: 10,
            ),
          ),
        ),

        // Position Name
        DataCell(
          Center(
            child: CustomText(
              text: () {
                String name = position.positionName ?? '-';
                num? suffix = position.positionOrder;
                if (suffix != null && suffix > 0) {
                  name += ' -$suffix';
                }
                return name;
              }(),
              textColor: whiteColor,
              textSize: 10,
            ),
          ),
        ),

        // Contractor
        DataCell(
          Center(
            child: CustomText(
              text: contractorName,
              textColor: whiteColor,
              textSize: 10,
            ),
          ),
        ),

        // EC Rate
        DataCell(
          Center(
            child: Container(
              width: 15.w,
              height: 4.h,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                border: Border.all(
                  color: applySameRate
                      ? whiteColor.withOpacity(0.3)
                      : whiteColor.withOpacity(0.5),
                ),
                borderRadius: BorderRadius.circular(5),
                color: applySameRate
                    ? Colors.black.withOpacity(0.3)
                    : Colors.transparent,
              ),
              child: Row(
                children: [
                  Text("\$",
                      style: TextStyle(
                        color: applySameRate
                            ? whiteColor.withOpacity(0.3)
                            : whiteColor,
                        fontSize: 10,
                      )),
                  const SizedBox(width: 4),
                  Expanded(
                    child: GetBuilder<AdminFreelanceEcController>(
                      id: 'position_rate_${position.id}',
                      builder: (ctrl) {
                        return Stack(
                          alignment: Alignment.centerRight,
                          children: [
                            TextFormField(
                              controller: rateControllers[index],
                              enabled: !applySameRate,
                              style: TextStyle(
                                color: applySameRate
                                    ? whiteColor.withOpacity(0.3)
                                    : whiteColor,
                                fontSize: 10,
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              textInputAction: TextInputAction.done,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                isDense: true,
                                hintText: '0',
                                hintStyle: TextStyle(
                                  color: whiteColor.withOpacity(0.3),
                                  fontSize: 10,
                                ),
                              ),
                              onChanged: (value) {
                                if (!applySameRate && position.id != null) {
                                  controller.onPositionRateChanged(
                                    position.id!,
                                    widget.eventId,
                                    value,
                                  );
                                }
                              },
                            ),
                            if (!applySameRate &&
                                position.id != null &&
                                (ctrl.isSavingPositionRate[position.id!] ??
                                    false))
                              Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: SizedBox(
                                  width: 10,
                                  height: 10,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        pinkColor),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
