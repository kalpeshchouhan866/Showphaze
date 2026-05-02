import 'dart:developer';

import 'package:showphaze/utils/calculator.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

import '../network/model/new_request_detail_model.dart';
import '../network/model/new_request_details_position_list.dart';
import '../network/model/session_info_model.dart';
import 'package:timezone/data/latest_all.dart' as tzData;

import '../services/js_calculator_service.dart';

/// Classes for Offloading Calculation Data

class CalculationParams {
  final List<SessionInfoModel> sessionsList;
  final Map<String, List<Map<String, dynamic>>> sessionPositions;
  final dynamic estimate;
  final double vatPercentage;

  CalculationParams({
    required this.sessionsList,
    required this.sessionPositions,
    required this.estimate,
    required this.vatPercentage,
  });
}

extension CalculationParamsExtension on CalculationParams {
  Map<String, dynamic> toJson() => {
        'sessionsList': sessionsList.map((s) => s.toJson()).toList(),
        'sessionPositions': sessionPositions,
        'estimate': estimate,
        'vatPercentage': vatPercentage,
      };

  static CalculationParams fromJson(Map<String, dynamic> json) {
    return CalculationParams(
      sessionsList: (json['sessionsList'] as List)
          .map((s) => SessionInfoModel.fromJson(s))
          .toList(),
      sessionPositions: Map<String, List<Map<String, dynamic>>>.from(
          (json['sessionPositions'] as Map)
              .map((k, v) => MapEntry(k, List<Map<String, dynamic>>.from(v)))),
      estimate: json['estimate'],
      vatPercentage: (json['vatPercentage'] ?? 0).toDouble(),
    );
  }
}

Map<String, dynamic> performHeavyCalculationWrapper(Map<String, dynamic> json) {
  final params = CalculationParamsExtension.fromJson(json);
  final result = performHeavyCalculation(params);
  return result.toJson();
}

class CalculationResult {
  final double contractorTotal;
  final double totalEstimate;
  final double estimatedProfit;
  final double grandTotal;
  final double vatAmount;
  final double totalOTDT;
  final double totalExcOTDT;
  final double totalIncOTDT;

  /// Map to store totals per session.
  /// Key: sessionId, Value: a map containing:
  ///   - "regular": regular total,
  ///   - "totalOTDT": overtime + double time,
  ///   - "totalExcOTDT": total excluding OT/DT,
  ///   - "totalIncOTDT": total including OT/DT.
  final Map<String, Map<String, double>>? positionEachSessionTotals;
  final Map<String, Map<String, dynamic>> positionWiseOTDTData;

  CalculationResult({
    required this.contractorTotal,
    required this.totalEstimate,
    required this.estimatedProfit,
    required this.grandTotal,
    required this.vatAmount,
    required this.totalOTDT,
    required this.totalExcOTDT,
    required this.totalIncOTDT,
    this.positionEachSessionTotals,
    required this.positionWiseOTDTData,
  });

  Map<String, dynamic> toJson() => {
        'contractorTotal': contractorTotal,
        'totalEstimate': totalEstimate,
        'estimatedProfit': estimatedProfit,
        'grandTotal': grandTotal,
        'vatAmount': vatAmount,
        'totalOTDT': totalOTDT,
        'totalExcOTDT': totalExcOTDT,
        'totalIncOTDT': totalIncOTDT,
        'positionEachSessionTotals': positionEachSessionTotals,
        'positionWiseOTDTData': positionWiseOTDTData,
      };

  static CalculationResult fromJson(Map<String, dynamic> json) {
    return CalculationResult(
      contractorTotal: json['contractorTotal']?.toDouble() ?? 0.0,
      totalEstimate: json['totalEstimate']?.toDouble() ?? 0.0,
      estimatedProfit: json['estimatedProfit']?.toDouble() ?? 0.0,
      grandTotal: json['grandTotal']?.toDouble() ?? 0.0,
      vatAmount: json['vatAmount']?.toDouble() ?? 0.0,
      totalOTDT: json['totalOTDT']?.toDouble() ?? 0.0,
      totalExcOTDT: json['totalExcOTDT']?.toDouble() ?? 0.0,
      totalIncOTDT: json['totalIncOTDT']?.toDouble() ?? 0.0,
      positionEachSessionTotals: json['positionEachSessionTotals'] != null
          ? (json['positionEachSessionTotals'] as Map).map((key, value) =>
              MapEntry(key.toString(),
                  Map<String, double>.from(value as Map<dynamic, dynamic>)))
          : null,
      positionWiseOTDTData: (json['positionWiseOTDTData'] as Map).map(
          (key, value) => MapEntry(key.toString(),
              Map<String, double>.from(value as Map<dynamic, dynamic>))),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalculationResult &&
          runtimeType == other.runtimeType &&
          contractorTotal == other.contractorTotal &&
          totalEstimate == other.totalEstimate &&
          estimatedProfit == other.estimatedProfit &&
          grandTotal == other.grandTotal &&
          vatAmount == other.vatAmount &&
          totalOTDT == other.totalOTDT &&
          totalExcOTDT == other.totalExcOTDT &&
          totalIncOTDT == other.totalIncOTDT;

  @override
  int get hashCode => Object.hash(
      contractorTotal,
      totalEstimate,
      estimatedProfit,
      grandTotal,
      vatAmount,
      totalOTDT,
      totalExcOTDT,
      totalIncOTDT);
}

CalculationResult performHeavyCalculation(CalculationParams params) {
  // Initialize time zone database in this isolate.
  tzData.initializeTimeZones();

  final eventData = EventData.fromJson(params.estimate);

  double contractorTotal = 0.0;
  double overallRegularEstimate = 0.0;
  double overallFullEstimateExcludOTDT = 0.0;
  double overallOvertimeEstimate = 0.0;
  double overallDoubleTimeEstimate = 0.0;

  Map<String, Map<String, double>> sessionTotals = {};
  Map<String, Map<String, dynamic>> positionWiseTotals = {};

  final Map<String, List<PositionsDetails>> sessionPositionData =
      params.sessionPositions.map((key, value) => MapEntry(
          key, value.map((p) => PositionsDetails.fromJson(p)).toList()));

  for (var session in params.sessionsList) {
    final sessionId = session.sId;

    final List<PositionsDetails> positionsForSession =
        sessionPositionData[sessionId] ?? [];

    double sessionContractorTotal = 0.0;
    double sessionRegularTotal = 0.0;
    double sessionOvertimeTotal = 0.0;
    double sessionDoubleTimeTotal = 0.0;

    for (var position in positionsForSession) {
      String timeIn = "";
      String timeOut = "";
      if (position.timeIn != null && position.timeOut != null) {
        timeIn = CustomWidgets.utcToTimezoneDateAndTime(
            position.timeIn!, eventData.eventTimeZone!);
        timeOut = CustomWidgets.utcToTimezoneDateAndTime(
            position.timeOut!, eventData.eventTimeZone!);
      }

      final timeDiffData = (position.timeIn != null && position.timeOut != null)
          ? Calculator.calculateTimeDiffNew(
              timeIn, timeOut, position.selectOption ?? "",
              terms: eventData.terms,
              isHalfday: position.isHalfdayHours?.value ?? false)
          : {};

      double timeDiff = (position.timeIn != null && position.timeOut != null)
          ? (position.timeIn == "TBD" && position.timeOut == "TBD")
              ? position.numberOfHours != null
                  ? position.numberOfHours?.toDouble()
                  : 0
              : timeDiffData['timeDiff']
          : 0;

      bool afterFullTime = timeDiffData['afterFullTime'] ?? false;
      double overT = timeDiffData['overtime'] ?? 0.0;
      double overF = timeDiffData['overtimeHalfDay'] ?? 0.0;

      num? contractorRate = (position.updatedContractorRate != null &&
              position.updatedContractorRate != 0)
          ? position.updatedContractorRate
          : position.contractorRate;

      double contractorEstimate = Calculator.calcEstimate(
        eventData.terms,
        contractorRate,
        timeDiff,
        afterFullTime: afterFullTime,
        overT: (position.isHalfdayHours?.value ?? false) ? overF : overT,
        overtimeForHalfDay: overF,
        position: position,
      );
      sessionContractorTotal += contractorEstimate;

      num? rate = (position.estimateAppliedRate != null &&
              position.estimateAppliedRate != 0)
          ? position.estimateAppliedRate
          : position.defaultRate;

      // Map<String, double> estimates =
      //     JsCalculatorService.instance.calculateEstimateWithJS(
      //   halfDayHours: eventData.terms?.halfDayHours,
      //   fullDayHours: eventData.terms?.fullDayHours,
      //   overTimeHours: eventData.terms?.overTimeHours,
      //   appliedRate: rate?.toDouble() ?? 0.0,
      //   timeIn: timeIn,
      //   timeOut: timeOut,
      //   eventTimezone: eventData.eventTimeZone,
      //   numberOfHours: position.numberOfHours?.toDouble(),
      //   isHalfDay: position.isHalfdayHours?.value ?? false,
      //   isHourlyRate: false,
      // );

      double hoursDifferenceBreak1 = 0.0;
      DateTime? break1 = DateTime.tryParse(position.firstBreak ?? "");

      DateTime? break1In = DateTime.tryParse(position.afterFirstBreakIn ?? "");
      if (break1 != null && break1In != null) {
        int differencebreak1 = break1In.difference(break1).inMilliseconds;
        int absoluteDifference1 = differencebreak1.abs();
        // Convert milliseconds to hours
        if (position.selectOption != "meal provided" &&
            position.selectOption != "NA") {
          hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
        }
      }
      if (position.timeIn == "TBD" || position.timeOut == "TBD") {
        if (position.numberOfHours! > 5) {
          if (position.selectOption != "meal provided" &&
              position.selectOption != "NA") {
            hoursDifferenceBreak1 = 1;
          }
        }
      }

      bool isFullDay = position.isFullDay ?? false;
      bool isHalfDay = (position.isHalfdayHours?.value ?? false)
          ? (position.positionTerms?.clientHalfDayInc ??
              eventData.terms?.clientHalfDayInc ??
              false)
          : false;
      bool isHourlyRate = position.positionTerms?.clientHourlyRate ??
          eventData.terms?.clientHourlyRate ??
          false;

      Map<String, double> estimates = JsCalculatorService.instance
          .calcFullAndOtEstimateJs(
              halfDayHours: (isFullDay && !isHalfDay && !isHourlyRate)
                  ? 0
                  : (position.positionTerms?.termsForClient ?? false)
                      ? position.positionTerms?.halfDayHours
                      : eventData.terms?.halfDayHours,
              halfDayHoursData:
                  (position.positionTerms?.termsForClient ?? false)
                      ? position.positionTerms?.halfDayHours
                      : eventData.terms?.halfDayHours,
              fullDayHours: (position.positionTerms?.termsForClient ?? false)
                  ? position.positionTerms?.fullDayHours
                  : eventData.terms?.fullDayHours,
              overTimeHours: (position.positionTerms?.termsForClient ?? false)
                  ? position.positionTerms?.overTimeHours
                  : eventData.terms?.overTimeHours,
              appliedRate: rate?.toDouble() ?? 0.0,
              timeIn: timeIn,
              timeOut: timeOut,
              eventTimezone: eventData.eventTimeZone,
              numberOfHours: position.numberOfHours?.toDouble(),
              isHalfDay: isHalfDay,
              isHourlyRate: isHourlyRate,
              firstBreak: hoursDifferenceBreak1.toInt());

      String positionKey = "${sessionId}_${position.sId}";

// Extract values from estimates
      double otHours = estimates["otHours"] ?? 0;
      double dtHours = estimates["dtHours"] ?? 0;
      double midnightHours = estimates["midnightHours"] ?? 0;
      double fullTimeHours = estimates["fullTimeHours"] ?? 0;

      double estimateExcOTDT = estimates["fullTimeEstimate"] ?? 0;
      double estimateOTDT = estimates["overTimeEstimate"] ?? 0;
      double estimateIncOTDT = estimates["totalEstimate"] ?? 0;

// Update positionWiseTotals to match JS output:
      positionWiseTotals[positionKey] = {
        "overTime": otHours,
        "doubleTime": dtHours,
        "midNightHours": midnightHours,
        "fullTime": fullTimeHours,
        "estimateExcOT_DT": estimateExcOTDT,
        "OT_DT": estimateOTDT,
        "estimateIncOT_DT": estimateIncOTDT,
      };

      overallRegularEstimate += estimates["totalEstimate"] ?? 0;
      overallFullEstimateExcludOTDT += estimates["fullTimeEstimate"] ?? 0;
      overallOvertimeEstimate += estimates["overTimeEstimate"] ?? 0;
      overallDoubleTimeEstimate += estimates["doubleTimeEstimate"] ?? 0;

      sessionRegularTotal += estimates["totalEstimate"] ?? 0;
      sessionOvertimeTotal += estimates["overTimeEstimate"] ?? 0;
      sessionDoubleTimeTotal += estimates["doubleTimeEstimate"] ?? 0;
    }

    contractorTotal += sessionContractorTotal;

    double sessionOTDT = sessionOvertimeTotal + sessionDoubleTimeTotal;
    double sessionExcOTDT =
        sessionRegularTotal - sessionOTDT; // Subtract OT/DT from total
    double sessionIncOTDT = sessionRegularTotal;

    sessionTotals[sessionId!] = {
      "regular": sessionRegularTotal,
      "totalOTDT": sessionOTDT,
      "totalExcOTDT": sessionExcOTDT,
      "totalIncOTDT": sessionIncOTDT,
    };
  }

  // ✅ Fixed: Total estimate includes regular + OT/DT
  double totalOTDT = overallOvertimeEstimate + overallDoubleTimeEstimate;
  double totalExcOTDT =
      overallFullEstimateExcludOTDT; // This is already excluding OT/DT
  double totalIncOTDT = overallRegularEstimate;

  double totalEstimate = totalIncOTDT;
  double estimatedProfit = totalEstimate - contractorTotal;

  double vatPercentage = params.vatPercentage;
  double vatAmount = (totalEstimate * vatPercentage) / 100.0;
  double grandTotal = totalEstimate + vatAmount;

  log("Regular Total: $overallRegularEstimate");
  log("Overtime Total: $overallOvertimeEstimate");
  log("Double Time Total: $overallDoubleTimeEstimate");
  log("OT/DT Combined: $totalOTDT");
  log("Total Excluding OT/DT: $totalExcOTDT");
  log("Total Including OT/DT: $totalIncOTDT");

  return CalculationResult(
      totalOTDT: totalOTDT,
      totalIncOTDT: totalIncOTDT,
      totalExcOTDT: totalExcOTDT,
      vatAmount: vatAmount,
      contractorTotal: contractorTotal,
      totalEstimate: totalEstimate,
      estimatedProfit: estimatedProfit,
      grandTotal: grandTotal,
      positionEachSessionTotals: sessionTotals,
      positionWiseOTDTData: positionWiseTotals);
}
