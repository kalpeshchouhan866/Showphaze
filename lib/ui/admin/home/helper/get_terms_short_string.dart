import 'package:showphaze/network/model/new_request_details_position_list.dart';

import 'package:showphaze/network/model/new_request_detail_model.dart';

import 'package:showphaze/utils/calculator.dart';
import 'package:showphaze/widgets/custom_widgets.dart';

class GetTermsShortString {
  bool isUndefined(dynamic value) => value == null;

  bool isTimeTBD(String? time) => time == 'TBD' || time == null || time.isEmpty;
  String getShortTermsString(
    PositionsDetails pos, {
    bool showHD = true,
    bool disableClient = false,
    bool disableContractor = false,
    required Terms eventTerms,
    String? eventTimeZone,
  }) {
    var correctEventTerms = {
      ...getObjectOfTerms(terms: eventTerms),
      'termsForClient': false,
      'termsForContractor': false,
    };

    var positionTerms = {
      'halfDayHours':
          pos.positionTerms?.halfDayHours ?? correctEventTerms['halfDayHours'],
      'fullDayHours':
          pos.positionTerms?.fullDayHours ?? correctEventTerms['fullDayHours'],
      'overTimeHours': pos.positionTerms?.overTimeHours ??
          correctEventTerms['overTimeHours'],
      'termsForClient': pos.positionTerms?.termsForClient ?? false,
      'termsForContractor': pos.positionTerms?.termsForContractor ?? false,
      'contractorHourlyRate': pos.positionTerms?.contractorHourlyRate ??
          correctEventTerms['contractorHourlyRate'],
      'clientHourlyRate': pos.positionTerms?.clientHourlyRate ??
          correctEventTerms['clientHourlyRate'],
      'contractorHalfDayInc': (pos.isHalfdayHours?.value ?? false)
          ? (pos.positionTerms?.contractorHalfDayInc ?? false)
          : false,
      'clientHalfDayInc': (pos.isHalfdayHours?.value ?? false)
          ? (pos.positionTerms?.clientHalfDayInc ?? false)
          : false,
    };

    positionTerms['termsForContractor'] =
        eventTerms.californiaContractorPO_SOW == true
            ? false
            : positionTerms['termsForContractor'];

    final termsForClient =
        !disableClient && (positionTerms['termsForClient'] as bool);
    final termsForContractor =
        !disableContractor && (positionTerms['termsForContractor'] as bool);

    List<String> keysToCompare = correctEventTerms.keys.where((key) {
      if (termsForClient || termsForContractor) return true;
      return !['halfDayHours', 'fullDayHours', 'overTimeHours'].contains(key);
    }).toList();

    bool isGlobal = keysToCompare
        .every((key) => positionTerms[key] == correctEventTerms[key]);

    double tD = 0;
    if ((positionTerms['clientHalfDayInc'] as bool ||
            positionTerms['contractorHalfDayInc'] as bool ||
            correctEventTerms['clientHalfDayInc'] as bool ||
            correctEventTerms['contractorHalfDayInc'] as bool) &&
        showHD) {
      var timeDiffResult;
      if (!isTimeTBD(pos.timeIn)) {
        timeDiffResult = Calculator.calculateTimeDiffNew(
          CustomWidgets.utcToTimezoneDateAndTime(
              pos.timeIn ?? '', eventTimeZone ?? 'UTC'),
          CustomWidgets.utcToTimezoneDateAndTime(
              pos.timeOut ?? '', eventTimeZone ?? 'UTC'),
          pos.selectOption ?? '',
          terms: eventTerms,
          isHalfday: pos.isHalfdayHours?.value ?? false,
        );
      } else {
        timeDiffResult = {'timeDiff': pos.numberOfHours?.toDouble() ?? 0.0};
      }
      tD = timeDiffResult['timeDiff'] as double? ?? 0.0;

      bool condition1 = tD > ((correctEventTerms['halfDayHours'] as num) + 1) &&
          (pos.isHalfdayHours?.value ?? false);
      bool condition2 =
          tD <= ((correctEventTerms['halfDayHours'] as num) + 1) &&
              !(pos.isHalfdayHours?.value ?? false);
      bool condition3 = positionTerms['clientHalfDayInc'] !=
              correctEventTerms['clientHalfDayInc'] ||
          positionTerms['contractorHalfDayInc'] !=
              correctEventTerms['contractorHalfDayInc'];

      if (condition1 || condition2 || condition3) {
        isGlobal = false;
      }
    }

    if (isGlobal) return "Global";

    String timeTermsPart = "";
    if (termsForClient || termsForContractor) {
      List<num> timeTerms = [
        positionTerms['halfDayHours'] as num,
        positionTerms['fullDayHours'] as num,
        positionTerms['overTimeHours'] as num,
      ].where((v) => v != null).toList();

      if (timeTerms.isNotEmpty) {
        String userLabel = (termsForClient && termsForContractor)
            ? ""
            : termsForClient
                ? " - Cl"
                : " - Ct";
        timeTermsPart = "T(${timeTerms.join(", ")})$userLabel";
      }
    }

    List<String> hrUsers = [];
    if (!disableClient &&
        (positionTerms['clientHourlyRate'] as bool) &&
        positionTerms['clientHourlyRate'] !=
            correctEventTerms['clientHourlyRate']) {
      hrUsers.add("Cl");
    }
    if (!disableContractor &&
        (positionTerms['contractorHourlyRate'] as bool) &&
        positionTerms['contractorHourlyRate'] !=
            correctEventTerms['contractorHourlyRate']) {
      hrUsers.add("Ct");
    }

    String hrPart = "";
    if (hrUsers.length == 1) {
      hrPart = "HR - ${hrUsers[0]}";
    } else if (hrUsers.length == 2) {
      hrPart = "HR";
    }

    List<String> drUsers = [];
    if (!disableClient &&
        !(positionTerms['clientHourlyRate'] as bool) &&
        (correctEventTerms['clientHourlyRate'] as bool) &&
        !isUndefined(positionTerms['clientHourlyRate'])) {
      drUsers.add("Cl");
    }
    if (!disableContractor &&
        !(positionTerms['contractorHourlyRate'] as bool) &&
        (correctEventTerms['contractorHourlyRate'] as bool) &&
        !isUndefined(positionTerms['contractorHourlyRate'])) {
      drUsers.add("Ct");
    }

    String drPart = "";
    if (drUsers.length == 1) {
      drPart = "DR - ${drUsers[0]}";
    } else if (drUsers.length == 2) {
      drPart = "DR";
    }

    String hdPart = "";
    if (showHD) {
      List<String> hdUsers = [];
      bool conditionForHDClient =
          tD > ((correctEventTerms['halfDayHours'] as num) + 1) ||
              positionTerms['clientHalfDayInc'] !=
                  correctEventTerms['clientHalfDayInc'] ||
              tD <= ((correctEventTerms['halfDayHours'] as num) + 1);
      if (!disableClient &&
          (positionTerms['clientHalfDayInc'] as bool) &&
          conditionForHDClient) {
        hdUsers.add("Cl");
      }
      bool conditionForHDContractor =
          tD > ((correctEventTerms['halfDayHours'] as num) + 1) ||
              positionTerms['contractorHalfDayInc'] !=
                  correctEventTerms['contractorHalfDayInc'] ||
              tD <= ((correctEventTerms['halfDayHours'] as num) + 1);
      if (!disableContractor &&
          (positionTerms['contractorHalfDayInc'] as bool) &&
          conditionForHDContractor) {
        hdUsers.add("Ct");
      }

      if (hdUsers.length == 1) {
        hdPart = "HD - ${hdUsers[0]}";
      } else if (hdUsers.length == 2) {
        hdPart = "HD";
      }
    }

    List<String> fdUsers = [];
    double halfDayHourForEvent = (correctEventTerms['halfDayHours'] as num) + 1;
    if (!disableClient &&
        !(positionTerms['clientHalfDayInc'] as bool) &&
        !isUndefined(positionTerms['clientHalfDayInc']) &&
        tD <= halfDayHourForEvent) {
      fdUsers.add("Cl");
    }
    if (!disableContractor &&
        !(positionTerms['contractorHalfDayInc'] as bool) &&
        !isUndefined(positionTerms['contractorHalfDayInc']) &&
        tD <= halfDayHourForEvent) {
      fdUsers.add("Ct");
    }

    String fdPart = "";
    if (showHD) {
      if (fdUsers.length == 1) {
        fdPart = "FD - ${fdUsers[0]}";
      } else if (fdUsers.length == 2) {
        fdPart = "FD";
      }
    }

    List<String> allParts = [hdPart, drPart, timeTermsPart, hrPart, fdPart]
        .where((p) => p.isNotEmpty)
        .toList();

    if (disableClient || disableContractor) {
      return allParts.isNotEmpty
          ? allParts.map((i) => i.split(" ")[0]).join(", ")
          : "Global";
    }

    return allParts.isNotEmpty ? allParts.join(", ") : "Global";
  }

  Map<String, dynamic> getObjectOfTerms({required Terms terms}) {
    return {
      'halfDayHours': terms.halfDayHours ?? 5,
      'fullDayHours': terms.fullDayHours ?? 10,
      'overTimeHours': terms.overTimeHours ?? 2,
      'contractorHourlyRate': terms.contractorHourlyRate ?? false,
      'clientHourlyRate': terms.clientHourlyRate ?? false,
      'clientHalfDayInc': terms.clientHalfDayInc ?? false,
      'contractorHalfDayInc': terms.contractorHalfDayInc ?? false,
      // 'termsForClient': terms.termsForClient ?? false,
      // 'termsForContractor': terms.termsForContractor ?? false,
    };
  }
}
