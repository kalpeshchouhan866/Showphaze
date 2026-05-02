import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/widgets/phone_formatter.dart';
import 'package:sizer/sizer.dart';

// import '../controller/admin_freelance_ec_controller.dart';
import '../../../../services/api_service.dart';
import '../../../../widgets/common_toolbar.dart';
import 'controller/admin_freelance_ec_controller.dart';

class AdminFreelancePoGenerateScreen extends StatefulWidget {
  const AdminFreelancePoGenerateScreen({super.key});

  @override
  State<AdminFreelancePoGenerateScreen> createState() =>
      _AdminFreelancePoGenerateScreenState();
}

class _AdminFreelancePoGenerateScreenState
    extends State<AdminFreelancePoGenerateScreen> {
  final AdminFreelanceEcController controller =
      Get.find<AdminFreelanceEcController>();
  final ScrollController _scrollController = ScrollController();

  Map<String, dynamic> arguments = Get.arguments;
  String? freelancerId;
  String? eventId;
  bool viewPO = false;

  @override
  void initState() {
    super.initState();
    freelancerId = arguments['freelancerId'] as String?;
    eventId = arguments['eventId'] as String?;
    viewPO = arguments['viewPO'];

    // Reset the state when entering the screen
    controller.isFreelanceEcPoGenerated.value = false;

    // Fetch PO details
    if (freelancerId != null && eventId != null) {
      controller
          .fetchFreelanceEcPoDetails(
        eventId: eventId!,
        freelanceEcId: freelancerId!,
      )
          .then((_) {
        // Check if PO is already generated from API response
        final positions =
            controller.freelanceEcPoDetail.value.freelancers ?? [];
        if (positions.isNotEmpty) {
          final firstPosition = positions.first;
          if (firstPosition.isFreelanceEcPOGenerated == true) {
            controller.isFreelanceEcPoGenerated.value = true;
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: blackColor,
      body: CustomBackgroundContainer(
        child: SafeArea(
          child: Obx(() {
            if (controller.isLoadingPoDetail.value) {
              // return const Center(
              //   child: CircularProgressIndicator(color: pinkColor),
              // );
            }

            final poDetail = controller.freelanceEcPoDetail.value;
            final eventData = poDetail.eventData;
            final positions = poDetail.freelancers ?? [];
            final freelancerUser = eventData?.freelanceEcUser;
            final freelanceECData = eventData?.freelanceECData?.firstOrNull;

            return Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  // Header
                  CommonToolBar(),
                  SizedBox(height: 2.h),

                  // Content
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // Title
                          const CustomText(
                            text: "PURCHASE ORDER/TIMESHEET",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w400,
                            textSize: 16,
                          ),
                          SizedBox(height: 2.h),

                          // Date
                          _buildInfoRow(
                            'Date:',
                            DateFormat('MM/dd/yyyy').format(DateTime.now()),
                          ),
                          SizedBox(height: 1.h),

                          // Recipient
                          _buildInfoRow(
                            'Recipient:',
                            freelancerUser?.fullName ?? '-',
                          ),
                          SizedBox(height: 1.h),

                          // Event Name
                          _buildInfoRow(
                            'Event:',
                            '${eventData?.eventName ?? '-'} - ${eventData?.venue ?? ''}',
                          ),
                          SizedBox(height: 1.h),

                          // Email
                          _buildInfoRow(
                            'Email:',
                            freelancerUser?.email ?? '-',
                          ),
                          SizedBox(height: 1.h),

                          // Phone
                          _buildInfoRow(
                            'Phone:',
                            PhoneNumberFormatter.formattedPhoneNumber(
                                freelancerUser?.mobile ?? ''),
                          ),
                          SizedBox(height: 3.h),

                          // Positions Table
                          _buildPositionsTable(
                              positions, freelanceECData?.extraCompensation),
                          SizedBox(height: 1.h),

                          const Center(
                            child: CustomText(
                              text: "Scroll right to see more",
                              textColor: whiteColor,
                              textSize: 9,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(height: 2.h),

                          // Payment Schedule
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              border: Border.all(color: pinkColor),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Row(
                              children: [
                                Expanded(
                                  child: CustomText(
                                    text: 'Payment Schedule',
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w500,
                                    textSize: 10,
                                  ),
                                ),
                                Expanded(
                                  child: CustomText(
                                    text:
                                        'Expect payment as early as fourteen (14) days and up to thirty (30) days from the date the PO is approved.',
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w500,
                                    textSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Reimbursable Expenses
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                            decoration: BoxDecoration(
                              border: Border.all(color: pinkColor),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Row(
                              children: [
                                Expanded(
                                  child: CustomText(
                                    text: 'Reimbursable Expenses',
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w500,
                                    textSize: 10,
                                  ),
                                ),
                                Expanded(
                                  child: CustomText(
                                    text: 'N/A',
                                    textColor: whiteColor,
                                    fontWeight: FontWeight.w500,
                                    textSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 2.h),

                          // Note
                          const CustomText(
                            text:
                                '*Over-Time can only be applied to approved hours worked, over Hours',
                            textAlign: TextAlign.center,
                            textColor: whiteColor,
                            fontWeight: FontWeight.w400,
                            textSize: 10,
                          ),
                          SizedBox(height: 2.h),
                          Obx(() {
                            final positions = controller
                                    .freelanceEcPoDetail.value.freelancers ??
                                [];
                            if (positions.isEmpty)
                              return const SizedBox.shrink();

                            final position = positions.first;

                            if (position.isFreelanceEcPoAccepted == true &&
                                position.isFreelanceEcPoAutoAccepted == true) {
                              return const CustomText(
                                text:
                                    "Purchase Order/TimeSheet is auto accepted",
                                textColor: greenColor,
                                textSize: 12,
                                fontWeight: FontWeight.w600,
                                textAlign: TextAlign.center,
                              );
                            } else if (position.isFreelanceEcPoAccepted ==
                                true) {
                              return const CustomText(
                                text:
                                    "Purchase Order/TimeSheet is accepted by Freelance EC",
                                textColor: greenColor,
                                textSize: 12,
                                fontWeight: FontWeight.w600,
                                textAlign: TextAlign.center,
                              );
                            } else if (position.isFreelanceEcPoRejected ==
                                true) {
                              return const CustomText(
                                text:
                                    "Purchase Order/TimeSheet is rejected by Freelance EC",
                                textColor: redColor,
                                textSize: 12,
                                fontWeight: FontWeight.w600,
                                textAlign: TextAlign.center,
                              );
                            } else if (position.isFreelanceEcPORegenerated ==
                                true) {
                              return const CustomText(
                                text: "Purchase Order/TimeSheet is regenerated",
                                textColor: whiteColor,
                                textSize: 12,
                                fontWeight: FontWeight.w600,
                                textAlign: TextAlign.center,
                              );
                            } else {
                              return const CustomText(
                                text:
                                    "Purchase Order/TimeSheet will be auto accepted within 48 hours.",
                                textColor: whiteColor,
                                fontWeight: FontWeight.w600,
                                textSize: 12,
                                textAlign: TextAlign.center,
                              );
                            }
                          }),
                          SizedBox(height: 2.h),
                          // Buttons
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Obx(() {
                              // Check if any position is rejected
                              final positions = controller
                                      .freelanceEcPoDetail.value.freelancers ??
                                  [];
                              final hasRejectedPosition = positions.any(
                                  (position) =>
                                      position.isFreelanceEcPoRejected == true);

                              return Row(
                                children: [
                                  // Show Save/Regenerate button only if PO is not generated or is rejected and not viewing PO
                                  if ((!controller
                                              .isFreelanceEcPoGenerated.value ||
                                          hasRejectedPosition) &&
                                      !viewPO) ...[
                                    Expanded(
                                      child: CustomButton(
                                        onTap: () async {
                                          if (freelancerId != null &&
                                              eventId != null) {
                                            if (hasRejectedPosition) {
                                              await controller
                                                  .generateFreelanceEcPO(
                                                eventId: eventId!,
                                                freelanceEcId: freelancerId!,
                                                isRegenerate: true,
                                              );
                                            } else {
                                              await controller
                                                  .generateFreelanceEcPO(
                                                eventId: eventId!,
                                                freelanceEcId: freelancerId!,
                                              );
                                            }
                                          }
                                        },
                                        color: pinkColor,
                                        title: hasRejectedPosition
                                            ? "Regenerate PO"
                                            : "Save",
                                      ),
                                    ),
                                    SizedBox(width: 2.w),
                                  ],
                                  Expanded(
                                    child: CustomButton(
                                      onTap: () async {
                                        if (freelancerId != null &&
                                            eventId != null) {
                                          try {
                                            final poDetail = controller
                                                .freelanceEcPoDetail.value;
                                            final freelancerUser = poDetail
                                                .eventData?.freelanceEcUser;
                                            final fileName =
                                                'FreelanceEC_PO_${freelancerUser?.fullName ?? 'Freelancer'}';

                                            await ApiService.printFreelanceEcPo(
                                              eventId: eventId!,
                                              freelanceEcId: freelancerId!,
                                              fileName: fileName,
                                            );
                                          } catch (e) {
                                            CustomWidgets.errorSnackBar(
                                              content:
                                                  "Failed to generate PDF: $e",
                                            );
                                          }
                                        }
                                      },
                                      color: pinkColor,
                                      title: "Print",
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
                          SizedBox(height: 2.h),

                          // Auto-accept message
                          const CustomText(
                            text:
                                "Purchase Order/TimeSheet will be auto accepted within 48 hours.",
                            textColor: whiteColor,
                            fontWeight: FontWeight.w600,
                            textSize: 12,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: pinkColor),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        children: [
          Expanded(
            child: CustomText(
              text: label,
              textColor: pinkColor,
              fontWeight: FontWeight.w500,
              textSize: 10,
            ),
          ),
          Expanded(
            child: CustomText(
              text: value,
              textColor: whiteColor,
              fontWeight: FontWeight.w500,
              textSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPositionsTable(List positions, num? extraCompensation) {
    return Container(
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
                label: Text('Sr No.', style: TextStyle(color: Colors.white))),
            DataColumn(
                label: Text('Date', style: TextStyle(color: Colors.white))),
            DataColumn(
                label: Text('Session', style: TextStyle(color: Colors.white))),
            DataColumn(
                label: Text('Position', style: TextStyle(color: Colors.white))),
            DataColumn(
                label:
                    Text('Description', style: TextStyle(color: Colors.white))),
            DataColumn(
                label: Text('Rate', style: TextStyle(color: Colors.white))),
          ],
          rows: [
            // Position rows
            ...positions.asMap().entries.map((entry) {
              int index = entry.key;
              var position = entry.value;

              return DataRow(
                cells: [
                  DataCell(Text('${index + 1}',
                      style: const TextStyle(color: Colors.white))),
                  DataCell(Text(
                      position.startDate != null
                          ? CustomWidgets.formattedStringDates(
                              position.startDate!)
                          : '-',
                      style: const TextStyle(color: Colors.white))),
                  DataCell(Text(position.sessionName ?? '-',
                      style: const TextStyle(color: Colors.white))),
                  DataCell(Text(
                    () {
                      String name = position.positionName ?? '-';
                      num? suffix = position.positionOrder;
                      if (suffix != null && suffix > 0) {
                        name += ' -$suffix';
                      }
                      return name;
                    }(),
                    style: const TextStyle(color: Colors.white),
                  )),
                  DataCell(
                      Text('N/A', style: const TextStyle(color: Colors.white))),
                  DataCell(Text(
                      '\$${(position.freelanceEcRate ?? 0).toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.white))),
                ],
              );
            }),

            // Total row
            DataRow(
              cells: [
                const DataCell(Text('')),
                const DataCell(Text('')),
                const DataCell(Text('')),
                const DataCell(Text('')),
                DataCell(Text('Total:',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold))),
                DataCell(Text(
                    '\$${_calculatePositionsTotal(positions).toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold))),
              ],
            ),

            // Extra Compensation row
            DataRow(
              cells: [
                const DataCell(Text('')),
                const DataCell(Text('')),
                const DataCell(Text('')),
                const DataCell(Text('')),
                DataCell(Text('Extra Compensation:',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold))),
                DataCell(Text(
                    '\$${(extraCompensation ?? 0).toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold))),
              ],
            ),

            // Grand Total row
            DataRow(
              cells: [
                const DataCell(Text('')),
                const DataCell(Text('')),
                const DataCell(Text('')),
                const DataCell(Text('')),
                DataCell(Text('Grand total:',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold))),
                DataCell(Text(
                    '\$${(_calculatePositionsTotal(positions) + (extraCompensation ?? 0)).toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold))),
              ],
            ),
          ],
          headingRowColor: WidgetStateProperty.all(Colors.black),
          dataRowColor: WidgetStateProperty.all(Colors.black),
          headingRowHeight: 50.0,
          dataRowHeight: 50.0,
          border: TableBorder(
            horizontalInside: const BorderSide(color: pinkColor),
            borderRadius: BorderRadius.circular(10),
          ),
          columnSpacing: 24.0,
        ),
      ),
    );
  }

  double _calculatePositionsTotal(List positions) {
    double total = 0;
    for (var position in positions) {
      total += (position.freelanceEcRate ?? 0).toDouble();
    }
    return total;
  }
}
