import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showphaze/network/model/configured_estimate_model.dart';
import 'package:showphaze/network/model/estimate_response_model.dart';
import 'package:showphaze/network/model/invoice_reponse_model.dart';
import 'package:showphaze/network/model/new_request_detail_model.dart';
import 'package:showphaze/ui/client_side/home/controller/client_config_controller.dart';

class ClientEstimateController extends GetxController
    with GetTickerProviderStateMixin {
  final clientConfigController = Get.put(ClientConfigController());

  var selectedConfigIndex = 0.obs;
  var selectedConfigInvoiceIndex = 0.obs;
  final selectedInvoiceType = "perPosition".obs;
  var showOTDTSeparately = false.obs;

  TabController? configuredEstimateTabController;
  TabController? configuredInvoiceTabController;
  void initializeTabController() {
    final configs = clientConfigController.getSubmittedLatestConfigEstimate;
    if (configs.isEmpty) return;

    configuredEstimateTabController = TabController(
      length: configs.length,
      vsync: this,
      initialIndex: selectedConfigIndex.value,
    );

    configuredEstimateTabController?.addListener(() {
      if (configuredEstimateTabController!.indexIsChanging) {
        updateTabIndex(configuredEstimateTabController!.index);
      }
    });
  }

  void initializeInvoiceTabController() {
    final configsInvoice =
        clientConfigController.getSubmittedLatestConfigInvoice;
    if (configsInvoice.isEmpty) return;

    configuredInvoiceTabController = TabController(
      length: configsInvoice.length,
      vsync: this,
      initialIndex: selectedConfigInvoiceIndex.value,
    );

    configuredInvoiceTabController?.addListener(() {
      if (configuredInvoiceTabController!.indexIsChanging) {
        updateTabIndex(configuredInvoiceTabController!.index);
      }
    });
  }

  Configurations? get currentConfig {
    final configs = clientConfigController.getSubmittedLatestConfigEstimate;
    final index = selectedConfigIndex.value;

    if (configs.isNotEmpty && index >= 0 && index < configs.length) {
      return configs[index].estimate?.configurations;
    }
    return null;
  }

  Configurations? get currentInvoiceConfig {
    final configs = clientConfigController.getSubmittedLatestConfigInvoice;
    final index = selectedConfigInvoiceIndex.value;

    if (configs.isNotEmpty && index >= 0 && index < configs.length) {
      return configs[index].invoice?.configurations;
    }
    return null;
  }

  void updateTabIndex(int index) {
    selectedConfigIndex.value = index;

    // Add any additional logic needed when changing tabs
  }

  void updateTabInvoiceIndex(int index) {
    selectedConfigInvoiceIndex.value = index;

    // Add any additional logic needed when changing tabs
  }

  // Add these new reactive variables
  final filteredSessions = <Session>[].obs;
  final invoiceSubtotal = 0.0.obs;
  final invoiceVatAmount = 0.0.obs;
  final invoiceGrandTotal = 0.0.obs;
  final currentInvoiceType = "perPosition".obs;
  final currentInvoice = Rxn<Invoice>();
  var reimbursementTotals =
      <Map<String, dynamic>>[].obs; // New list for reimbursement totals

  void updateInvoiceData(NewRequestDetailModel model, calculatePositionTotal) {
    final config = clientConfigController
        .getSubmittedLatestConfigInvoice[selectedConfigInvoiceIndex.value];

    final invoice = config.invoice;
    currentInvoice.value = config.invoice;
    final sessionIds = currentInvoiceConfig?.sessionId ?? [];

    // Update filtered sessions
    filteredSessions.value = invoice?.sessions
            ?.where((session) => sessionIds.contains(session.id))
            .toList() ??
        [];
    // Compute reimbursement totals by category
    final categorySums = <String, double>{};
    invoice?.reimbursementCategoryTotals?.forEach((category) {
      category.reimbursements?.forEach((reimbursement) {
        final categoryType =
            reimbursement.reImbursementCategoryType ?? 'Unknown';
        final totalAmount =
            reimbursement.totalApprovedAmount?.toDouble() ?? 0.0;
        categorySums[categoryType] =
            (categorySums[categoryType] ?? 0.0) + totalAmount;
      });
    });

    // Convert categorySums to a list of maps for UI consumption
    reimbursementTotals.value = categorySums.entries
        .map((entry) => {
              'categoryType': entry.key,
              'total': entry.value,
            })
        .toList();

    // Calculate total reimbursement amount for grand total
    final reimbursementTotal = categorySums.values.fold<double>(
      0.0,
      (sum, totalAmount) => sum + totalAmount,
    );

    // Update calculations
    invoiceSubtotal.value = filteredSessions.fold(
      0.0,
      (sum, session) =>
          sum +
          (session.positions?.fold(
                0.0,
                (s, p) => s! + calculatePositionTotal(p, model.eventData!),
              ) ??
              0.0),
    );

    invoiceVatAmount.value = (invoiceSubtotal.value *
            (model.eventData?.tax?.taxValue?.toDouble() ?? 0)) /
        100.0;

    invoiceGrandTotal.value =
        invoiceSubtotal.value + invoiceVatAmount.value + reimbursementTotal;
    currentInvoiceType.value = invoice?.invoiceType ?? "perPosition";
  }

  void refreshTabController() {
    configuredEstimateTabController?.dispose();
    configuredEstimateTabController = TabController(
      length:
          clientConfigController.getSubmittedLatestConfigEstimate.length ?? 0,
      vsync: this,
      initialIndex: selectedConfigIndex.value >
              (clientConfigController.getSubmittedLatestConfigEstimate.length) -
                  1
          ? 0
          : selectedConfigIndex.value,
    );
  }

  @override
  void onClose() {
    configuredEstimateTabController?.dispose();
    configuredInvoiceTabController?.dispose();

    super.onClose();
  }
}
