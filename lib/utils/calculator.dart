import 'dart:math' as math;

import 'package:showphaze/network/model/new_request_detail_model.dart';

class Calculator {
  static Map<String, dynamic> calculateTimeDiffNew(
      String utcDate1, String utcDate2, String WA,
      {dynamic terms, bool isHalfday = false}) {
    try {
      // 1. Validate inputs.
      if (utcDate1.isEmpty || utcDate2.isEmpty || WA.isEmpty) {
        throw Exception("Missing required inputs");
      }

      // 2. Parse the UTC date strings.
      DateTime? date1 = DateTime.tryParse(utcDate1);
      DateTime? date2 = DateTime.tryParse(utcDate2);
      if (date1 == null || date2 == null) {
        throw Exception("Invalid date format");
      }

      // 3. Adjust if date2 is before date1 (overnight shift adjustment).
      if (!date2.isAfter(date1)) {
        // If date2 is before or exactly equal to date1, add one day
        date2 = date2.add(const Duration(days: 1));
      }

      // 4. Calculate the total time difference in hours.
      int differenceInMs = date2.difference(date1).inMilliseconds;
      double totalHours = differenceInMs / (1000 * 60 * 60);
      double timeDiff = double.parse(totalHours.toStringAsFixed(2));

      // 5. Determine the "full day" and "half day" end times.
      // Convert the full day threshold (in hours) into milliseconds.
      int fullDayMilliseconds = (terms?.fullDayHours)! * 60 * 60 * 1000;

      int halfDayMilliseconds = (terms.halfDayHours)! * 60 * 60 * 1000;

      // Use whichever comes first: date1 + fullDay or date2.
      DateTime candidateFullDay =
          date1.add(Duration(milliseconds: fullDayMilliseconds));
      DateTime fullTimeEnd =
          candidateFullDay.isBefore(date2) ? candidateFullDay : date2;

      DateTime candidateHalfTimeEnd =
          date1.add(Duration(milliseconds: halfDayMilliseconds));
      DateTime halfTimeEnd =
          candidateHalfTimeEnd.isBefore(date2) ? candidateHalfTimeEnd : date2;

      // 6. Determine the overtime window (midnight to 8 AM).
      // Decide which day's midnight to use: if the shift is at least 24 hours,
      // use the day of date1; otherwise, use the day of date2.
      const int dayInMs = 24 * 60 * 60 * 1000;
      DateTime midnight;
      if (date2.difference(date1).inMilliseconds >= dayInMs) {
        midnight = DateTime(date1.year, date1.month, date1.day);
      } else {
        midnight = DateTime(date2.year, date2.month, date2.day);
      }
      DateTime midnightTo6amStart = midnight;
      DateTime midnightTo6amEnd = midnight.add(const Duration(hours: 6));

      // 7. Calculate the effective overlap between the shift and the overtime window.
      // In the JavaScript version, the end of the overlap is taken as the earlier of
      // midnight+8 hours and fullTimeEnd.
      DateTime overlapStart =
          date1.isAfter(midnightTo6amStart) ? date1 : midnightTo6amStart;
      DateTime overlapEnd = fullTimeEnd.isBefore(midnightTo6amEnd)
          ? fullTimeEnd
          : midnightTo6amEnd;

      DateTime overlapHalfDayEnd = halfTimeEnd.isBefore(midnightTo6amEnd)
          ? halfTimeEnd
          : midnightTo6amEnd;

      double overtimeHours = 0.0;
      double overtimeHalfDay = 0.0;

      if (overlapEnd.isAfter(overlapStart)) {
        overtimeHours = overlapEnd.difference(overlapStart).inMilliseconds /
            (1000 * 60 * 60);
        overtimeHours = double.parse(overtimeHours.toStringAsFixed(2));
// used when is halfday true
// add here condition this will only be calculated if halfday is true.
        if (isHalfday == true) {
          overtimeHalfDay =
              overlapHalfDayEnd.difference(overlapStart).inMilliseconds /
                  (1000 * 60 * 60);
          overtimeHalfDay = double.parse(overtimeHalfDay.toStringAsFixed(2));
        }
      }

      // 8. Determine if the shift is "after full time"
      // (i.e. the full-time period ends before the overtime window begins).
      bool afterFullTime = !fullTimeEnd.isAfter(midnightTo6amStart);

      return {
        "timeDiff": timeDiff,
        "afterFullTime": afterFullTime,
        "overtime":
            overtimeHours, // used for overtime as well as for midnight window 12 to 6
        "overtimeHalfDay": overtimeHalfDay, // used when is halfday true
      };
    } catch (error) {
      // In case of any error, return safe defaults.
      return {
        "timeDiff": 0.00,
        "afterFullTime": true,
        "overtime": 0.00,
        "overtimeHalfDay": 0.00,
      };
    }
  }

  static double calcEstimate(
    dynamic terms,
    dynamic appliedRate,
    double timeDiff, {
    bool afterFullTime = true,
    double overT = 0,
    dynamic position,
    double overtimeForHalfDay = 0,
  }) {
    bool isHalfDay = false;
    if (position?.isHalfdayHours?.value != null) {
      isHalfDay = position.isHalfdayHours.value;
    }

    double halfDay = isHalfDay ? 0 : (terms?.halfDayHours?.toDouble() ?? 0);
    double fullDay = isHalfDay
        ? (terms?.halfDayHours?.toDouble() ?? 0)
        : (terms?.fullDayHours?.toDouble() ?? 0);
    double overTime = terms?.overTimeHours?.toDouble() ?? 0;

    // Parse breaks
    DateTime? break1 = DateTime.tryParse(position?.firstBreak ?? "");
    DateTime? break1In = DateTime.tryParse(position?.afterFirstBreakIn ?? "");
    DateTime? break2 = DateTime.tryParse(position?.secondBreak ?? "");
    DateTime? break2In = DateTime.tryParse(position?.afterSecondBreakIn ?? "");

    double? hoursDifferenceBreak1, hoursDifferenceBreak2;
    if (position?.selectOption != "NA" &&
        position?.selectOption != "meal provided") {
      if (break1 != null && break1In != null) {
        int diff1 = break1In.difference(break1).inMilliseconds.abs();
        hoursDifferenceBreak1 = diff1 / (1000 * 60 * 60);
      }
      if (break2 != null && break2In != null) {
        int diff2 = break2In.difference(break2).inMilliseconds.abs();
        hoursDifferenceBreak2 = diff2 / (1000 * 60 * 60);
      }
    }

    double firstBreak = 0, secondBreak = 0;
    if ((position?.timeIn == "TBD" &&
            position?.timeOut == "TBD" &&
            position.selectOption.contains("1 hour walk away")) ||
        (position?.timeIn == null && position?.timeOut == null)) {
      firstBreak = 1;
    } else if (position.selectOption.contains("1 hour walk away")) {
      firstBreak = hoursDifferenceBreak1 ?? 0;
      secondBreak = hoursDifferenceBreak2 ?? 0;
    }

    timeDiff -= (firstBreak + secondBreak);

    if (halfDay == 0 && fullDay == 0 && overTime == 0) {
      return 0;
    }

    double estimate = 0;
    double otHours = 0, dtHours = 0;

    // Calculate estimate
    if (afterFullTime) {
      if (timeDiff <= halfDay) {
        estimate = appliedRate * halfDay;
      } else if (timeDiff <= fullDay) {
        estimate = appliedRate * fullDay;
      } else if (timeDiff <= (fullDay + overTime)) {
        double overtimeWork = timeDiff - fullDay;
        double overtimePay = overtimeWork * appliedRate * 1.5;
        estimate = appliedRate * fullDay + overtimePay;
      } else {
        double remTime = timeDiff - fullDay;
        if (remTime <= overTime) {
          otHours = remTime;
        } else {
          otHours = overTime;
          dtHours = remTime - overTime;
        }
        double overtimePay = otHours * appliedRate * 1.5;
        double doubleTimePay = dtHours * appliedRate * 2.0;
        estimate = appliedRate * fullDay + overtimePay + doubleTimePay;
      }
    } else {
      double midnightOTPay = overT * 0.5 * appliedRate; // ✅ Correct 0.5x rate
      if (timeDiff <= halfDay) {
        estimate = appliedRate * (halfDay - overT) + midnightOTPay;
      } else if (timeDiff <= fullDay) {
        estimate = appliedRate * (fullDay - overT) + midnightOTPay;
      } else if (timeDiff <= (fullDay + overTime)) {
        double overtimeWork = timeDiff - fullDay;
        double overtimePay = overtimeWork * appliedRate * 1.5;
        estimate =
            appliedRate * (fullDay - overT) + midnightOTPay + overtimePay;
      } else {
        double remTime = timeDiff - fullDay;
        if (remTime <= overTime) {
          otHours = remTime;
        } else {
          otHours = overTime;
          dtHours = remTime - overTime;
        }
        double overtimePay = otHours * appliedRate * 1.5;
        double doubleTimePay = dtHours * appliedRate * 2.0;
        estimate = appliedRate * (fullDay - overT) +
            midnightOTPay +
            overtimePay +
            doubleTimePay;
      }
    }

    return estimate;
  }

  static double calcEstimateCalifornia(
      dynamic terms, dynamic appliedRate, double timeDiff,
      {bool afterFullTime = true,
      double overT = 0,
      dynamic position,
      double overtimeForHalfDay = 0}) {
    // log(appliedRate);
    bool isHalfDay = false;
    if (position?.isHalfdayHours!.value != null) {
      isHalfDay = position.isHalfdayHours!.value;
    }
    double halfDay = isHalfDay ? 0 : (terms?.halfDayHours?.toDouble() ?? 0);
    double fullDay = isHalfDay
        ? (terms?.halfDayHours?.toDouble() ?? 0)
        : (terms?.fullDayHours?.toDouble() ?? 0);
    double overTime = terms?.overTimeHours?.toDouble() ?? 0;

    final fixedTerms =
        Terms(halfDayHours: 5, fullDayHours: 10, overTimeHours: 2);

    // Parse the UTC dates
    DateTime? break1 = DateTime.tryParse(position?.firstBreak ?? "");
    DateTime? break1In = DateTime.tryParse(position?.afterFirstBreakIn ?? "");
    DateTime? break2 = DateTime.tryParse(position?.secondBreak ?? "");
    DateTime? break2In = DateTime.tryParse(position?.afterSecondBreakIn ?? "");

    double? hoursDifferenceBreak2;
    double? hoursDifferenceBreak1;
    if (position.selectOption != "NA") {
      if (position.selectOption != "meal provided") {
        if (break1 != null && break1In != null) {
          int differencebreak1 = break1In.difference(break1).inMilliseconds;
          int absoluteDifference1 = differencebreak1.abs();
          // Convert milliseconds to hours
          hoursDifferenceBreak1 = absoluteDifference1 / (1000 * 60 * 60);
        }

        if (break2 != null && break2In != null) {
          int differencebreak2 =
              break2In.difference(break2).inMilliseconds ?? 0;
          int absoluteDifference2 = differencebreak2.abs();

          // Convert milliseconds to hours
          hoursDifferenceBreak2 = absoluteDifference2 / (1000 * 60 * 60);
        }
      }
    }

    // Get the absolute value of the time difference

    double firstBreak = 0;
    double secondBreak = 0;
    if (position?.timeIn == "TBD" &&
            position?.timeOut == "TBD" &&
            position.selectOption!.contains("1 hour walk away") ||
        position?.timeIn == null && position?.timeOut == null) {
      firstBreak = 1;
    } else {
      if (position.selectOption!.contains("1 hour walk away")) {
        firstBreak = hoursDifferenceBreak1 ?? 0;
        secondBreak = hoursDifferenceBreak2 ?? 0;
      }
    }

    timeDiff -= (firstBreak + secondBreak);

    double estimate = 0;

    // if (timeDiff == 0) {
    //   timeDiff = fullDay.toDouble();
    // }

    if (halfDay == 0 && fullDay == 0 && overTime == 0) {
      return 0;
    }

    if (afterFullTime) {
      if (timeDiff <= halfDay) {
        estimate = appliedRate * halfDay;
      } else if (timeDiff <= (fixedTerms.fullDayHours ?? 0)) {
        estimate = appliedRate * fullDay + appliedRate * 1.5 * 2;
      } else if (timeDiff <= (fullDay + overTime)) {
        estimate =
            appliedRate * fullDay + (timeDiff - fullDay) * (appliedRate * 1.5);
      } else {
        estimate = appliedRate * fullDay +
            overTime * (appliedRate * 1.5) +
            (timeDiff - fullDay - overTime) * (appliedRate * 2);
      }
      return estimate;
    } else {
      double overtimePay = overT * appliedRate * 1.5; // (isHalfDay ? 1.5 : 1);

      if (timeDiff <= (fixedTerms.halfDayHours ?? 0)) {
        estimate = appliedRate * (halfDay - overT) + overtimePay;
      } else if (timeDiff <= (fixedTerms.fullDayHours ?? 0)) {
        estimate = appliedRate * (fullDay - overT) +
            overtimePay +
            appliedRate * 1.5 * 2;
      } else if (timeDiff <= (fullDay + overTime)) {
        estimate = appliedRate * (fullDay - overT) +
            (timeDiff - fullDay) * (appliedRate * 1.5) +
            overtimePay;
      } else {
        estimate = appliedRate * (fullDay - overT) +
            overTime * (appliedRate * 1.5) +
            (timeDiff - fullDay - overTime) * (appliedRate * 2) +
            overtimePay;
      }
    }

    // log('Estimate: $estimate');
    return estimate;
  }

  // Calculates separated overtime, double time, and midnight OT amounts.
  static Map<String, double> getOvertimeEstimateSeparated({
    required num overT, // midnight OT hours
    required num otHours, // regular OT hours
    required num dtHours, // double time hours
    required num rate,
  }) {
    final midnightOTRate = overT * 0.5 * rate; // 0.5x for midnight
    final overtimePay = otHours * 1.5 * rate; // 1.5x for OT
    final doubleTimePay = dtHours * 2.0 * rate; // 2x for DT

    final overtimeEstimate =
        midnightOTRate + overtimePay; // Combined midnight + OT
    final totalOTRate = overtimeEstimate + doubleTimePay; // Grand total OT+DT

    return {
      "midnightOT": midnightOTRate,
      "overtimeEstimate": overtimeEstimate, // ✅ this includes midnight + OT
      "doubleTimeEstimate": doubleTimePay, // ✅ only DT
      "totalOTRate": totalOTRate // Total OT + DT for calculation
    };
  }

  static double getFullTimeEstimate({
    required num totalHours, // includes overT + regular hours
    required num rate,
  }) {
    return totalHours.toDouble() * rate.toDouble();
  }

  static Map<String, double> calcEstimateFOROTDT(
    dynamic terms,
    dynamic appliedRate,
    double timeDiff, {
    bool afterFullTime = true,
    double overT = 0,
    bool? isHalfDay,
    bool? isHDOverride,
    breaks,
    dynamic? position,
  }) {
    double halfDay =
        (isHalfDay ?? false) ? 0 : (terms?.halfDayHours?.toDouble() ?? 0);
    double fullDay = (isHalfDay ?? false)
        ? (terms?.halfDayHours?.toDouble() ?? 0)
        : (terms?.fullDayHours?.toDouble() ?? 0);
    double overTime = terms?.overTimeHours?.toDouble() ?? 0;

    if (halfDay == 0 && fullDay == 0 && overTime == 0) {
      return {
        "regular": 0,
        "overtimeEstimate": 0,
        "doubleTimeEstimate": 0,
        "fullTimeEstimate": 0,
        "totalEstimate": 0
      };
    }

    DateTime? break1 = DateTime.tryParse(position?.firstBreak ?? "");
    DateTime? break1In = DateTime.tryParse(position?.afterFirstBreakIn ?? "");
    double firstBreak = 0;

    if ((position?.selectOption ?? "").contains("1 hour walk away")) {
      if ((position?.timeIn == "TBD" && position?.timeOut == "TBD") ||
          (position?.timeIn == null && position?.timeOut == null)) {
        firstBreak = 1;
      } else if (break1 != null && break1In != null) {
        int diff1 = break1In.difference(break1).inMilliseconds.abs();
        firstBreak = diff1 / (1000 * 60 * 60);
      }
    }

    timeDiff -= firstBreak;
    if (timeDiff <= 0) timeDiff = fullDay;

    double regularEstimate = 0;
    double fullTimeEstimate = 0;
    double otHours = 0, dtHours = 0, hours = 0;

    if (afterFullTime) {
      if (timeDiff <= halfDay) {
        regularEstimate = (appliedRate ?? 0) * halfDay;
        fullTimeEstimate = regularEstimate;
        hours = halfDay;
      } else if (timeDiff <= fullDay) {
        regularEstimate = (appliedRate ?? 0) * fullDay;
        fullTimeEstimate = regularEstimate;
        hours = fullDay;
      } else if (timeDiff <= (fullDay + overTime)) {
        double remTime = timeDiff - fullDay;
        regularEstimate = (appliedRate ?? 0) * fullDay;
        fullTimeEstimate = regularEstimate;
        otHours = remTime;
        hours = fullDay;
      } else {
        double remTime = timeDiff - fullDay;
        hours = fullDay;
        if (remTime <= overTime) {
          otHours = remTime;
        } else {
          otHours = overTime;
          dtHours = remTime - overTime;
        }
        regularEstimate = (appliedRate ?? 0) * fullDay;
        fullTimeEstimate = regularEstimate;
      }
    } else {
      // double overTimePay = overT * (appliedRate ?? 0) * 1.5;
      if (timeDiff <= halfDay) {
        regularEstimate = (appliedRate ?? 0) * (halfDay - overT);
        fullTimeEstimate = regularEstimate;
        hours = halfDay - overT;
      } else if (timeDiff <= fullDay) {
        regularEstimate = (appliedRate ?? 0) * (fullDay - overT);
        fullTimeEstimate = regularEstimate;
        hours = fullDay - overT;
      } else if (timeDiff <= (fullDay + overTime)) {
        double remTime = timeDiff - fullDay;
        regularEstimate = (appliedRate ?? 0) * (fullDay - overT);
        fullTimeEstimate = regularEstimate;
        otHours = remTime;
        hours = fullDay - overT;
      } else {
        double remTime = timeDiff - fullDay;
        regularEstimate = (appliedRate ?? 0) * (fullDay - overT);
        fullTimeEstimate = regularEstimate;
        hours = fullDay - overT;

        if (remTime <= overTime) {
          otHours = remTime;
        } else {
          otHours = overTime;
          dtHours = remTime - overTime;
        }
      }
    }

    // ✅ Final OT/DT split
    final otDetails = getOvertimeEstimateSeparated(
      overT: overT,
      otHours: otHours,
      dtHours: dtHours,
      rate: appliedRate,
    );

    // ✅ Final full estimate
    double fullEstimate = getFullTimeEstimate(
      totalHours: overT + hours,
      rate: appliedRate,
    );

    double totalEstimate = fullEstimate + (otDetails["totalOTRate"] ?? 0);

    return {
      "regular": regularEstimate,
      "overtimeEstimate": otDetails["overtimeEstimate"] ?? 0, // midnight + OT
      "doubleTimeEstimate": otDetails["doubleTimeEstimate"] ?? 0, // only DT
      "fullTimeEstimate": fullEstimate,
      "totalEstimate": totalEstimate,
      "hours": hours,
      "otHours": otHours,
      "dtHours": dtHours,
      "overT": overT
    };
  }

  static double parseDouble(dynamic value) {
    return double.tryParse(value.toString()) ?? 0.0;
  }

  // static Map<String, dynamic> calcEstimateForPO(
  //   dynamic terms,
  //   double appliedRate,
  //   bool isHalfDay,
  //   Map<String, dynamic> timeDiffData,
  //   Map<String, dynamic> breaks,
  //   double numberOfHours,
  //   Map<String, dynamic> givenOtAndDt,
  // ) {
  //   final newterm = {
  //     "halfDayHours": isHalfDay ? 0 : terms?.halfDayHours,
  //     "fullDayHours": isHalfDay ? terms?.halfDayHours : terms?.fullDayHours,
  //     "overTimeHours": terms?.overTimeHours,
  //   };

  //   final tD = timeDiffData['timeDiff'] as double?;
  //   final afterFullTime = timeDiffData['afterFullTime'] as bool;
  //   final overT = timeDiffData['overtime'] as double;

  //   final gOt = givenOtAndDt['givenOt'];
  //   final gDt = givenOtAndDt['givenDt'];
  //   final givenOtStr = gOt?.toString() ?? '';
  //   final givenDtStr = gDt?.toString() ?? '';
  //   final givenOt = double.tryParse(givenOtStr) ?? 0.0;
  //   final givenDt = double.tryParse(givenDtStr) ?? 0.0;

  //   final gOtProvided = givenOtStr.isNotEmpty;
  //   final gDtProvided = givenDtStr.isNotEmpty;
  //   final neitherProvided = !gOtProvided && !gDtProvided;

  //   double timeDiff = double.parse(
  //       ((tD != null && tD > 0) ? tD.toString() : numberOfHours.toString()));

  //   final halfDay = double.parse(terms.halfDayHours.toString());
  //   final fullDay = double.parse(terms.fullDayHours.toString());
  //   final overTime = double.parse(terms.overTimeHours.toString());

  //   final firstBreak =
  //       double.tryParse(breaks['firstBreak']?.toString() ?? '') ?? 0.0;
  //   final secondBreak =
  //       double.tryParse(breaks['secondBreak']?.toString() ?? '') ?? 0.0;

  //   double otHours = 0.0;
  //   double dtHours = 0.0;
  //   double ftHours = 0.0;

  //   if (neitherProvided) {
  //     if (afterFullTime) {
  //       if (firstBreak > 0) timeDiff -= firstBreak;
  //       if (secondBreak > 0) timeDiff -= secondBreak;

  //       if (timeDiff == 0) timeDiff = fullDay;
  //       if (halfDay == 0 && fullDay == 0 && overTime == 0) {
  //         return _zeroEstimate();
  //       }

  //       double estimate;
  //       if (timeDiff <= halfDay) {
  //         estimate = appliedRate * halfDay;
  //         ftHours = halfDay;
  //       } else if (timeDiff <= fullDay) {
  //         estimate = appliedRate * fullDay;
  //         ftHours = fullDay;
  //       } else if (timeDiff <= fullDay + overTime) {
  //         otHours = timeDiff - fullDay;
  //         estimate = appliedRate * fullDay + otHours * (appliedRate * 1.5);
  //         ftHours = fullDay;
  //       } else {
  //         otHours = overTime;
  //         dtHours = timeDiff - fullDay - overTime;
  //         ftHours = fullDay;
  //         estimate = appliedRate * fullDay +
  //             otHours * appliedRate * 1.5 +
  //             dtHours * appliedRate * 2;
  //       }

  //       return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours);
  //     } else {
  //       if (firstBreak > 0) timeDiff -= firstBreak;
  //       if (secondBreak > 0) timeDiff -= secondBreak;

  //       final overTimePay = overT * appliedRate * 1.5;
  //       if (timeDiff == 0) timeDiff = fullDay;
  //       if (halfDay == 0 && fullDay == 0 && overTime == 0) {
  //         return _zeroEstimate();
  //       }

  //       double estimate;
  //       if (timeDiff <= halfDay) {
  //         otHours = overT;
  //         ftHours = halfDay - overT;
  //         estimate = appliedRate * (halfDay - overT) + overTimePay;
  //       } else if (timeDiff <= fullDay) {
  //         otHours = overT;
  //         ftHours = fullDay - overT;
  //         estimate = appliedRate * (fullDay - overT) + overTimePay;
  //       } else if (timeDiff <= fullDay + overTime) {
  //         otHours = overT + (timeDiff - fullDay);
  //         ftHours = fullDay - overT;
  //         estimate = appliedRate * (fullDay - overT) +
  //             (timeDiff - fullDay) * appliedRate * 1.5 +
  //             overTimePay;
  //       } else {
  //         otHours = overTime + overT;
  //         dtHours = timeDiff - fullDay - overTime;
  //         ftHours = fullDay - overT;
  //         estimate = appliedRate * (fullDay - overT) +
  //             overTime * appliedRate * 1.5 +
  //             dtHours * appliedRate * 2 +
  //             overTimePay;
  //       }

  //       return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours);
  //     }
  //   } else {
  //     if (firstBreak > 0) timeDiff -= firstBreak;
  //     if (secondBreak > 0) timeDiff -= secondBreak;

  //     double fixedFt = 0.0;
  //     if ((gDtProvided && gOtProvided)) {
  //       if (timeDiff <= fullDay && timeDiff > halfDay) {
  //         fixedFt = fullDay;
  //       } else if (timeDiff <= terms.halfDayHours.toDouble() && timeDiff > 0) {
  //         fixedFt = halfDay;
  //       }
  //     }
  //     if (gOtProvided && gDtProvided) {
  //       otHours = givenOt;
  //       dtHours = givenDt;
  //       ftHours =
  //           math.max(math.max(timeDiff - givenOt - givenDt, fixedFt), 0.0);
  //       final estimate = ftHours * appliedRate +
  //           otHours * appliedRate * 1.5 +
  //           dtHours * appliedRate * 2;
  //       return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours);
  //     } else if (gOtProvided) {
  //       otHours = givenOt;
  //       if (timeDiff <= fullDay) {
  //         ftHours = timeDiff - otHours;
  //       } else {
  //         dtHours =
  //             math.max(math.max(timeDiff - fullDay - otHours, fixedFt), 0.0);
  //         ftHours = timeDiff - dtHours - otHours;
  //       }
  //       final estimate = ftHours * appliedRate +
  //           otHours * appliedRate * 1.5 +
  //           dtHours * appliedRate * 2;
  //       return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours);
  //     } else if (gDtProvided) {
  //       dtHours = givenDt;
  //       if (timeDiff <= fullDay) {
  //         ftHours = timeDiff - dtHours;
  //       } else {
  //         otHours =
  //             math.max(math.max(timeDiff - fullDay - dtHours, fixedFt), 0.0);
  //         ftHours = timeDiff - otHours - dtHours;
  //       }
  //       final estimate = ftHours * appliedRate +
  //           otHours * appliedRate * 1.5 +
  //           dtHours * appliedRate * 2;
  //       return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours);
  //     }
  //   }

  //   return _zeroEstimate();
  // }

  static Map<String, dynamic> calcEstimateForPO(
    dynamic terms,
    double appliedRate,
    bool isHalfDay,
    Map<String, dynamic> timeDiffData,
    Map<String, dynamic> breaks,
    double numberOfHours,
    Map<String, dynamic> givenOtAndDt,
  ) {
    final newterm = {
      "halfDayHours": isHalfDay ? 0 : terms?.halfDayHours,
      "fullDayHours": isHalfDay ? terms?.halfDayHours : terms?.fullDayHours,
      "overTimeHours": terms?.overTimeHours,
    };

    final tD = timeDiffData['timeDiff'] as double?;
    final afterFullTime = timeDiffData['afterFullTime'] as bool;
    final overT = timeDiffData['overtime'] as double;
    final startTime = timeDiffData['startTime'] as DateTime?;
    final endTime = timeDiffData['endTime'] as DateTime?;

    final gOt = givenOtAndDt['givenOt'];
    final gDt = givenOtAndDt['givenDt'];
    final givenOtStr = gOt?.toString() ?? '';
    final givenDtStr = gDt?.toString() ?? '';
    final givenOt = double.tryParse(givenOtStr) ?? 0.0;
    final givenDt = double.tryParse(givenDtStr) ?? 0.0;

    final gOtProvided = givenOtStr.isNotEmpty;
    final gDtProvided = givenDtStr.isNotEmpty;
    final neitherProvided = !gOtProvided && !gDtProvided;

    double timeDiff = double.parse(
        ((tD != null && tD > 0) ? tD.toString() : numberOfHours.toString()));

    final halfDay = double.parse(terms.halfDayHours.toString());
    final fullDay = double.parse(terms.fullDayHours.toString());
    final overTime = double.parse(terms.overTimeHours.toString());

    final firstBreak =
        double.tryParse(breaks['firstBreak']?.toString() ?? '') ?? 0.0;
    final secondBreak =
        double.tryParse(breaks['secondBreak']?.toString() ?? '') ?? 0.0;

    double otHours = 0.0;
    double dtHours = 0.0;
    double ftHours = 0.0;
    double midNightOt = 0.0;

    // Calculate midnight overtime (12 AM to 6 AM)
    if (startTime != null && endTime != null) {
      midNightOt = _calculateMidnightOt(startTime, endTime);
    }

    if (neitherProvided) {
      if (afterFullTime) {
        if (firstBreak > 0) timeDiff -= firstBreak;
        if (secondBreak > 0) timeDiff -= secondBreak;

        if (timeDiff == 0) timeDiff = fullDay;
        if (halfDay == 0 && fullDay == 0 && overTime == 0) {
          return _zeroEstimate();
        }

        double estimate;
        if (timeDiff <= halfDay) {
          estimate = appliedRate * halfDay;
          ftHours = halfDay;
        } else if (timeDiff <= fullDay) {
          estimate = appliedRate * fullDay;
          ftHours = fullDay;
        } else if (timeDiff <= fullDay + overTime) {
          otHours = timeDiff - fullDay;
          estimate = appliedRate * fullDay + otHours * (appliedRate * 1.5);
          ftHours = fullDay;
        } else {
          otHours = overTime;
          dtHours = timeDiff - fullDay - overTime;
          ftHours = fullDay;
          estimate = appliedRate * fullDay +
              otHours * appliedRate * 1.5 +
              dtHours * appliedRate * 2;
        }

        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            midNightOt: midNightOt);
      } else {
        if (firstBreak > 0) timeDiff -= firstBreak;
        if (secondBreak > 0) timeDiff -= secondBreak;

        final overTimePay = overT * appliedRate * 1.5;
        if (timeDiff == 0) timeDiff = fullDay;
        if (halfDay == 0 && fullDay == 0 && overTime == 0) {
          return _zeroEstimate();
        }

        double estimate;
        if (timeDiff <= halfDay) {
          otHours = overT;
          ftHours = halfDay - overT;
          estimate = appliedRate * (halfDay - overT) + overTimePay;
        } else if (timeDiff <= fullDay) {
          otHours = overT;
          ftHours = fullDay - overT;
          estimate = appliedRate * (fullDay - overT) + overTimePay;
        } else if (timeDiff <= fullDay + overTime) {
          otHours = overT + (timeDiff - fullDay);
          ftHours = fullDay - overT;
          estimate = appliedRate * (fullDay - overT) +
              (timeDiff - fullDay) * appliedRate * 1.5 +
              overTimePay;
        } else {
          otHours = overTime + overT;
          dtHours = timeDiff - fullDay - overTime;
          ftHours = fullDay - overT;
          estimate = appliedRate * (fullDay - overT) +
              overTime * appliedRate * 1.5 +
              dtHours * appliedRate * 2 +
              overTimePay;
        }

        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            midNightOt: midNightOt);
      }
    } else {
      if (firstBreak > 0) timeDiff -= firstBreak;
      if (secondBreak > 0) timeDiff -= secondBreak;

      double fixedFt = 0.0;
      if ((gDtProvided && gOtProvided)) {
        if (timeDiff <= fullDay && timeDiff > halfDay) {
          fixedFt = fullDay;
        } else if (timeDiff <= terms.halfDayHours.toDouble() && timeDiff > 0) {
          fixedFt = halfDay;
        }
      }
      if (gOtProvided && gDtProvided) {
        otHours = givenOt;
        dtHours = givenDt;
        ftHours =
            math.max(math.max(timeDiff - givenOt - givenDt, fixedFt), 0.0);
        final estimate = ftHours * appliedRate +
            otHours * appliedRate * 1.5 +
            dtHours * appliedRate * 2;
        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            midNightOt: midNightOt);
      } else if (gOtProvided) {
        otHours = givenOt;
        if (timeDiff <= fullDay) {
          ftHours = timeDiff - otHours;
        } else {
          dtHours =
              math.max(math.max(timeDiff - fullDay - otHours, fixedFt), 0.0);
          ftHours = timeDiff - dtHours - otHours;
        }
        final estimate = ftHours * appliedRate +
            otHours * appliedRate * 1.5 +
            dtHours * appliedRate * 2;
        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            midNightOt: midNightOt);
      } else if (gDtProvided) {
        dtHours = givenDt;
        if (timeDiff <= fullDay) {
          ftHours = timeDiff - dtHours;
        } else {
          otHours =
              math.max(math.max(timeDiff - fullDay - dtHours, fixedFt), 0.0);
          ftHours = timeDiff - otHours - dtHours;
        }
        final estimate = ftHours * appliedRate +
            otHours * appliedRate * 1.5 +
            dtHours * appliedRate * 2;
        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            midNightOt: midNightOt);
      }
    }

    return _zeroEstimate();
  }

  static double _calculateMidnightOt(DateTime startTime, DateTime endTime) {
    // Define the midnight overtime window (12 AM to 6 AM)
    DateTime midnightStart =
        DateTime(startTime.year, startTime.month, startTime.day, 0, 0);
    DateTime midnightEnd =
        DateTime(startTime.year, startTime.month, startTime.day, 6, 0);

    // Handle shifts that cross midnight
    if (endTime.isBefore(startTime)) {
      midnightEnd = midnightEnd.add(Duration(days: 1));
    }

    // Calculate overlap with midnight overtime window
    DateTime shiftStart =
        startTime.isAfter(midnightStart) ? startTime : midnightStart;
    DateTime shiftEnd = endTime.isBefore(midnightEnd) ? endTime : midnightEnd;

    if (shiftStart.isBefore(shiftEnd)) {
      return shiftEnd.difference(shiftStart).inMinutes / 60.0;
    }
    return 0.0;
  }

  static Map<String, dynamic> calcEstimateForCaliforniaPO(
    dynamic terms,
    double appliedRate,
    bool isHalfDay,
    Map<String, dynamic> timeDiffData,
    Map<String, dynamic> breaks,
    double numberOfHours,
    Map<String, dynamic> givenOtAndDt,
  ) {
    final newterm = {
      "halfDayHours": isHalfDay ? 0 : terms?.halfDayHours,
      "fullDayHours": isHalfDay ? terms?.halfDayHours : terms?.fullDayHours,
      "overTimeHours": terms?.overTimeHours,
    };
    final fixedTerms = Terms(
      halfDayHours: 5,
      fullDayHours: 10,
      overTimeHours: 2,
    );

    final tD = timeDiffData['timeDiff'] as double?;
    final afterFullTime = timeDiffData['afterFullTime'] as bool;
    final overT = timeDiffData['overtime'] as double;
    final startTime = timeDiffData['startTime'] as DateTime?;
    final endTime = timeDiffData['endTime'] as DateTime?;

    final gOt = givenOtAndDt['givenOt'];
    final gDt = givenOtAndDt['givenDt'];
    final givenOtStr = gOt?.toString() ?? '';
    final givenDtStr = gDt?.toString() ?? '';
    final givenOt = double.tryParse(givenOtStr) ?? 0.0;
    final givenDt = double.tryParse(givenDtStr) ?? 0.0;

    final gOtProvided = givenOtStr.isNotEmpty;
    final gDtProvided = givenDtStr.isNotEmpty;
    final neitherProvided = !gOtProvided && !gDtProvided;

    double timeDiff = double.parse(
        ((tD != null && tD > 0) ? tD.toString() : numberOfHours.toString()));

    final halfDay = double.parse(terms.halfDayHours.toString());
    final fullDay = double.parse(terms.fullDayHours.toString());
    final overTime = double.parse(terms.overTimeHours.toString());

    final firstBreak =
        double.tryParse(breaks['firstBreak']?.toString() ?? '') ?? 0.0;
    final secondBreak =
        double.tryParse(breaks['secondBreak']?.toString() ?? '') ?? 0.0;

    double otHours = 0.0;
    double dtHours = 0.0;
    double ftHours = 0.0;
    double midNightOt = 0.0;

    // Calculate midnight overtime (12 AM to 6 AM)
    if (startTime != null && endTime != null) {
      midNightOt = _calculateMidnightOt(startTime, endTime);
    }

    if (neitherProvided) {
      if (afterFullTime) {
        if (firstBreak > 0) timeDiff -= firstBreak;
        if (secondBreak > 0) timeDiff -= secondBreak;

        if (timeDiff == 0) timeDiff = fullDay;
        if (halfDay == 0 && fullDay == 0 && overTime == 0) {
          return _zeroEstimate();
        }

        double estimate;
        if (timeDiff <= halfDay) {
          estimate = appliedRate * halfDay;
          ftHours = halfDay;
        } else if (timeDiff <= (fixedTerms.fullDayHours ?? 0)) {
          estimate = appliedRate * fullDay + appliedRate * 1.5 * 2;
          ftHours = fullDay;
          otHours = 2;
        } else if (timeDiff <= (fullDay) + (overTime)) {
          otHours = timeDiff - fullDay;
          estimate = appliedRate * fullDay + otHours * (appliedRate * 1.5);
          ftHours = fullDay;
        } else {
          otHours = overTime;
          dtHours = timeDiff - fullDay - overTime;
          ftHours = fullDay;
          estimate = appliedRate * fullDay +
              overTime * (appliedRate * 1.5) +
              dtHours * (appliedRate * 2);
        }

        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            midNightOt: midNightOt);
      } else {
        if (firstBreak > 0) timeDiff -= firstBreak;
        if (secondBreak > 0) timeDiff -= secondBreak;

        final overTimePay = overT * appliedRate * 1.5;
        if (timeDiff == 0) timeDiff = fullDay;
        if (halfDay == 0 && fullDay == 0 && overTime == 0) {
          return _zeroEstimate();
        }

        double estimate;
        if (timeDiff <= halfDay) {
          otHours = overT;
          ftHours = halfDay - overT;
          estimate = appliedRate * (halfDay - overT) + overTimePay;
        } else if (timeDiff <= (fixedTerms.fullDayHours ?? 0)) {
          otHours = overT + 2;
          ftHours = fullDay - overT;
          estimate = appliedRate * (fullDay - overT) +
              overTimePay +
              appliedRate * 1.5 * 2;
        } else if (timeDiff <= fullDay + overTime) {
          otHours = overT + (timeDiff - fullDay);
          ftHours = fullDay - overT;
          estimate = appliedRate * (fullDay - overT) +
              (timeDiff - fullDay) * appliedRate * 1.5 +
              overTimePay;
        } else {
          otHours = overTime + overT;
          dtHours = timeDiff - fullDay - overTime;
          ftHours = fullDay - overT;
          estimate = appliedRate * (fullDay - overT) +
              overTime * appliedRate * 1.5 +
              dtHours * appliedRate * 2 +
              overTimePay;
        }

        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            midNightOt: midNightOt);
      }
    } else {
      if (firstBreak > 0) timeDiff -= firstBreak;
      if (secondBreak > 0) timeDiff -= secondBreak;

      double fixedFt = 0.0;
      if ((gDtProvided && gOtProvided)) {
        if (timeDiff <= fullDay && timeDiff > halfDay) {
          fixedFt = fullDay;
        } else if (timeDiff <= terms.halfDayHours.toDouble() && timeDiff > 0) {
          fixedFt = halfDay;
        }
      }

      if (gOtProvided && gDtProvided) {
        otHours = givenOt;
        dtHours = givenDt;
        ftHours =
            math.max(math.max(timeDiff - givenOt - givenDt, fixedFt), 0.0);
        final estimate = ftHours * appliedRate +
            otHours * appliedRate * 1.5 +
            dtHours * appliedRate * 2;
        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            midNightOt: midNightOt);
      } else if (gOtProvided) {
        otHours = givenOt;
        if (timeDiff <= fullDay) {
          ftHours = timeDiff - otHours;
        } else {
          dtHours =
              math.max(math.max(timeDiff - fullDay - otHours, fixedFt), 0.0);
          ftHours = timeDiff - dtHours - otHours;
        }
        final estimate = ftHours * appliedRate +
            otHours * appliedRate * 1.5 +
            dtHours * appliedRate * 2;
        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            midNightOt: midNightOt);
      } else if (gDtProvided) {
        double estimate = 0.0;
        dtHours = givenDt;
        if (timeDiff <= fullDay) {
          if (timeDiff <= (fixedTerms.fullDayHours ?? 0) &&
              timeDiff > halfDay) {
            ftHours = timeDiff - dtHours;
            otHours = 2;
            estimate = ftHours * appliedRate +
                dtHours * (appliedRate * 2) +
                appliedRate * 1.5 * 2;
          } else {
            ftHours = timeDiff - dtHours;
            estimate = ftHours * appliedRate + dtHours * (appliedRate * 2);
          }
        } else {
          otHours =
              math.max(math.max(timeDiff - fullDay - dtHours, fixedFt), 0.0);
          ftHours = timeDiff - otHours - dtHours;
          estimate = ftHours * appliedRate +
              otHours * (appliedRate * 1.5) +
              dtHours * (appliedRate * 2);
        }
        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            midNightOt: midNightOt);
      }
    }

    return _zeroEstimate();
  }

  static Map<String, dynamic> calcEstimateForInvoice({
    required dynamic terms,
    required double appliedRate,
    required bool isHalfDay,
    required bool isHDOverride,
    required Map<String, dynamic> timeDiffData,
    required Map<String, dynamic> breaks,
    required double numberOfHours,
    required Map<String, dynamic> givenOtAndDt,
    bool isHourlyRate = false,
  }) {
    // Initialize terms with type safety
    final newterm = {
      "halfDayHours": isHalfDay ? 0 : (terms?.halfDayHours ?? 0),
      "fullDayHours":
          isHalfDay ? (terms?.halfDayHours ?? 0) : (terms?.fullDayHours ?? 0),
      "overTimeHours": terms?.overTimeHours ?? 0,
    };
    var exchangeTerms = Terms.fromJson(newterm, isHourlyRate);

    // Extract time difference data
    final tD = timeDiffData['timeDiff'] as double?;
    final afterFullTime = timeDiffData['afterFullTime'] as bool? ?? false;
    final overT = timeDiffData['overtime'] as double? ?? 0.0;

    // Extract given overtime and double-time
    final gOt = givenOtAndDt['givenOt'];
    final gDt = givenOtAndDt['givenDt'];
    final gMOt = givenOtAndDt['givenMOt']?.toString() ?? '';
    final givenOt = double.tryParse(gOt?.toString() ?? '') ?? 0.0;
    final givenDt = double.tryParse(gDt?.toString() ?? '') ?? 0.0;
    final givenMOt = double.tryParse(gMOt) ?? 0.0;

    final gOtProvided = gOt != null && gOt.toString().isNotEmpty;
    final gDtProvided = gDt != null && gDt.toString().isNotEmpty;
    final gMOtProvided = gMOt.isNotEmpty;
    final neitherProvided = !gOtProvided && !gDtProvided;

    // Calculate time difference
    double timeDiff = tD != null && tD > 0 ? tD : numberOfHours;

    // Adjust terms if half-day override conditions are met
    if (timeDiff > (terms?.halfDayHours ?? 0) + 1 &&
        !isHDOverride &&
        isHalfDay) {
      exchangeTerms = Terms.fromJson({
        "halfDayHours": terms?.halfDayHours ?? 0,
        "fullDayHours": terms?.fullDayHours ?? 0,
        "overTimeHours": terms?.overTimeHours ?? 0,
      }, isHourlyRate);
    }

    final halfDay = exchangeTerms.halfDayHours!.toDouble();
    final fullDay = exchangeTerms.fullDayHours!.toDouble();
    final overTime = exchangeTerms.overTimeHours!.toDouble();

    // Extract breaks
    final firstBreak =
        double.tryParse(breaks['firstBreak']?.toString() ?? '') ?? 0.0;
    final secondBreak =
        double.tryParse(breaks['secondBreak']?.toString() ?? '') ?? 0.0;

    double otHours = 0.0;
    double dtHours = 0.0;
    double ftHours = 0.0;

    // Calculate midnight overtime price
    final midnightHoursPrice = givenMOt * 0.5 * appliedRate;

    // Deduct breaks
    if (firstBreak > 0) timeDiff -= firstBreak;
    if (secondBreak > 0) timeDiff -= secondBreak;

    if (neitherProvided) {
      if (afterFullTime) {
        if (timeDiff == 0) timeDiff = fullDay;
        if (halfDay == 0 && fullDay == 0 && overTime == 0) {
          return _zeroEstimate();
        }

        double estimate;
        if (timeDiff <= halfDay) {
          if (isHourlyRate) {
            estimate = appliedRate * timeDiff;
            ftHours = timeDiff;
          } else {
            estimate = appliedRate * halfDay;
            ftHours = halfDay;
          }
        } else if (timeDiff <= fullDay) {
          if (isHourlyRate) {
            estimate = appliedRate * timeDiff;
            ftHours = timeDiff;
          } else {
            estimate = appliedRate * fullDay;
            ftHours = fullDay;
          }
        } else if (timeDiff <= fullDay + overTime) {
          otHours = timeDiff - fullDay;
          estimate = appliedRate * fullDay + otHours * (appliedRate * 1.5);
          ftHours = fullDay;
        } else {
          otHours = overTime;
          dtHours = timeDiff - fullDay - overTime;
          ftHours = fullDay;
          estimate = appliedRate * fullDay +
              otHours * appliedRate * 1.5 +
              dtHours * appliedRate * 2;
        }

        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            overT: gMOtProvided ? givenMOt : 0.0);
      } else {
        final overTimePay = overT * appliedRate * 1.5;
        if (timeDiff == 0) timeDiff = fullDay;
        if (halfDay == 0 && fullDay == 0 && overTime == 0) {
          return _zeroEstimate();
        }

        double estimate;
        if (timeDiff <= halfDay) {
          if (isHourlyRate) {
            ftHours = timeDiff - overT;
            estimate = appliedRate * (timeDiff - overT) + overTimePay;
          } else {
            ftHours = halfDay - overT;
            estimate = appliedRate * (halfDay - overT) + overTimePay;
          }
        } else if (timeDiff <= fullDay) {
          if (isHourlyRate) {
            ftHours = timeDiff - overT;
            estimate = appliedRate * (timeDiff - overT) + overTimePay;
          } else {
            ftHours = fullDay - overT;
            estimate = appliedRate * (fullDay - overT) + overTimePay;
          }
        } else if (timeDiff <= fullDay + overTime) {
          otHours = timeDiff - fullDay;
          ftHours = fullDay - overT;
          estimate = appliedRate * (fullDay - overT) +
              (timeDiff - fullDay) * appliedRate * 1.5 +
              overTimePay;
        } else {
          otHours = overTime;
          dtHours = timeDiff - fullDay - overTime;
          ftHours = fullDay - overT;
          estimate = appliedRate * (fullDay - overT) +
              overTime * appliedRate * 1.5 +
              dtHours * appliedRate * 2 +
              overTimePay;
        }

        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            overT: gMOtProvided ? givenMOt : 0.0);
      }
    } else {
      double fixedFt = 0.0;
      if (neitherProvided) {
        if (timeDiff <= fullDay && timeDiff > halfDay) {
          fixedFt = fullDay;
        } else if (timeDiff <= halfDay && timeDiff > 0) {
          fixedFt = halfDay;
        }
      }

      if (gOtProvided && gDtProvided) {
        otHours = givenOt;
        dtHours = givenDt;
        double initialFtHours = isHourlyRate
            ? math.max(timeDiff - givenOt - givenDt, 0.0)
            : math.max(timeDiff - givenOt - givenDt, fixedFt);
        if (initialFtHours <= halfDay && !isHourlyRate) {
          ftHours = halfDay;
        } else if (initialFtHours <= fullDay && !isHourlyRate) {
          ftHours = fullDay;
        } else {
          ftHours = (initialFtHours * 2).ceil() / 2; // Round up to nearest 0.5
        }
        final estimate = ftHours * appliedRate +
            otHours * appliedRate * 1.5 +
            dtHours * appliedRate * 2 +
            midnightHoursPrice;
        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            overT: givenMOt);
      } else if (gOtProvided) {
        otHours = givenOt;
        double estimate;
        if (timeDiff <= fullDay) {
          double initialFtHours = timeDiff - otHours;
          if (initialFtHours <= halfDay && !isHourlyRate) {
            ftHours = halfDay;
          } else if (initialFtHours <= fullDay && !isHourlyRate) {
            ftHours = fullDay;
          } else {
            ftHours =
                (initialFtHours * 2).ceil() / 2; // Round up to nearest 0.5
          }
          estimate = ftHours * appliedRate +
              otHours * appliedRate * 1.5 +
              midnightHoursPrice;
        } else {
          dtHours = math.max(timeDiff - fullDay - otHours, fixedFt);
          double initialFtHours = timeDiff - dtHours - otHours;
          if (initialFtHours <= halfDay && !isHourlyRate) {
            ftHours = halfDay;
          } else if (initialFtHours <= fullDay && !isHourlyRate) {
            ftHours = fullDay;
          } else {
            ftHours =
                (initialFtHours * 2).ceil() / 2; // Round up to nearest 0.5
          }
          estimate = ftHours * appliedRate +
              otHours * appliedRate * 1.5 +
              dtHours * appliedRate * 2 +
              midnightHoursPrice;
        }
        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            overT: givenMOt);
      } else if (gDtProvided) {
        dtHours = givenDt;
        double estimate;
        if (timeDiff <= fullDay) {
          double initialFtHours = timeDiff - dtHours;
          if (initialFtHours <= halfDay && !isHourlyRate) {
            ftHours = halfDay;
          } else if (initialFtHours <= fullDay && !isHourlyRate) {
            ftHours = fullDay;
          } else {
            ftHours =
                (initialFtHours * 2).ceil() / 2; // Round up to nearest 0.5
          }
          estimate = ftHours * appliedRate +
              dtHours * appliedRate * 2 +
              midnightHoursPrice;
        } else {
          otHours = math.max(timeDiff - fullDay - dtHours, fixedFt);
          double initialFtHours = timeDiff - otHours - dtHours;
          if (initialFtHours <= halfDay && !isHourlyRate) {
            ftHours = halfDay;
          } else if (initialFtHours <= fullDay && !isHourlyRate) {
            ftHours = fullDay;
          } else {
            ftHours =
                (initialFtHours * 2).ceil() / 2; // Round up to nearest 0.5
          }
          estimate = ftHours * appliedRate +
              otHours * appliedRate * 1.5 +
              dtHours * appliedRate * 2 +
              midnightHoursPrice;
        }
        return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours,
            overT: givenMOt);
      }
    }

    return _zeroEstimate();
  }

  static Map<String, dynamic> _buildEstimate(double estimate, double totalHours,
      double ftHours, double otHours, double dtHours,
      {double overT = 0.0, double midNightOt = 0.0}) {
    return {
      'estimate': estimate,
      'totalHours': totalHours,
      'ftHours': ftHours,
      'otHours': otHours,
      'dtHours': dtHours,
      'overT': overT,
      'midNightOt': midNightOt,
    };
  }

  static Map<String, dynamic> _zeroEstimate() {
    return _buildEstimate(0.0, 0.0, 0.0, 0.0, 0.0, midNightOt: 0.0);
  }
  // static Map<String, dynamic> calcEstimateForInvoice(
  //   dynamic terms,
  //   double appliedRate,
  //   bool isHalfDay,
  //   bool isHDOverride,
  //   Map<String, dynamic> timeDiffData,
  //   Map<String, dynamic> breaks,
  //   double numberOfHours,
  //   Map<String, dynamic> givenOtAndDt,
  // ) {
  //   final newterm = {
  //     "halfDayHours": isHalfDay ? 0 : terms?.halfDayHours,
  //     "fullDayHours": isHalfDay ? terms?.halfDayHours : terms?.fullDayHours,
  //     "overTimeHours": terms?.overTimeHours,
  //   };
  //   var exchangeTerms = Terms.fromJson(newterm, false);

  //   final tD = timeDiffData['timeDiff'] as double?;
  //   final afterFullTime = timeDiffData['afterFullTime'] as bool;
  //   final overT = timeDiffData['overtime'] as double;

  //   final gOt = givenOtAndDt['givenOt'];
  //   final gDt = givenOtAndDt['givenDt'];
  //   final givenOtStr = gOt?.toString() ?? '';
  //   final givenDtStr = gDt?.toString() ?? '';
  //   final givenOt = double.tryParse(givenOtStr) ?? 0.0;
  //   final givenDt = double.tryParse(givenDtStr) ?? 0.0;

  //   final gOtProvided = givenOtStr.isNotEmpty;
  //   final gDtProvided = givenDtStr.isNotEmpty;
  //   final neitherProvided = !gOtProvided && !gDtProvided;

  //   double timeDiff = double.parse(
  //       ((tD != null && tD > 0) ? tD.toString() : numberOfHours.toString()));

  //   if (timeDiff > terms?.halfDayHours + 1 && !isHDOverride && isHalfDay) {
  //     exchangeTerms = terms;
  //   }

  //   final halfDay = double.parse(exchangeTerms.halfDayHours.toString());
  //   final fullDay = double.parse(exchangeTerms.fullDayHours.toString());
  //   final overTime = double.parse(exchangeTerms.overTimeHours.toString());

  //   final firstBreak =
  //       double.tryParse(breaks['firstBreak']?.toString() ?? '') ?? 0.0;
  //   final secondBreak =
  //       double.tryParse(breaks['secondBreak']?.toString() ?? '') ?? 0.0;

  //   double otHours = 0.0;
  //   double dtHours = 0.0;
  //   double ftHours = 0.0;

  //   if (neitherProvided) {
  //     if (afterFullTime) {
  //       if (firstBreak > 0) timeDiff -= firstBreak;
  //       if (secondBreak > 0) timeDiff -= secondBreak;

  //       if (timeDiff == 0) timeDiff = fullDay;
  //       if (halfDay == 0 && fullDay == 0 && overTime == 0) {
  //         return _zeroEstimate();
  //       }

  //       double estimate;
  //       if (timeDiff <= halfDay) {
  //         estimate = appliedRate * halfDay;
  //         ftHours = halfDay;
  //       } else if (timeDiff <= fullDay) {
  //         estimate = appliedRate * fullDay;
  //         ftHours = fullDay;
  //       } else if (timeDiff <= fullDay + overTime) {
  //         otHours = timeDiff - fullDay;
  //         estimate = appliedRate * fullDay + otHours * (appliedRate * 1.5);
  //         ftHours = fullDay;
  //       } else {
  //         otHours = overTime;
  //         dtHours = timeDiff - fullDay - overTime;
  //         ftHours = fullDay;
  //         estimate = appliedRate * fullDay +
  //             otHours * appliedRate * 1.5 +
  //             dtHours * appliedRate * 2;
  //       }

  //       return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours);
  //     } else {
  //       if (firstBreak > 0) timeDiff -= firstBreak;
  //       if (secondBreak > 0) timeDiff -= secondBreak;

  //       final overTimePay = overT * appliedRate * 1.5;
  //       if (timeDiff == 0) timeDiff = fullDay;
  //       if (halfDay == 0 && fullDay == 0 && overTime == 0) {
  //         return _zeroEstimate();
  //       }

  //       double estimate;
  //       if (timeDiff <= halfDay) {
  //         otHours = overT;
  //         ftHours = halfDay - overT;
  //         estimate = appliedRate * (halfDay - overT) + overTimePay;
  //       } else if (timeDiff <= fullDay) {
  //         otHours = overT;
  //         ftHours = fullDay - overT;
  //         estimate = appliedRate * (fullDay - overT) + overTimePay;
  //       } else if (timeDiff <= fullDay + overTime) {
  //         otHours = overT + (timeDiff - fullDay);
  //         ftHours = fullDay - overT;
  //         estimate = appliedRate * (fullDay - overT) +
  //             (timeDiff - fullDay) * appliedRate * 1.5 +
  //             overTimePay;
  //       } else {
  //         otHours = overTime + overT;
  //         dtHours = timeDiff - fullDay - overTime;
  //         ftHours = fullDay - overT;
  //         estimate = appliedRate * (fullDay - overT) +
  //             overTime * appliedRate * 1.5 +
  //             dtHours * appliedRate * 2 +
  //             overTimePay;
  //       }

  //       return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours);
  //     }
  //   } else {
  //     if (firstBreak > 0) timeDiff -= firstBreak;
  //     if (secondBreak > 0) timeDiff -= secondBreak;

  //     double fixedFt = 0.0;
  //     if ((gDtProvided && gOtProvided)) {
  //       if (timeDiff <= fullDay && timeDiff > halfDay) {
  //         fixedFt = fullDay;
  //       } else if (timeDiff <= terms.halfDayHours.toDouble() && timeDiff > 0) {
  //         fixedFt = halfDay;
  //       }
  //     }

  //     if (gOtProvided && gDtProvided) {
  //       otHours = givenOt;
  //       dtHours = givenDt;
  //       ftHours =
  //           math.max(math.max(timeDiff - givenOt - givenDt, fixedFt), 0.0);
  //       final estimate = ftHours * appliedRate +
  //           otHours * appliedRate * 1.5 +
  //           dtHours * appliedRate * 2;
  //       return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours);
  //     } else if (gOtProvided) {
  //       otHours = givenOt;
  //       if (timeDiff <= fullDay) {
  //         ftHours = timeDiff - otHours;
  //       } else {
  //         dtHours =
  //             math.max(math.max(timeDiff - fullDay - otHours, fixedFt), 0.0);
  //         ftHours = timeDiff - dtHours - otHours;
  //       }
  //       final estimate = ftHours * appliedRate +
  //           otHours * appliedRate * 1.5 +
  //           dtHours * appliedRate * 2;
  //       return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours);
  //     } else if (gDtProvided) {
  //       dtHours = givenDt;
  //       if (timeDiff <= fullDay) {
  //         ftHours = timeDiff - dtHours;
  //       } else {
  //         otHours =
  //             math.max(math.max(timeDiff - fullDay - dtHours, fixedFt), 0.0);
  //         ftHours = timeDiff - otHours - dtHours;
  //       }
  //       final estimate = ftHours * appliedRate +
  //           otHours * appliedRate * 1.5 +
  //           dtHours * appliedRate * 2;
  //       return _buildEstimate(estimate, timeDiff, ftHours, otHours, dtHours);
  //     }
  //   }

  //   return _zeroEstimate();
  // }

  // static Map<String, dynamic> _buildEstimate(
  //   double estimate,
  //   double totalHours,
  //   double ftHours,
  //   double otHours,
  //   double dtHours,
  // ) {
  //   return {
  //     'estimate': estimate,
  //     'totalHours': totalHours,
  //     'ftHours': ftHours,
  //     'otHours': otHours,
  //     'dtHours': dtHours,
  //   };
  // }

  // static Map<String, dynamic> _zeroEstimate() {
  //   return _buildEstimate(0.0, 0.0, 0.0, 0.0, 0.0);
  // }
}
