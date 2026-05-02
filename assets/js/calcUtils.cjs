var __create = Object.create;
var __defProp = Object.defineProperty;
var __getOwnPropDesc = Object.getOwnPropertyDescriptor;
var __getOwnPropNames = Object.getOwnPropertyNames;
var __getProtoOf = Object.getPrototypeOf;
var __hasOwnProp = Object.prototype.hasOwnProperty;
var __export = (target, all) => {
  for (var name in all)
    __defProp(target, name, { get: all[name], enumerable: true });
};
var __copyProps = (to, from, except, desc) => {
  if (from && typeof from === "object" || typeof from === "function") {
    for (let key of __getOwnPropNames(from))
      if (!__hasOwnProp.call(to, key) && key !== except)
        __defProp(to, key, { get: () => from[key], enumerable: !(desc = __getOwnPropDesc(from, key)) || desc.enumerable });
  }
  return to;
};
var __toESM = (mod, isNodeMode, target) => (target = mod != null ? __create(__getProtoOf(mod)) : {}, __copyProps(
  // If the importer is in node compatibility mode or this is not an ESM
  // file that has been converted to a CommonJS file using a Babel-
  // compatible transform (i.e. "__esModule" has not been set), then set
  // "default" to the CommonJS "module.exports" for node compatibility.
  isNodeMode || !mod || !mod.__esModule ? __defProp(target, "default", { value: mod, enumerable: true }) : target,
  mod
));
var __toCommonJS = (mod) => __copyProps(__defProp({}, "__esModule", { value: true }), mod);

// src/appCalcutions/calcUtils.js
var calcUtils_exports = {};
__export(calcUtils_exports, {
  convertTime: () => convertTime,
  formatNumber: () => formatNumber,
  getBreaks: () => getBreaks,
  getBreaksEstimate: () => getBreaksEstimate,
  getCaliforniaContractorRate: () => getCaliforniaContractorRate,
  getFullTimeEstimate: () => getFullTimeEstimate2,
  getOverTimeEstimate: () => getOverTimeEstimate2,
  getStartAndEndTime: () => getStartAndEndTime,
  getTimeDiff: () => getTimeDiff,
  getTravelDaysPay: () => getTravelDaysPay,
  handleMobileChange: () => handleMobileChange,
  isClientAndConPosTermsDiffrent: () => isClientAndConPosTermsDiffrent,
  isContractorDiffForPO: () => isContractorDiffForPO,
  isContractorFieldsAvailable: () => isContractorFieldsAvailable,
  isThirdPartyContractor: () => isThirdPartyContractor,
  isTimeTBD: () => isTimeTBD2,
  phoneNumberFormat: () => phoneNumberFormat,
  roundOffValue: () => roundOffValue,
  roundToNearestHalf: () => roundToNearestHalf
});
module.exports = __toCommonJS(calcUtils_exports);

// src/utils/methods/dateAndTimeMethods.js
var import_luxon2 = require("luxon");

// src/utils/methods/formatters.js
var import_lodash2 = require("lodash");

// src/utils/methods/calculations.js
var import_lodash = require("lodash");

// src/utils/methods/timeDiff.js
var import_dayjs = __toESM(require("dayjs"), 1);

// src/utils/methods/calculations.js
var import_luxon = require("luxon");

// src/staticData/userRoles.js
var USER_ROLES = {
  CLIENT: "client",
  COORDINATOR: "coordinator",
  CONTRACTOR: "contractor",
  ADMIN: "admin",
  SUPERADMIN: "superAdmin",
  FREELANCE_EC: "FreelanceEC"
};

// src/utils/constants/configs.js
var MESSAGE_STATUS_CONFIG = {
  view_own_status: {
    [USER_ROLES.SUPERADMIN]: true,
    [USER_ROLES.ADMIN]: true,
    [USER_ROLES.CLIENT]: true,
    [USER_ROLES.COORDINATOR]: true,
    [USER_ROLES.FREELANCE_EC]: true
  },
  view_other_status: {
    [USER_ROLES.SUPERADMIN]: true,
    [USER_ROLES.ADMIN]: true,
    [USER_ROLES.CLIENT]: false,
    [USER_ROLES.COORDINATOR]: false,
    [USER_ROLES.FREELANCE_EC]: false
  },
  view_last_seen: {
    [USER_ROLES.SUPERADMIN]: true,
    [USER_ROLES.ADMIN]: true,
    [USER_ROLES.CLIENT]: false,
    [USER_ROLES.COORDINATOR]: false,
    [USER_ROLES.FREELANCE_EC]: false
  }
};

// src/utils/methods/dateAndTimeMethods.js
var import_dayjs2 = __toESM(require("dayjs"), 1);
var formatAMPM = (date) => {
  var _a, _b, _c;
  let hours;
  let minutes;
  if (typeof date === "string") {
    const dateStr = date;
    const splittedDate = (_a = dateStr == null ? void 0 : dateStr.split("T")) == null ? void 0 : _a[1];
    hours = (_b = splittedDate == null ? void 0 : splittedDate.split(":")) == null ? void 0 : _b[0];
    minutes = (_c = splittedDate == null ? void 0 : splittedDate.split(":")) == null ? void 0 : _c[1];
  } else {
    hours = date.getHours();
    minutes = date.getMinutes();
    minutes = minutes < 10 ? "0" + minutes : minutes;
  }
  let ampm = hours >= 12 ? "pm" : "am";
  hours = hours % 12;
  hours = hours ? hours : 12;
  let strTime = hours + ":" + minutes + " " + ampm;
  return strTime;
};
var convertFromUTCToGivenTimezone = ({ dateStr, timezone: timezone2 }) => {
  var _a, _b, _c;
  let returnVal = "";
  const utcDateTime = import_luxon2.DateTime.fromISO(dateStr, { zone: "UTC" });
  const localDateTime = utcDateTime.setZone(timezone2);
  const splittedDate = (_a = localDateTime == null ? void 0 : localDateTime.toISO()) == null ? void 0 : _a.split("T");
  const time = (_c = (_b = splittedDate == null ? void 0 : splittedDate[1]) == null ? void 0 : _b.split("-")) == null ? void 0 : _c[0];
  returnVal = (splittedDate == null ? void 0 : splittedDate[0]) + "T" + time;
  return returnVal;
};

// src/appCalcutions/calcConstants.js
var TRAVEL_DAYS = {
  TRAVEL_DAY_TYPE: {
    PROCEEDING_POSITION: "proceedingPosition",
    FOLLOWING_POSITION: "followingPosition",
    BOTH: "both"
  },
  NUMBER_OF_DAYS: {
    ONE: "1",
    TWO: "2",
    THREE: "3"
  },
  RATE_TYPE: {
    FULL_DAY: "fullDay",
    HALF_DAY: "halfDay",
    CUSTOM_AMOUNT: "custom"
  },
  CUSTOM_AMOUNT_TYPE: {
    PER_DAY: "perDay",
    LUMP_SUM: "lumpSum"
  },
  CHARGES_APPLIED_TO: {
    CONTRACTOR_ONLY: "contractor",
    CUSTOMER_ONLY: "customer",
    BOTH: "both"
  }
};

// src/appCalcutions/calcTime.js
var import_dayjs3 = __toESM(require("dayjs"), 1);
var import_luxon3 = require("luxon");
var import_utc = __toESM(require("dayjs/plugin/utc"), 1);
var import_timezone = __toESM(require("dayjs/plugin/timezone"), 1);
import_dayjs3.default.extend(import_utc.default);
import_dayjs3.default.extend(import_timezone.default);
function getUTCTimeDifferenceWithDate2(utcDate1, utcDate2) {
  try {
    const date1 = Date.parse(utcDate1);
    const date2 = Date.parse(utcDate2);
    if (isNaN(date1) || isNaN(date2)) {
      throw new Error("Invalid date format");
    }
    let difference = date2 - date1;
    const dayInMilliseconds = 24 * 60 * 60 * 1e3;
    if (difference < 0) {
      difference += dayInMilliseconds;
    }
    const absoluteDifference = Math.abs(difference);
    const hoursDifference = absoluteDifference / (1e3 * 60 * 60);
    return hoursDifference.toFixed(2);
  } catch (error) {
    return null;
  }
}

// src/appCalcutions/calcUtils.js
var import_luxon4 = require("luxon");
function getBreaks(pos, discardSecondBreak = false, isContractor = false) {
  var _a;
  if (((_a = pos == null ? void 0 : pos.selectOption) == null ? void 0 : _a.toLowerCase()) !== "1 hour walk away") return null;
  const hasActualData = isContractor ? !(pos == null ? void 0 : pos.contractorActualStart) && !(pos == null ? void 0 : pos.contractorActualEnd) : !(pos == null ? void 0 : pos.actualStart) && !(pos == null ? void 0 : pos.actualEnd);
  if (isTimeTBD2(pos == null ? void 0 : pos.timeIn) && isTimeTBD2(pos == null ? void 0 : pos.timeOut) && hasActualData) {
    if ((pos == null ? void 0 : pos.numberOfHours) > 5) {
      return {
        firstBreak: 1,
        secondBreak: 0
      };
    }
  }
  if (isContractor) {
    return {
      firstBreak: (pos == null ? void 0 : pos.contractorFirstBreak) && (pos == null ? void 0 : pos.contractorAfterFirstBreakIn) ? getUTCTimeDifferenceWithDate2(
        pos == null ? void 0 : pos.contractorFirstBreak,
        pos == null ? void 0 : pos.contractorAfterFirstBreakIn
      ) : 0,
      secondBreak: discardSecondBreak ? 0 : (pos == null ? void 0 : pos.contractorSecondBreak) && (pos == null ? void 0 : pos.contractorAfterSecondBreakIn) ? getUTCTimeDifferenceWithDate2(
        pos == null ? void 0 : pos.contractorSecondBreak,
        pos == null ? void 0 : pos.contractorAfterSecondBreakIn
      ) : 0
    };
  }
  return {
    firstBreak: (pos == null ? void 0 : pos.firstBreak) && (pos == null ? void 0 : pos.afterFirstBreakIn) ? getUTCTimeDifferenceWithDate2(pos == null ? void 0 : pos.firstBreak, pos == null ? void 0 : pos.afterFirstBreakIn) : 0,
    secondBreak: discardSecondBreak ? 0 : (pos == null ? void 0 : pos.secondBreak) && (pos == null ? void 0 : pos.afterSecondBreakIn) ? getUTCTimeDifferenceWithDate2(
      pos == null ? void 0 : pos.secondBreak,
      pos == null ? void 0 : pos.afterSecondBreakIn
    ) : 0
  };
}
function getBreaksEstimate(pos, discardSecondBreak = false) {
  var _a;
  if (((_a = pos == null ? void 0 : pos.selectOption) == null ? void 0 : _a.toLowerCase()) !== "1 hour walk away") return null;
  if (isTimeTBD2(pos == null ? void 0 : pos.timeIn) && isTimeTBD2(pos == null ? void 0 : pos.timeOut)) {
    if ((pos == null ? void 0 : pos.numberOfHours) > 5) {
      return {
        firstBreak: 1,
        secondBreak: 0
      };
    }
  }
  return {
    firstBreak: (pos == null ? void 0 : pos.firstBreak) && (pos == null ? void 0 : pos.afterFirstBreakIn) ? getUTCTimeDifferenceWithDate2(pos == null ? void 0 : pos.firstBreak, pos == null ? void 0 : pos.afterFirstBreakIn) : 0,
    secondBreak: discardSecondBreak ? 0 : (pos == null ? void 0 : pos.secondBreak) && (pos == null ? void 0 : pos.afterSecondBreakIn) ? getUTCTimeDifferenceWithDate2(
      pos == null ? void 0 : pos.secondBreak,
      pos == null ? void 0 : pos.afterSecondBreakIn
    ) : 0
  };
}
function isTimeTBD2(str) {
  if (!str) return true;
  if ((str == null ? void 0 : str.toLowerCase()) === "tbd") return true;
  else return false;
}
var convertTime = ({ dateStr, timezone: timezone2 }) => {
  var _a, _b, _c, _d;
  let returnVal = "";
  const utcDateTime = import_luxon4.DateTime.fromISO(dateStr, { zone: "UTC" });
  const localDateTime = utcDateTime.setZone(timezone2);
  const splittedDate = (_a = localDateTime == null ? void 0 : localDateTime.toISO()) == null ? void 0 : _a.split("T");
  const time = (_c = (_b = splittedDate == null ? void 0 : splittedDate[1]) == null ? void 0 : _b.split("-")) == null ? void 0 : _c[0];
  returnVal = (splittedDate == null ? void 0 : splittedDate[0]) + "T" + ((_d = time == null ? void 0 : time.split("+")) == null ? void 0 : _d[0]) + "Z";
  return returnVal;
};
function getTimeDiff(utcDate1, utcDate2, terms) {
  try {
    if (!utcDate1 || !utcDate2 || !terms) {
      throw new Error("Missing required inputs");
    }
    const date1 = Date.parse(utcDate1);
    let date2 = Date.parse(utcDate2);
    if (isNaN(date1) || isNaN(date2)) {
      throw new Error("Invalid date format");
    }
    const dayInMilliseconds = 24 * 60 * 60 * 1e3;
    if (date2 <= date1) {
      date2 += dayInMilliseconds;
      if (date2 <= date1) {
        date2 += dayInMilliseconds;
      }
    }
    let difference = date2 - date1;
    const absoluteDifference = Math.abs(difference);
    const hoursDifference = absoluteDifference / (1e3 * 60 * 60);
    const diff = hoursDifference.toFixed(2);
    const fullDayMilliseconds = terms.fullDay * 60 * 60 * 1e3;
    let midnightMilliseconds = date1 - date1 * dayInMilliseconds;
    if (date2 - date1 >= dayInMilliseconds) {
      midnightMilliseconds = date1 - date1 % dayInMilliseconds;
    } else {
      midnightMilliseconds = date2 - date2 % dayInMilliseconds;
    }
    const midnightTo8amStart = midnightMilliseconds;
    const midnightTo8amEnd = midnightMilliseconds + 6 * 60 * 60 * 1e3;
    const fullTimeEnd = Math.min(date1 + fullDayMilliseconds, date2);
    let afterFullTime = false;
    let overtime = 0;
    const overlapStart = Math.max(midnightTo8amStart, date1);
    const overlapEnd = Math.min(midnightTo8amEnd, fullTimeEnd);
    if (overlapEnd > overlapStart) {
      overtime = (overlapEnd - overlapStart) / (1e3 * 60 * 60);
      overtime = parseFloat(overtime.toFixed(2));
    } else {
      overtime = 0;
    }
    if (overlapEnd <= overlapStart) {
      afterFullTime = true;
    }
    return { timeDiff: diff, afterFullTime, overtime };
  } catch (error) {
    return { timeDiff: 0, afterFullTime: true, overtime: 0 };
  }
}
var getOverTimeEstimate2 = ({ overTimeEstimate, overT, rate }) => {
  const midnightOTRate = overT * 0.5 * rate;
  const totalOTRate = midnightOTRate + overTimeEstimate;
  return roundToNearestHalf(totalOTRate);
};
var getFullTimeEstimate2 = ({ totalHours, rate }) => {
  return roundToNearestHalf(totalHours * rate);
};
function roundOffValue(value) {
  try {
    if (isNaN(value)) return 0;
    return parseFloat(value).toFixed(2);
  } catch (e) {
    return 0;
  }
}
function formatNumber(num) {
  return Number.isInteger(num) ? num : parseFloat(num.toFixed(2));
}
function isClientAndConPosTermsDiffrent({ pos, isCalifornia = false }) {
  var _a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k, _l;
  if (isCalifornia) return true;
  const termsForContractor = isCalifornia ? false : (_b = (_a = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _a.termsForContractor) != null ? _b : false;
  return ((_d = (_c = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _c.termsForClient) != null ? _d : false) !== termsForContractor || ((_f = (_e = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _e.clientHourlyRate) != null ? _f : false) !== ((_h = (_g = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _g.contractorHourlyRate) != null ? _h : false) || ((_j = (_i = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _i.clientHalfDayInc) != null ? _j : false) !== ((_l = (_k = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _k.contractorHalfDayInc) != null ? _l : false);
}
var isContractorFieldsAvailable = ({ pos }) => {
  [
    "contractorActualStart",
    "contractorActualEnd",
    "contractorFirstBreak",
    "contractorAfterFirstBreakIn",
    "contractorSecondBreak",
    "contractorAfterSecondBreakIn",
    "contractorOT",
    "contractorDT",
    "contractorActualMidnightOT",
    "contractorMealPenalty",
    "contractorMealPenaltyHours"
  ].some((key) => (pos == null ? void 0 : pos[key]) !== void 0 && (pos == null ? void 0 : pos[key]) !== null);
};
var isContractorDiffForPO = ({ pos, isCalifornia }) => {
  return (
    // isContractorFieldsAvailable({ pos }) ||
    isClientAndConPosTermsDiffrent({ pos, isCalifornia })
  );
};
var getCaliforniaContractorRate = (val) => {
  if (!val) return 0;
  return parseFloat(val * 10 / 11).toFixed(2);
};
function roundToNearestHalf(num) {
  return num;
}
function getTravelDaysPay({
  data,
  isClient,
  fullDay,
  halfDay,
  appliedRate
}) {
  var _a, _b;
  if (!(data == null ? void 0 : data.travelDetails) || !Array.isArray(data.travelDetails)) return 0;
  const newData = data.travelDetails.filter((d) => {
    var _a2, _b2;
    if (isClient) {
      return (d == null ? void 0 : d.chargesAppliesTo) !== ((_a2 = TRAVEL_DAYS.CHARGES_APPLIED_TO) == null ? void 0 : _a2.CONTRACTOR_ONLY);
    } else {
      return (d == null ? void 0 : d.chargesAppliesTo) !== ((_b2 = TRAVEL_DAYS.CHARGES_APPLIED_TO) == null ? void 0 : _b2.CUSTOMER_ONLY);
    }
  });
  if (!newData || newData.length === 0) return 0;
  if (((_a = newData == null ? void 0 : newData[0]) == null ? void 0 : _a.customRateType) == TRAVEL_DAYS.CUSTOM_AMOUNT_TYPE.LUMP_SUM)
    return (_b = newData == null ? void 0 : newData[0]) == null ? void 0 : _b.customRateValue;
  return roundToNearestHalf(
    (newData == null ? void 0 : newData.reduce((total, item) => {
      if (item.rate === TRAVEL_DAYS.RATE_TYPE.CUSTOM_AMOUNT) {
        return total + (item.customRateValue || 0);
      }
      if (item.rate === TRAVEL_DAYS.RATE_TYPE.FULL_DAY) {
        return total + (fullDay || 0) * appliedRate;
      }
      if (item.rate === TRAVEL_DAYS.RATE_TYPE.HALF_DAY) {
        return total + (halfDay || 0) * appliedRate;
      }
      return total;
    }, 0)) || 0
  );
}
function phoneNumberFormat(number) {
  if (!number) return "";
  if (number.match(/^\d{3}-\d{3}-\d{4}$/)) {
    return number;
  }
  const cleaned = `${number}`.replace(/\D/g, "");
  const match = cleaned.match(/^(\d{3})(\d{3})(\d{4})$/);
  if (match) {
    return `${match[1]}-${match[2]}-${match[3]}`;
  }
  return number;
}
var CONTRACTOR_TYPE_3RD_PARTY = {
  OUTSOURCED: "outSource",
  THIRD_PARTY: "thirdParty"
};
var isThirdPartyContractor = ({ row }) => {
  return (row == null ? void 0 : row.contractorType) == CONTRACTOR_TYPE_3RD_PARTY.OUTSOURCED || (row == null ? void 0 : row.contractorType) == CONTRACTOR_TYPE_3RD_PARTY.THIRD_PARTY;
};
var handleMobileChange = (e) => {
  const input = e.target.value;
  const formattedInput = input.replace(/\D/g, "").replace(/(\d{1,3})(\d{1,3})?(\d{1,4})?/, function(_, p1, p2, p3) {
    let formattedNumber = "";
    if (p1) {
      formattedNumber += p1;
    }
    if (p2) {
      formattedNumber += "-" + p2;
    }
    if (p3) {
      formattedNumber += "-" + p3;
    }
    return formattedNumber;
  });
};
var getStartAndEndTime = ({ row, timezone: timezone2, isEstimate }) => {
  const timeInField = isEstimate ? "timeIn" : "actualStart";
  const timeOutField = isEstimate ? "timeOut" : "actualEnd";
  if (isTimeTBD2((row == null ? void 0 : row[timeInField]) || (row == null ? void 0 : row.timeIn)) || isTimeTBD2((row == null ? void 0 : row[timeOutField]) || (row == null ? void 0 : row.timeOut))) {
    return `TBD (${row == null ? void 0 : row.numberOfHours} ${(row == null ? void 0 : row.numberOfHours) > 1 ? "Hours" : "Hour"})`;
  } else {
    const startTime = formatAMPM(
      convertFromUTCToGivenTimezone({
        dateStr: (row == null ? void 0 : row[timeInField]) || (row == null ? void 0 : row.timeIn),
        timezone: timezone2
      })
    );
    const endTime = formatAMPM(
      convertFromUTCToGivenTimezone({
        dateStr: (row == null ? void 0 : row[timeOutField]) || (row == null ? void 0 : row.timeOut),
        timezone: timezone2
      })
    );
    return `${startTime} - ${endTime}`;
  }
};
// Annotate the CommonJS export names for ESM import in node:
0 && (module.exports = {
  convertTime,
  formatNumber,
  getBreaks,
  getBreaksEstimate,
  getCaliforniaContractorRate,
  getFullTimeEstimate,
  getOverTimeEstimate,
  getStartAndEndTime,
  getTimeDiff,
  getTravelDaysPay,
  handleMobileChange,
  isClientAndConPosTermsDiffrent,
  isContractorDiffForPO,
  isContractorFieldsAvailable,
  isThirdPartyContractor,
  isTimeTBD,
  phoneNumberFormat,
  roundOffValue,
  roundToNearestHalf
});
//# sourceMappingURL=calcUtils.cjs.map