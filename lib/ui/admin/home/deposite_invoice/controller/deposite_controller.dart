import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MockEstimate {
  Terms? terms;
  Tax? tax;
  String? sId;
  String? eventName;
  String? eventStart;
  String? eventEnd;
  int? depositPercentage;

  MockEstimate({
    this.terms,
    this.tax,
    this.sId,
    this.eventName,
    this.eventStart,
    this.eventEnd,
    this.depositPercentage,
  });
}

class Terms {
  int? fullDayHours;
  int? halfDayHours;
  int? overTimeHours;

  Terms({this.fullDayHours, this.halfDayHours, this.overTimeHours});
}

class Tax {
  String? taxName;
  int? taxValue;

  Tax({this.taxName, this.taxValue});
}

class MockSession {
  String? sId;
  String? sessionName;
  String? sessionStart;
  String? sessionEnd;
  int? positionsCount;
  int? shiftCount;


  MockSession({
    this.sId,
    this.sessionName,
    this.sessionStart,
    this.sessionEnd,
    this.positionsCount,
    this.shiftCount,
  });
}

class MockResult {
  Map<String, Map<String, dynamic>>? positionEachSessionTotals;
  double? totalEstimate;
  double? totalExcOTDT;
  double? totalOTDT;

  MockResult({
    this.positionEachSessionTotals,
    this.totalEstimate,
    this.totalExcOTDT,
    this.totalOTDT,
  });
}

class MockConfiguration {
  List<String>? sessionId;
  String? estimateName;
  String? id;

  MockConfiguration({this.sessionId, this.estimateName, this.id});
}

class MockSubmittedEstimate {
  String estimateNumber;
  MockConfiguration config;
  List<MockSession> sessions;
  MockResult result;
  Terms terms;
  Tax tax;
  int depositPercentage;

  MockSubmittedEstimate({
    required this.estimateNumber,
    required this.config,
    required this.sessions,
    required this.result,
    required this.terms,
    required this.tax,
    required this.depositPercentage,
  });
}

class DepositController extends GetxController {
  var fulldayHoursController = TextEditingController().obs;
  var halfdayHoursController = TextEditingController().obs;
  var overTimeHoursController = TextEditingController().obs;
  var taxController = TextEditingController().obs;
  var taxNameController = TextEditingController().obs;
  var depositPercentageController = TextEditingController().obs;
  var showOTDTSeparately = false.obs;
  var isHalfDayPriceIncrement = false.obs;
  var vatAmount = 0.0.obs;
  var estimate = MockEstimate().obs;
  var sessionsList = <MockSession>[].obs;
  var result = MockResult().obs;
  var currentConfig = MockConfiguration().obs;
  var submittedEstimates = <MockSubmittedEstimate>[].obs;
  var selectedEstimateIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fulldayHoursController.value = TextEditingController();
    halfdayHoursController.value = TextEditingController();
    overTimeHoursController.value = TextEditingController();
    taxController.value = TextEditingController();
    taxNameController.value = TextEditingController();
    depositPercentageController.value = TextEditingController();
  }

  @override
  void onClose() {
    fulldayHoursController.value.dispose();
    halfdayHoursController.value.dispose();
    overTimeHoursController.value.dispose();
    taxController.value.dispose();
    taxNameController.value.dispose();
    depositPercentageController.value.dispose();
    super.onClose();
  }

  void calculateInBackground() {
    // Simulate background calculation
    // In a real app, this could trigger API calls to recalculate totals
    update(); // Trigger UI update for GetX reactive state
  }

  void updateSelectedEstimate(int index) {
    selectedEstimateIndex.value = index;
    var selected = submittedEstimates[index];
    currentConfig.value = selected.config;
    sessionsList.assignAll(selected.sessions);
    result.value = selected.result;
    estimate.value.terms = selected.terms;
    estimate.value.tax = selected.tax;
    estimate.value.depositPercentage = selected.depositPercentage;

    // Update controllers
    fulldayHoursController.value.text = selected.terms.fullDayHours.toString();
    halfdayHoursController.value.text = selected.terms.halfDayHours.toString();
    overTimeHoursController.value.text =
        selected.terms.overTimeHours.toString();
    taxNameController.value.text = selected.tax.taxName ?? "";
    taxController.value.text =
        selected.tax.taxValue != null ? "% ${selected.tax.taxValue}" : "";
    depositPercentageController.value.text =
        selected.depositPercentage.toString();
  }

  void initializeDummyData() {
    estimate.value = MockEstimate(
      sId: "event_001",
      eventName: "Sample Event",
      eventStart: "2025-09-01",
      eventEnd: "2025-09-03",
      depositPercentage: 50,
    );

    submittedEstimates.assignAll([
      MockSubmittedEstimate(
        estimateNumber: "Estimate #1",
        config: MockConfiguration(
          sessionId: ["session_001", "session_002"],
          estimateName: "Deposit Estimate 1",
          id: "config_001",
        ),
        sessions: [
          MockSession(
            sId: "session_001",
            sessionName: "Session 1",
            sessionStart: "2025-09-01",
            sessionEnd: "2025-09-01",
            positionsCount: 5,
          ),
          MockSession(
            sId: "session_002",
            sessionName: "Session 2",
            sessionStart: "2025-09-02",
            sessionEnd: "2025-09-02",
            positionsCount: 3,
          ),
        ],
        result: MockResult(
          positionEachSessionTotals: {
            "session_001": {
              "regular": 1000.0,
              "totalExcOTDT": 800.0,
              "totalOTDT": 200.0,
            },
            "session_002": {
              "regular": 424.0, // Adjusted to yield $212.00 with 50% deposit
              "totalExcOTDT": 324.0,
              "totalOTDT": 100.0,
            },
          },
          totalEstimate: 1424.0, // 1000 + 424
          totalExcOTDT: 1124.0, // 800 + 324
          totalOTDT: 300.0, // 200 + 100
        ),
        terms: Terms(fullDayHours: 8, halfDayHours: 4, overTimeHours: 2),
        tax: Tax(taxName: "VAT", taxValue: 10),
        depositPercentage: 50,
      ),
      MockSubmittedEstimate(
        estimateNumber: "Estimate #2",
        config: MockConfiguration(
          sessionId: ["session_003"],
          estimateName: "Deposit Estimate 2",
          id: "config_002",
        ),
        sessions: [
          MockSession(
            sId: "session_003",
            sessionName: "Session 3",
            sessionStart: "2025-09-03",
            sessionEnd: "2025-09-03",
            positionsCount: 4,
          ),
        ],
        result: MockResult(
          positionEachSessionTotals: {
            "session_003": {
              "regular": 800.0,
              "totalExcOTDT": 700.0,
              "totalOTDT": 100.0,
            },
          },
          totalEstimate: 800.0,
          totalExcOTDT: 700.0,
          totalOTDT: 100.0,
        ),
        terms: Terms(fullDayHours: 9, halfDayHours: 5, overTimeHours: 3),
        tax: Tax(taxName: "GST", taxValue: 15),
        depositPercentage: 75,
      ),
    ]);

    if (submittedEstimates.isNotEmpty) {
      updateSelectedEstimate(0);
    }
  }
}
