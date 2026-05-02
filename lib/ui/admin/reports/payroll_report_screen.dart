import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/widgets/colors.dart';
import 'package:showphaze/widgets/common_toolbar.dart';
import 'package:showphaze/widgets/custom_background_container.dart';
import 'package:showphaze/widgets/custom_text.dart';
import 'package:showphaze/widgets/custom_text_field.dart';
import 'package:showphaze/widgets/custom_widgets.dart';
import 'package:showphaze/ui/admin/reports/controller/admin_reports_controller.dart';
import 'package:showphaze/widgets/custom_dropdown.dart';
import 'package:showphaze/widgets/custom_button.dart';
import 'package:showphaze/widgets/custom_storke_btn.dart';
import 'package:showphaze/widgets/custom_multi_select_dropdown.dart';
import 'package:sizer/sizer.dart';

class PayrollReportScreen extends StatefulWidget {
  const PayrollReportScreen({super.key});

  @override
  State<PayrollReportScreen> createState() => _PayrollReportScreenState();
}

class _PayrollReportScreenState extends State<PayrollReportScreen> {
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  final adminReportController = Get.put(AdminReportsController());

  final List<String> contractorTypeOptions = [
    "All Type",
    "W2",
    "1099",
    "V.C",
    "Outsourced",
    "Third Party"
  ];
  final List<String> paymentStatusOptions = [
    "Exclude Paid",
    "Include Paid",
  ];
  final List<String> dateTypeOptions = [
    "Scheduled Payment",
    "PO Accepted Date"
  ];

  @override
  void initState() {
    startDateController.text = DateTime.now()
        .subtract(const Duration(days: 30))
        .toIso8601String()
        .split('T')[0];
    endDateController.text = DateTime.now().toIso8601String().split('T')[0];

    adminReportController.payrollContractorType.clear();
    adminReportController.payrollContractorType.add("All Type");
    adminReportController.payrollPaymentStatus.value = "Exclude Paid";
    adminReportController.payrollDateType.value = "Scheduled Payment";
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomWidgets.noAppBar(),
      backgroundColor: Colors.transparent,
      body: CustomBackgroundContainer(
          child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        child: Column(
          children: [
            CommonToolBar(),
            SizedBox(
              height: 2.h,
            ),
            const CustomText(
              text: "Payroll Report",
              textColor: whiteColor,
              textSize: 16,
            ),
            SizedBox(
              height: 1.h,
            ),

            // Contractor Type - Multi Select
            Obx(() {
              final selectedTypes =
                  adminReportController.payrollContractorType.toList();
              return CustomMultiSelectDropdown<String>(
                heading: "Contractor Type",
                hintText: "Select contractor types",
                items: contractorTypeOptions,
                selectedItems: selectedTypes,
                itemLabel: (item) => item,
                onChanged: (selectedItems) {
                  // If "All Type" is selected
                  if (selectedItems.contains("All Type")) {
                    // If "All Type" was just selected (wasn't in previous selection)
                    if (!adminReportController.payrollContractorType
                        .contains("All Type")) {
                      // Deselect all other options and keep only "All Type"
                      adminReportController.payrollContractorType.clear();
                      adminReportController.payrollContractorType
                          .add("All Type");
                    } else {
                      // "All Type" was already selected, user deselected it
                      adminReportController.payrollContractorType.value =
                          selectedItems;
                    }
                  } else {
                    // If any other option is selected, ensure "All Type" is not included
                    adminReportController.payrollContractorType.value =
                        selectedItems
                            .where((item) => item != "All Type")
                            .toList();
                  }
                },
              );
            }),
            SizedBox(height: 2.h),

            // Payment Status
            Obx(() => CustomDropdownButton(
                  heading: "Payment Status",
                  items: paymentStatusOptions,
                  selectedValue:
                      adminReportController.payrollPaymentStatus.value,
                  onChanged: (value) {
                    adminReportController.payrollPaymentStatus.value = value!;
                  },
                )),
            SizedBox(height: 2.h),

            // Date Type
            Obx(() => CustomDropdownButton(
                  heading: "Date Type",
                  items: dateTypeOptions,
                  selectedValue: adminReportController.payrollDateType.value,
                  onChanged: (value) {
                    adminReportController.payrollDateType.value = value!;
                  },
                )),
            SizedBox(height: 2.h),
            Row(
              children: [
                // Start Date
                Expanded(
                  child: InkWell(
                    onTap: () {
                      CustomWidgets.showCustomDatePicker(
                        context: Get.context!,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(1900),
                        lastDate: DateTime(2100),
                        onDateSelected: (date) {
                          startDateController.text =
                              date.toIso8601String().split('T')[0];
                        },
                      );
                      // _selectDate(context, true);
                    },
                    child: CustomTextField(
                      heading: "Start Date",
                      controller: startDateController,
                      hintText: "MM/DD/YYYY",
                      suffixIcon: 'assets/images/ic_calender.png',
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      maxLines: 1,
                      enabled: false,
                    ),
                  ),
                ),
                SizedBox(width: 2.w),

                // End Date
                Expanded(
                  child: InkWell(
                    onTap: () {
                      CustomWidgets.showCustomDatePicker(
                        context: Get.context!,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(1900),
                        lastDate: DateTime(2100),
                        onDateSelected: (date) {
                          endDateController.text =
                              date.toIso8601String().split('T')[0];
                        },
                      );
                      // _selectDate(context, false);
                    },
                    child: CustomTextField(
                      heading: "End Date",
                      controller: endDateController,
                      maxLines: 1,
                      hintText: "MM/DD/YYYY",
                      suffixIcon: 'assets/images/ic_calender.png',
                      textInputType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      enabled: false,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.h),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: CustomStrokeBtn(
                    onTap: _clearFilters,
                    title: "Clear Filters",
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: CustomButton(
                    onTap: _getReport,
                    color: pinkColor,
                    title: "Get Reports",
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
          ],
        ),
      )),
    );
  }

  void _clearFilters() {
    startDateController.clear();
    endDateController.clear();
    adminReportController.payrollContractorType.value = [];
    adminReportController.payrollPaymentStatus.value = "Exclude Paid";
    adminReportController.payrollDateType.value = "Scheduled Payment";
    CustomWidgets.successSnackBar(content: "Filters cleared");
  }

  void _getReport() {
    if (startDateController.text.isEmpty || endDateController.text.isEmpty) {
      CustomWidgets.errorSnackBar(content: "Please select start and end dates");
      return;
    }

    adminReportController.hitExportConsolidatedPayrollReportApi(
      startDate: startDateController.text,
      endDate: endDateController.text,
      contractorTypes: adminReportController.payrollContractorType.toList(),
      paymentStatus: adminReportController.payrollPaymentStatus.value,
      dateType: adminReportController.payrollDateType.value,
    );
  }
}
