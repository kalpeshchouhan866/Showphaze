import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/ui/admin/home/approved_events/controller/admin_freelance_ec_controller.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../network/model/event_freelancer_model.dart';
import '../../../../../routes/Routes.dart';
import 'freelance_positions_dialog.dart';

class AdminFreelanceEcWidget extends StatefulWidget {
  final String eventId;

  const AdminFreelanceEcWidget({
    Key? key,
    required this.eventId,
  }) : super(key: key);

  @override
  State<AdminFreelanceEcWidget> createState() => _AdminFreelanceEcWidgetState();
}

class _AdminFreelanceEcWidgetState extends State<AdminFreelanceEcWidget> {
  final AdminFreelanceEcController controller =
      Get.put(AdminFreelanceEcController());
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    controller.fetchFreelancersForEvent(widget.eventId, showLoader: false);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return SizedBox();
      }

      if (controller.freelancersList.isEmpty) {
        return SizedBox();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const CustomText(
            text: "Freelance EC",
            textColor: whiteColor,
            textSize: 15,
          ),

          SizedBox(height: 2.h),

          // Table Container
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: pinkColor),
            ),
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              controller: _scrollController,
              child: DataTable(
                columns: const [
                  DataColumn(
                    label:
                        Text('S. No.', style: TextStyle(color: Colors.white)),
                  ),
                  DataColumn(
                    label: Text('Name', style: TextStyle(color: Colors.white)),
                  ),
                  DataColumn(
                    label: Text('No. of Positions',
                        style: TextStyle(color: Colors.white)),
                  ),
                  DataColumn(
                    label: Text('Phone', style: TextStyle(color: Colors.white)),
                  ),
                  DataColumn(
                    label: Text('Email', style: TextStyle(color: Colors.white)),
                  ),
                  DataColumn(
                    label: Text('Additional Expense',
                        style: TextStyle(color: Colors.white)),
                  ),
                  DataColumn(
                    label: Text('Total', style: TextStyle(color: Colors.white)),
                  ),
                  DataColumn(
                    label: Text('Generate PO',
                        style: TextStyle(color: Colors.white)),
                  ),
                  DataColumn(
                    label:
                        Text('PO Link', style: TextStyle(color: Colors.white)),
                  ),
                  DataColumn(
                    label: Text('PO Status',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
                rows: controller.freelancersList.asMap().entries.map((entry) {
                  int index = entry.key;
                  EventFreelancerModel freelancer = entry.value;
                  String freelancerId = freelancer.id ?? '';

                  return DataRow(
                    cells: [
                      // S. No.
                      DataCell(Text(
                        '${index + 1}',
                        style: const TextStyle(color: Colors.white),
                      )),

                      // Name
                      DataCell(Text(
                        freelancer.name ?? '-',
                        style: const TextStyle(color: Colors.white),
                      )),

                      // No. of Positions
                      DataCell(
                        InkWell(
                          onTap: () {
                            // // Show positions dialog
                            Get.dialog(
                              FreelancePositionsDialog(
                                freelancer: freelancer,
                                eventId: widget.eventId,
                              ),
                            );
                          },
                          child: Text(
                            '${freelancer.positionDetails?.length ?? 0} Position${(freelancer.positionDetails?.length ?? 0) > 1 ? "s" : ""}',
                            style: const TextStyle(
                              color: pinkColor,
                              // decoration: TextDecoration.underline,
                              // decorationColor: greenColor,
                              // fontSize: 11,
                            ),
                          ),
                        ),
                      ),

                      // Phone
                      DataCell(Text(
                        PhoneNumberFormatter.formattedPhoneNumber(
                            freelancer.mobile ?? ''),
                        style: const TextStyle(color: Colors.white),
                      )),

                      // Email
                      DataCell(Text(
                        freelancer.email ?? '-',
                        style: const TextStyle(color: Colors.white),
                      )),

                      // Additional Expense (Editable)
                      DataCell(
                        Container(
                          width: 10.h,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text("\$",
                                  style: TextStyle(color: Colors.white)),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Stack(
                                  alignment: Alignment.centerRight,
                                  children: [
                                    TextFormField(
                                      controller: controller
                                          .expenseControllers[freelancerId],
                                      maxLines: 1,
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 14),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      textInputAction: TextInputAction.done,
                                      decoration: InputDecoration(
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.zero,
                                        isDense: true,
                                        hintText: '0',
                                        hintStyle: const TextStyle(
                                            color: Colors.white, fontSize: 14),
                                      ),
                                      onChanged: (value) {
                                        // Trigger debounced API call
                                        controller.onExpenseChanged(
                                          freelancerId,
                                          widget.eventId,
                                          value,
                                        );
                                        setState(() {}); // Update total display
                                      },
                                    ),
                                    // Show loading indicator when saving
                                    Obx(() {
                                      if (controller
                                              .isSavingExpense[freelancerId] ??
                                          false) {
                                        return const Padding(
                                          padding: EdgeInsets.only(left: 4),
                                          child: SizedBox(
                                            width: 12,
                                            height: 12,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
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
                      ),

                      // Total
                      DataCell(Text(
                        '\$${controller.calculateTotal(freelancer).toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white),
                      )),

                      // Generate PO Button
                      DataCell(
                        CustomButton(
                          width: 40.w,
                          height: 4.h,
                          onTap: () {
                            // Navigate to PO generation screen
                            Get.toNamed(
                              Routes.adminFreelancePoGenerateScreen,
                              arguments: {
                                'freelancerId': freelancerId,
                                'eventId': widget.eventId,
                                'viewPO': false,
                              },
                            );
                          },
                          color: pinkColor,
                          title: "Generate PO",
                        ),
                      ),

                      // PO Link
                      DataCell(
                        freelancer.freelanceEcPoUrl != null &&
                                freelancer.freelanceEcPoUrl!.isNotEmpty
                            ? InkWell(
                                onTap: () {
                                  Get.toNamed(
                                    Routes.adminFreelancePoGenerateScreen,
                                    arguments: {
                                      'freelancerId': freelancerId,
                                      'eventId': widget.eventId,
                                      'viewPO': true,
                                    },
                                  );
                                },
                                child: const Text(
                                  'View PO',
                                  style: TextStyle(
                                    color: pinkColor,
                                    decoration: TextDecoration.underline,
                                    decorationColor: pinkColor,
                                  ),
                                ),
                              )
                            : const Text(
                                'N/A',
                                style: TextStyle(color: Colors.white),
                              ),
                      ),

                      // PO Status Dropdown
                      DataCell(
                        Row(
                          children: [
                            // Dropdown
                            Expanded(
                              child: Builder(
                                builder: (context) {
                                  var currentStatus = controller
                                      .getFreelancerPOStatus(freelancer);
                                  if (currentStatus == "auto-approved") {
                                    currentStatus = "Auto Approved";
                                  }
                                  final isEnabled =
                                      currentStatus.toLowerCase() != 'pending';
                                  String capitalizedStatus = currentStatus
                                      .split(' ')
                                      .map((word) => word.isEmpty
                                          ? ''
                                          : word[0].toUpperCase() +
                                              word.substring(1).toLowerCase())
                                      .join(' ');

                                  return Container(
                                    height: 40,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 0),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: isEnabled
                                              ? Colors.white.withOpacity(0.5)
                                              : Colors.white.withOpacity(0.3)),
                                      borderRadius: BorderRadius.circular(5),
                                      color: Colors.black.withOpacity(0.3),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: isEnabled &&
                                                controller.poStatusOptions
                                                    .contains(capitalizedStatus)
                                            ? capitalizedStatus
                                            : null,
                                        hint: Text(
                                          capitalizedStatus,
                                          style: TextStyle(
                                            color: isEnabled
                                                ? Colors.white
                                                : Colors.white.withOpacity(0.5),
                                            fontSize: 12,
                                          ),
                                        ),
                                        dropdownColor: Colors.black,
                                        icon: Icon(
                                          Icons.arrow_drop_down,
                                          color: isEnabled
                                              ? Colors.white
                                              : Colors.white.withOpacity(0.3),
                                          size: 20,
                                        ),
                                        isDense: true,
                                        isExpanded: true,
                                        items: isEnabled
                                            ? controller.poStatusOptions
                                                .map((String status) {
                                                return DropdownMenuItem<String>(
                                                  value: status,
                                                  child: Text(
                                                    status,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                );
                                              }).toList()
                                            : null,
                                        onChanged: isEnabled
                                            ? (String? newValue) {
                                                if (newValue != null) {
                                                  List<String> positionIds = [];
                                                  final freelancerData =
                                                      controller.freelancersList
                                                          .firstWhere((f) =>
                                                              f.id ==
                                                              freelancerId);

                                                  if (freelancerData
                                                          .positionDetails !=
                                                      null) {
                                                    for (var position
                                                        in freelancerData
                                                            .positionDetails!) {
                                                      if (position.id != null) {
                                                        positionIds
                                                            .add(position.id!);
                                                      }
                                                    }
                                                  }

                                                  controller
                                                      .updateFreelancePOStatus(
                                                    eventId: widget.eventId,
                                                    freelanceEcId: freelancerId,
                                                    status: newValue,
                                                    positionIds: positionIds,
                                                  );
                                                }
                                              }
                                            : null,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                            const SizedBox(width: 8),

                            // Info Icon
                            if (freelancer.positionDetails?.first
                                        .freelanceEcPOStatusTimestamps !=
                                    null &&
                                freelancer
                                    .positionDetails!
                                    .first
                                    .freelanceEcPOStatusTimestamps!
                                    .isNotEmpty) ...[
                              const SizedBox(width: 8),
                              InkWell(
                                onTapDown: (details) {
                                  // Get first position's status timestamps
                                  final firstPosition =
                                      freelancer.positionDetails?.first;
                                  final statusTimestamps = firstPosition
                                          ?.freelanceEcPOStatusTimestamps ??
                                      [];

                                  showMenu(
                                    context: context,
                                    position: RelativeRect.fromLTRB(
                                      details.globalPosition.dx,
                                      details.globalPosition.dy,
                                      details.globalPosition.dx,
                                      details.globalPosition.dy,
                                    ),
                                    color: blackColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: const BorderSide(color: pinkColor),
                                    ),
                                    items: statusTimestamps.reversed
                                        .map((statusTimestamp) {
                                      final status =
                                          statusTimestamp['status'] ?? '';
                                      final updatedAt =
                                          statusTimestamp['updatedAt'] ?? '';

                                      String formatDateTime(String timestamp) {
                                        try {
                                          final dateTime =
                                              DateTime.parse(timestamp);
                                          return DateFormat(
                                                  'EEE MM/dd/yyyy \'at\' hh:mm a \'(IST)\'')
                                              .format(dateTime.toLocal());
                                        } catch (e) {
                                          return timestamp;
                                        }
                                      }

                                      String formatStatus(String status) {
                                        return status
                                            .split('-')
                                            .map((word) => word.isEmpty
                                                ? ''
                                                : word[0].toUpperCase() +
                                                    word.substring(1))
                                            .join(' ');
                                      }

                                      return PopupMenuItem(
                                        enabled: false,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const SizedBox(height: 10),
                                            RichText(
                                              text: TextSpan(
                                                children: [
                                                  const TextSpan(
                                                    text: "Status: ",
                                                    style: TextStyle(
                                                      color: greenColor,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                  TextSpan(
                                                    text: formatStatus(status),
                                                    style: const TextStyle(
                                                      color: whiteColor,
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            RichText(
                                              text: TextSpan(
                                                children: [
                                                  const TextSpan(
                                                    text: "At: ",
                                                    style: TextStyle(
                                                      color: greenColor,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                  TextSpan(
                                                    text: formatDateTime(
                                                        updatedAt),
                                                    style: const TextStyle(
                                                      color: whiteColor,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            const Divider(
                                              color: pinkColor,
                                              thickness: 1,
                                              height: 1,
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  );
                                },
                                child: const Icon(
                                  Icons.info,
                                  color: whiteColor,
                                  size: 20,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
                headingRowColor: WidgetStateProperty.all(Colors.black),
                dataRowColor: WidgetStateProperty.all(Colors.black),
                headingRowHeight: 50.0,
                dataRowHeight: 60.0,
                border: TableBorder(
                  horizontalInside: const BorderSide(color: pinkColor),
                  borderRadius: BorderRadius.circular(10),
                ),
                columnSpacing: 24.0,
              ),
            ),
          ),

          // Custom Scrollbar Track below table
          SizedBox(height: 0.8.h),
          _buildCustomScrollbar(_scrollController),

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
      );
    });
  }

  // Custom scrollbar widget - same as ReimbursementDeductionWidget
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
}
