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

// src/appCalcutions/calculation.js
var calculation_exports = {};
__export(calculation_exports, {
  calcEstimate: () => calcEstimate,
  calcEstimateCalifornia: () => calcEstimateCalifornia,
  calcEstimateForCaliforniaPO: () => calcEstimateForCaliforniaPO,
  calcEstimateForInvoice: () => calcEstimateForInvoice,
  calcEstimateForPO: () => calcEstimateForPO,
  calcFullAndOtEstimate: () => calcFullAndOtEstimate,
  calculateBreakHours: () => calculateBreakHours,
  hasOtForCaliforniaEstimate: () => hasOtForCaliforniaEstimate
});
module.exports = __toCommonJS(calculation_exports);
var import_lodash3 = require("lodash");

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

// src/appCalcutions/calcUtils.js
var import_luxon4 = require("luxon");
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

// src/appCalcutions/calculation.js
var calcEstimate = ({
  terms: term,
  appliedRate,
  data,
  breaks,
  isHalfDay,
  isHourlyRate = false
}) => {
  let terms = {
    halfDay: isHalfDay ? 0 : term == null ? void 0 : term.halfDay,
    fullDay: isHalfDay ? term == null ? void 0 : term.halfDay : term == null ? void 0 : term.fullDay,
    overTime: term == null ? void 0 : term.overTime
  };
  const { start, end, timezone: timezone2, numberOfHours, travelDays, isClient } = data;
  const originalStart = convertTime({ dateStr: start, timezone: timezone2 });
  const originalEnd = convertTime({ dateStr: end, timezone: timezone2 });
  const {
    timeDiff: tD,
    afterFullTime,
    overtime: overT
  } = getTimeDiff(originalStart, originalEnd, terms);
  let timeDiff = parseFloat(tD || numberOfHours);
  if (afterFullTime) {
    const { halfDay: hD, fullDay: fD, overTime: oT } = terms;
    const halfDay = parseFloat(hD);
    const fullDay = parseFloat(fD);
    const overTime = parseFloat(oT);
    const travelAmount = getTravelDaysPay({
      data: travelDays,
      isClient,
      halfDay: data == null ? void 0 : data.halfDay,
      fullDay: data == null ? void 0 : data.fullDay,
      appliedRate
    });
    const firstBreak = parseFloat(breaks == null ? void 0 : breaks.firstBreak) || 0;
    const secondBreak = parseFloat(breaks == null ? void 0 : breaks.secondBreak) || 0;
    if (firstBreak) {
      timeDiff -= firstBreak;
    }
    if (secondBreak) {
      timeDiff -= secondBreak;
    }
    let estimate = 0;
    if (!timeDiff) {
      timeDiff = fullDay;
    }
    if (halfDay === 0 && fullDay === 0 && overTime === 0) {
      return 0;
    }
    if (timeDiff <= halfDay) {
      if (isHourlyRate) {
        estimate = appliedRate * timeDiff;
      } else {
        estimate = appliedRate * halfDay;
      }
    } else if (timeDiff <= fullDay) {
      if (isHourlyRate) {
        estimate = appliedRate * timeDiff;
      } else {
        estimate = appliedRate * fullDay;
      }
    } else if (timeDiff <= Number(fullDay) + Number(overTime)) {
      estimate = appliedRate * fullDay + (timeDiff - fullDay) * (appliedRate * 1.5);
    } else {
      estimate = appliedRate * fullDay + overTime * (appliedRate * 1.5) + (timeDiff - fullDay - overTime) * (appliedRate * 2);
    }
    return roundToNearestHalf(estimate + travelAmount) || 0;
  } else {
    const { halfDay: hD, fullDay: fD, overTime: oT } = terms;
    const halfDay = parseFloat(hD);
    const fullDay = parseFloat(fD);
    const overTime = parseFloat(oT);
    const travelAmount = getTravelDaysPay({
      data: travelDays,
      isClient,
      halfDay: data == null ? void 0 : data.halfDay,
      fullDay: data == null ? void 0 : data.fullDay,
      appliedRate
    });
    const firstBreak = parseFloat(breaks == null ? void 0 : breaks.firstBreak) || 0;
    const secondBreak = parseFloat(breaks == null ? void 0 : breaks.secondBreak) || 0;
    if (firstBreak) {
      timeDiff -= firstBreak;
    }
    if (secondBreak) {
      timeDiff -= secondBreak;
    }
    let overTimePay = overT * appliedRate * 1.5;
    let estimate = 0;
    if (!timeDiff) {
      timeDiff = fullDay;
    }
    if (halfDay === 0 && fullDay === 0 && overTime === 0) {
      return 0;
    }
    if (timeDiff <= halfDay) {
      if (isHourlyRate) {
        estimate = appliedRate * (timeDiff - overT) + overTimePay;
      } else {
        estimate = appliedRate * (halfDay - overT) + overTimePay;
      }
    } else if (timeDiff <= fullDay) {
      if (isHourlyRate) {
        estimate = appliedRate * (timeDiff - overT) + overTimePay;
      } else {
        estimate = appliedRate * (fullDay - overT) + overTimePay;
      }
    } else if (timeDiff <= Number(fullDay) + Number(overTime)) {
      estimate = appliedRate * (fullDay - overT) + (timeDiff - fullDay) * (appliedRate * 1.5) + overTimePay;
    } else {
      estimate = appliedRate * (fullDay - overT) + overTime * (appliedRate * 1.5) + (timeDiff - fullDay - overTime) * (appliedRate * 2) + overTimePay;
    }
    return roundToNearestHalf(estimate + travelAmount) || 0;
  }
};
var calcFullAndOtEstimate = ({
  terms: term,
  appliedRate,
  data,
  breaks,
  isHalfDay,
  isHourlyRate = false
}) => {
  let terms = {
    halfDay: isHalfDay ? 0 : term == null ? void 0 : term.halfDay,
    fullDay: isHalfDay ? term == null ? void 0 : term.halfDay : term == null ? void 0 : term.fullDay,
    overTime: term == null ? void 0 : term.overTime
  };
  const { start, end, timezone: timezone2, numberOfHours, travelDays, isClient } = data;
  const originalStart = convertTime({ dateStr: start, timezone: timezone2 });
  const originalEnd = convertTime({ dateStr: end, timezone: timezone2 });
  const {
    timeDiff: tD,
    afterFullTime,
    overtime: overT
  } = getTimeDiff(originalStart, originalEnd, terms);
  let timeDiff = parseFloat(tD || numberOfHours);
  const { halfDay: hD, fullDay: fD, overTime: oT } = terms;
  const halfDay = parseFloat(hD);
  const fullDay = parseFloat(fD);
  const overTime = parseFloat(oT);
  const travelAmount = getTravelDaysPay({
    data: travelDays,
    isClient,
    halfDay: data == null ? void 0 : data.halfDay,
    fullDay: data == null ? void 0 : data.fullDay,
    appliedRate
  });
  const firstBreak = parseFloat(breaks == null ? void 0 : breaks.firstBreak) || 0;
  const secondBreak = parseFloat(breaks == null ? void 0 : breaks.secondBreak) || 0;
  if (firstBreak) {
    timeDiff -= firstBreak;
  }
  if (secondBreak) {
    timeDiff -= secondBreak;
  }
  let fullTimeEstimate = 0;
  let overTimeEstimate = 0;
  if (!timeDiff) {
    timeDiff = fullDay;
  }
  if (halfDay === 0 && fullDay === 0 && overTime === 0) {
    return {
      fullTimeEstimate: roundToNearestHalf(fullTimeEstimate),
      overTimeEstimate: roundToNearestHalf(overTimeEstimate),
      travelAmount
    };
  }
  let hours = 0, otHours = 0, dtHours = 0;
  if (afterFullTime) {
    if (timeDiff <= halfDay) {
      if (isHourlyRate) {
        fullTimeEstimate = appliedRate * timeDiff;
        hours = timeDiff;
      } else {
        fullTimeEstimate = appliedRate * halfDay;
        hours = halfDay;
      }
    } else if (timeDiff <= fullDay) {
      if (isHourlyRate) {
        fullTimeEstimate = appliedRate * timeDiff;
        hours = timeDiff;
      } else {
        fullTimeEstimate = appliedRate * fullDay;
        hours = fullDay;
      }
    } else if (timeDiff <= Number(fullDay) + Number(overTime)) {
      fullTimeEstimate = appliedRate * fullDay;
      overTimeEstimate = (timeDiff - fullDay) * (appliedRate * 1.5);
      hours = fullDay;
      otHours = timeDiff - fullDay;
    } else {
      fullTimeEstimate = appliedRate * fullDay;
      overTimeEstimate = overTime * (appliedRate * 1.5) + (timeDiff - fullDay - overTime) * (appliedRate * 2);
      hours = fullDay;
      otHours = overTime;
      dtHours = timeDiff - fullDay - overTime;
    }
  } else {
    const overTimePay = 0;
    if (timeDiff <= halfDay) {
      if (isHourlyRate) {
        fullTimeEstimate = appliedRate * (timeDiff - overT);
        overTimeEstimate = overTimePay;
        hours = timeDiff - overT;
      } else {
        fullTimeEstimate = appliedRate * (halfDay - overT);
        overTimeEstimate = overTimePay;
        hours = halfDay - overT;
      }
    } else if (timeDiff <= fullDay) {
      if (isHourlyRate) {
        fullTimeEstimate = appliedRate * (timeDiff - overT);
        overTimeEstimate = overTimePay;
        hours = timeDiff - overT;
      } else {
        fullTimeEstimate = appliedRate * (fullDay - overT);
        overTimeEstimate = overTimePay;
        hours = fullDay - overT;
      }
    } else if (timeDiff <= Number(fullDay) + Number(overTime)) {
      fullTimeEstimate = appliedRate * (fullDay - overT);
      overTimeEstimate = overTimePay + (timeDiff - fullDay) * (appliedRate * 1.5);
      hours = fullDay - overT;
      otHours = timeDiff - fullDay;
    } else {
      fullTimeEstimate = appliedRate * (fullDay - overT);
      overTimeEstimate = overTimePay + overTime * (appliedRate * 1.5) + (timeDiff - fullDay - overTime) * (appliedRate * 2);
      hours = fullDay - overT;
      otHours = overTime;
      dtHours = timeDiff - fullDay - overTime;
    }
  }
  return {
    fullTimeEstimate: getFullTimeEstimate2({
      fullTimeEstimate,
      totalHours: overT + hours,
      rate: appliedRate
    }),
    overTimeEstimate: getOverTimeEstimate2({
      overTimeEstimate,
      overT,
      otHours,
      dtHours,
      rate: appliedRate
    }),
    overT,
    hours,
    otHours,
    dtHours,
    travelAmount
  };
};
function calculateBreakHours({
  timeIn,
  timeOut,
  timezone: timezone2,
  isWalkaway,
  numberOfHours
}) {
  if (!isWalkaway) {
    return 0;
  }
  if (isTimeTBD2(timeIn) || isTimeTBD2(timeOut)) {
    const noh = (0, import_lodash3.parseInt)(numberOfHours);
    if (noh > 12) {
      return 2;
    } else if (noh > 6) {
      return 1;
    }
    return 0;
  }
  const convertToTimeNumber = (timeStr) => {
    const [hours, minutes] = timeStr.split("T")[1].split(":").map(Number);
    return hours * 100 + minutes;
  };
  const getTimeDifference = (start, end) => {
    const startHours = Math.floor(start / 100) + start % 100 / 60;
    const endHours = Math.floor(end / 100) + end % 100 / 60;
    return endHours >= startHours ? endHours - startHours : 24 - startHours + endHours;
  };
  const convertedTimeIn = convertTime({ dateStr: timeIn, timezone: timezone2 });
  const convertedTimeOut = convertTime({ dateStr: timeOut, timezone: timezone2 });
  let startTime = convertToTimeNumber(convertedTimeIn);
  let endTime = convertToTimeNumber(convertedTimeOut);
  let totalHours = getTimeDifference(startTime, endTime);
  if (totalHours === 0) {
    return 0;
  }
  let adjustedHours = totalHours;
  if (startTime < 800) {
    const before8AM = getTimeDifference(startTime, Math.min(800, endTime));
    adjustedHours -= before8AM;
  }
  if (endTime < 800) {
    const after12AM = getTimeDifference(Math.max(startTime, 0), endTime);
    adjustedHours -= after12AM;
  }
  let breaks = 0;
  if (adjustedHours > 12) {
    breaks = 2;
  } else if (adjustedHours > 6) {
    breaks = 1;
  } else {
    console.log("..");
  }
  const breakDuration = 1;
  const remainingTimeAfterBreaks = adjustedHours - breaks * breakDuration;
  if (remainingTimeAfterBreaks <= 0) {
    breaks = Math.max(0, Math.floor(adjustedHours / (breakDuration + 1)));
  }
  return breaks * breakDuration;
}
var calcEstimateForPO = ({
  terms: term,
  appliedRate,
  data,
  breaks,
  givenOtAndDt,
  isHalfDay,
  isHourlyRate = false
}) => {
  const terms = {
    halfDay: isHalfDay ? 0 : term == null ? void 0 : term.halfDay,
    fullDay: isHalfDay ? term == null ? void 0 : term.halfDay : term == null ? void 0 : term.fullDay,
    overTime: term == null ? void 0 : term.overTime
  };
  const { start, end, timezone: timezone2, numberOfHours, travelDays, isClient } = data;
  const originalStart = convertTime({ dateStr: start, timezone: timezone2 });
  const originalEnd = convertTime({ dateStr: end, timezone: timezone2 });
  const {
    timeDiff: tD,
    afterFullTime,
    overtime: overT
  } = getTimeDiff(originalStart, originalEnd, terms);
  const { givenOt: gOt, givenDt: gDt, givenMOt: gMOt } = givenOtAndDt;
  const givenOt = parseFloat(gOt || 0);
  const givenDt = parseFloat(gDt || 0);
  const givenMOt = parseFloat(gMOt || 0);
  let timeDiff = parseFloat(tD || numberOfHours);
  const { halfDay: hD, fullDay: fD, overTime: oT } = terms;
  const halfDay = parseFloat(hD);
  const fullDay = parseFloat(fD);
  const overTime = parseFloat(oT);
  const travelAmount = getTravelDaysPay({
    data: travelDays,
    isClient,
    halfDay: data == null ? void 0 : data.halfDay,
    fullDay: data == null ? void 0 : data.fullDay,
    appliedRate
  });
  const firstBreak = parseFloat(breaks == null ? void 0 : breaks.firstBreak) || 0;
  const secondBreak = parseFloat(breaks == null ? void 0 : breaks.secondBreak) || 0;
  let otHours = 0;
  let dtHours = 0;
  let ftHours = 0;
  if (!(gOt || gDt || gMOt)) {
    if (afterFullTime) {
      if (firstBreak) {
        timeDiff -= firstBreak;
      }
      if (secondBreak) {
        timeDiff -= secondBreak;
      }
      let estimate = 0;
      if (!timeDiff) {
        timeDiff = fullDay;
      }
      if (halfDay === 0 && fullDay === 0 && overTime === 0) {
        return 0;
      }
      if (timeDiff <= halfDay) {
        if (isHourlyRate) {
          estimate = appliedRate * timeDiff;
        } else {
          estimate = appliedRate * halfDay;
        }
        ftHours = halfDay;
      } else if (timeDiff <= fullDay) {
        if (isHourlyRate) {
          estimate = appliedRate * timeDiff;
          ftHours = timeDiff;
        } else {
          estimate = appliedRate * fullDay;
          ftHours = fullDay;
        }
      } else if (timeDiff <= Number(fullDay) + Number(overTime)) {
        otHours = timeDiff - fullDay;
        estimate = appliedRate * fullDay + otHours * (appliedRate * 1.5);
        ftHours = fullDay;
      } else {
        otHours = overTime;
        dtHours = timeDiff - fullDay - overTime;
        ftHours = fullDay;
        estimate = appliedRate * fullDay + overTime * (appliedRate * 1.5) + dtHours * (appliedRate * 2);
      }
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        overT: 0,
        ftHours,
        otHours,
        dtHours,
        travelAmount
      };
    } else {
      if (firstBreak) {
        timeDiff -= firstBreak;
      }
      if (secondBreak) {
        timeDiff -= secondBreak;
      }
      let overTimePay = overT * appliedRate * 1.5;
      let estimate = 0;
      if (!timeDiff) {
        timeDiff = fullDay;
      }
      if (halfDay === 0 && fullDay === 0 && overTime === 0) {
        return 0;
      }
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
      } else if (timeDiff <= Number(fullDay) + Number(overTime)) {
        otHours = timeDiff - fullDay;
        ftHours = fullDay - overT;
        estimate = appliedRate * (fullDay - overT) + (timeDiff - fullDay) * (appliedRate * 1.5) + overTimePay;
      } else {
        otHours = overTime;
        dtHours = timeDiff - fullDay - overTime;
        ftHours = fullDay - overT;
        estimate = appliedRate * (fullDay - overT) + overTime * (appliedRate * 1.5) + dtHours * (appliedRate * 2) + overTimePay;
      }
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        overT,
        ftHours: ftHours + overT,
        otHours,
        dtHours,
        travelAmount
      };
    }
  } else {
    if (firstBreak) {
      timeDiff -= firstBreak;
    }
    if (secondBreak) {
      timeDiff -= secondBreak;
    }
    let fixedFt = 0;
    if (!(givenOt || givenDt)) {
      if (timeDiff <= (terms == null ? void 0 : terms.fullDay) && timeDiff > (terms == null ? void 0 : terms.halfDay)) {
        fixedFt = terms == null ? void 0 : terms.fullDay;
      } else if (timeDiff <= (terms == null ? void 0 : terms.halfDay) && timeDiff > 0) {
        fixedFt = terms == null ? void 0 : terms.halfDay;
      }
    }
    let midnightHoursPrice = givenMOt * 0.5 * appliedRate;
    if (gOt && gDt) {
      otHours = givenOt;
      dtHours = givenDt;
      let initialFtHours = 0;
      if (isHourlyRate) {
        initialFtHours = Math.max(timeDiff - givenOt - givenDt, 0);
      } else {
        initialFtHours = Math.max(timeDiff - givenOt - givenDt, 0, fixedFt);
      }
      let ftHours2;
      if (initialFtHours <= halfDay && !isHourlyRate) {
        ftHours2 = halfDay;
      } else if (initialFtHours <= fullDay && !isHourlyRate) {
        ftHours2 = fullDay;
      } else {
        ftHours2 = Math.ceil(initialFtHours * 2) / 2;
      }
      let estimate = 0;
      estimate = ftHours2 * appliedRate + otHours * (appliedRate * 1.5) + dtHours * (appliedRate * 2) + midnightHoursPrice;
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        ftHours: ftHours2,
        otHours,
        dtHours,
        overT: givenMOt,
        travelAmount
      };
    } else if (gOt && !gDt) {
      otHours = givenOt;
      let estimate = 0;
      let ftHours2 = 0;
      let initialFtHours = 0;
      if (timeDiff <= fullDay) {
        initialFtHours = timeDiff - otHours;
        if (initialFtHours <= halfDay && !isHourlyRate) {
          ftHours2 = halfDay;
        } else if (initialFtHours <= fullDay && !isHourlyRate) {
          ftHours2 = fullDay;
        } else {
          ftHours2 = Math.ceil(initialFtHours * 2) / 2;
        }
        estimate = ftHours2 * appliedRate + otHours * (appliedRate * 1.5) + midnightHoursPrice;
      } else {
        let ftHours3 = 0;
        let initialFtHours2 = 0;
        dtHours = Math.max(timeDiff - fullDay - otHours, 0, fixedFt);
        initialFtHours2 = timeDiff - dtHours - otHours;
        if (initialFtHours2 <= halfDay && !isHourlyRate) {
          ftHours3 = halfDay;
        } else if (initialFtHours2 <= fullDay && !isHourlyRate) {
          ftHours3 = fullDay;
        } else {
          ftHours3 = Math.ceil(initialFtHours2 * 2) / 2;
        }
        estimate = ftHours3 * appliedRate + otHours * (appliedRate * 1.5) + dtHours * (appliedRate * 2) + midnightHoursPrice;
      }
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        ftHours: ftHours2,
        otHours,
        dtHours,
        overT: givenMOt,
        travelAmount
      };
    } else if (gDt && !gOt) {
      let ftHours2 = 0;
      let initialFtHours = 0;
      dtHours = givenDt;
      let estimate = 0;
      if (timeDiff <= fullDay) {
        initialFtHours = timeDiff - dtHours;
        if (initialFtHours <= halfDay && !isHourlyRate) {
          ftHours2 = halfDay;
        } else if (initialFtHours <= fullDay && !isHourlyRate) {
          ftHours2 = fullDay;
        } else {
          ftHours2 = Math.ceil(initialFtHours * 2) / 2;
        }
        estimate = ftHours2 * appliedRate + dtHours * (appliedRate * 2) + midnightHoursPrice;
      } else {
        let ftHours3 = 0;
        let initialFtHours2 = 0;
        otHours = Math.max(timeDiff - fullDay - dtHours, 0, fixedFt);
        initialFtHours2 = timeDiff - otHours - dtHours;
        if (initialFtHours2 <= halfDay && !isHourlyRate) {
          ftHours3 = halfDay;
        } else if (initialFtHours2 <= fullDay && !isHourlyRate) {
          ftHours3 = fullDay;
        } else {
          ftHours3 = Math.ceil(initialFtHours2 * 2) / 2;
        }
        estimate = ftHours3 * appliedRate + otHours * (appliedRate * 1.5) + dtHours * (appliedRate * 2) + midnightHoursPrice;
      }
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        ftHours: ftHours2,
        otHours,
        dtHours,
        overT: givenMOt,
        travelAmount
      };
    }
  }
};
var calcEstimateForInvoice = ({
  terms: term,
  appliedRate: aR,
  data,
  breaks,
  givenOtAndDt,
  isHalfDay,
  isHDOverride,
  isHourlyRate = false
}) => {
  let terms = {
    halfDay: isHalfDay ? 0 : term == null ? void 0 : term.halfDay,
    fullDay: isHalfDay ? term == null ? void 0 : term.halfDay : term == null ? void 0 : term.fullDay,
    // overTime: isHalfDay
    //   ? term?.fullDay + term?.overTime - term?.halfDay
    //   : term?.overTime,
    overTime: term == null ? void 0 : term.overTime
  };
  let appliedRate = aR;
  const { start, end, timezone: timezone2, numberOfHours, travelDays, isClient } = data;
  const originalStart = convertTime({ dateStr: start, timezone: timezone2 });
  const originalEnd = convertTime({ dateStr: end, timezone: timezone2 });
  const {
    timeDiff: tD,
    afterFullTime,
    overtime: overT
  } = getTimeDiff(originalStart, originalEnd, terms);
  const { givenOt: gOt, givenDt: gDt, givenMOt: gMOt } = givenOtAndDt;
  const givenOt = parseFloat(gOt || 0);
  const givenDt = parseFloat(gDt || 0);
  const givenMOt = parseFloat(gMOt || 0);
  let timeDiff = parseFloat(tD || numberOfHours);
  if (timeDiff > (term == null ? void 0 : term.halfDay) + 1 && !isHDOverride && isHalfDay) {
    terms = term;
  }
  const { halfDay: hD, fullDay: fD, overTime: oT } = terms;
  const halfDay = parseFloat(hD);
  const fullDay = parseFloat(fD);
  const overTime = parseFloat(oT);
  const travelAmount = getTravelDaysPay({
    data: travelDays,
    isClient,
    halfDay: data == null ? void 0 : data.halfDay,
    fullDay: data == null ? void 0 : data.fullDay,
    appliedRate
  });
  const firstBreak = parseFloat(breaks == null ? void 0 : breaks.firstBreak) || 0;
  const secondBreak = parseFloat(breaks == null ? void 0 : breaks.secondBreak) || 0;
  let otHours = 0;
  let dtHours = 0;
  let ftHours = 0;
  if (!(gOt || gDt || gMOt)) {
    if (afterFullTime) {
      if (firstBreak) {
        timeDiff -= firstBreak;
      }
      if (secondBreak) {
        timeDiff -= secondBreak;
      }
      let estimate = 0;
      if (!timeDiff) {
        timeDiff = fullDay;
      }
      if (halfDay === 0 && fullDay === 0 && overTime === 0) {
        return 0;
      }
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
      } else if (timeDiff <= Number(fullDay) + Number(overTime)) {
        otHours = timeDiff - fullDay;
        estimate = appliedRate * fullDay + otHours * (appliedRate * 1.5);
        ftHours = fullDay;
      } else {
        otHours = overTime;
        dtHours = timeDiff - fullDay - overTime;
        ftHours = fullDay;
        estimate = appliedRate * fullDay + overTime * (appliedRate * 1.5) + dtHours * (appliedRate * 2);
      }
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        overT: 0,
        ftHours,
        otHours,
        dtHours,
        travelAmount
      };
    } else {
      if (firstBreak) {
        timeDiff -= firstBreak;
      }
      if (secondBreak) {
        timeDiff -= secondBreak;
      }
      let overTimePay = overT * appliedRate * 1.5;
      let estimate = 0;
      if (!timeDiff) {
        timeDiff = fullDay;
      }
      if (halfDay === 0 && fullDay === 0 && overTime === 0) {
        return 0 + travelAmount;
      }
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
      } else if (timeDiff <= Number(fullDay) + Number(overTime)) {
        otHours = timeDiff - fullDay;
        ftHours = fullDay - overT;
        estimate = appliedRate * (fullDay - overT) + (timeDiff - fullDay) * (appliedRate * 1.5) + overTimePay;
      } else {
        otHours = overTime;
        dtHours = timeDiff - fullDay - overTime;
        ftHours = fullDay - overT;
        estimate = appliedRate * (fullDay - overT) + overTime * (appliedRate * 1.5) + dtHours * (appliedRate * 2) + overTimePay;
      }
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        overT,
        ftHours,
        otHours,
        dtHours,
        travelAmount
      };
    }
  } else {
    if (firstBreak) {
      timeDiff -= firstBreak;
    }
    if (secondBreak) {
      timeDiff -= secondBreak;
    }
    let fixedFt = 0;
    if (!(givenOt || givenDt)) {
      if (timeDiff <= (terms == null ? void 0 : terms.fullDay) && timeDiff > (terms == null ? void 0 : terms.halfDay)) {
        fixedFt = terms == null ? void 0 : terms.fullDay;
      } else if (timeDiff <= (terms == null ? void 0 : terms.halfDay) && timeDiff > 0) {
        fixedFt = terms == null ? void 0 : terms.halfDay;
      }
    }
    let midnightHoursPrice = givenMOt * 0.5 * appliedRate;
    if (gOt && gDt) {
      otHours = givenOt;
      dtHours = givenDt;
      let ftHours2 = 0;
      let initialFtHours = 0;
      if (isHourlyRate) {
        initialFtHours = Math.max(timeDiff - givenOt - givenDt, 0);
      } else {
        initialFtHours = Math.max(timeDiff - givenOt - givenDt, 0, fixedFt);
      }
      if (initialFtHours <= halfDay && !isHourlyRate) {
        ftHours2 = halfDay;
      } else if (initialFtHours <= fullDay && !isHourlyRate) {
        ftHours2 = fullDay;
      } else {
        ftHours2 = Math.ceil(initialFtHours * 2) / 2;
      }
      let estimate = 0;
      estimate = ftHours2 * appliedRate + otHours * (appliedRate * 1.5) + dtHours * (appliedRate * 2) | midnightHoursPrice;
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        ftHours: ftHours2,
        otHours,
        dtHours,
        overT: givenMOt,
        travelAmount
      };
    } else if (gOt && !gDt) {
      otHours = givenOt;
      let estimate = 0;
      let ftHours2 = 0;
      let initialFtHours = 0;
      if (timeDiff <= fullDay) {
        initialFtHours = timeDiff - otHours;
        if (initialFtHours <= halfDay && !isHourlyRate) {
          ftHours2 = halfDay;
        } else if (initialFtHours <= fullDay && !isHourlyRate) {
          ftHours2 = fullDay;
        } else {
          ftHours2 = Math.ceil(initialFtHours * 2) / 2;
        }
        estimate = ftHours2 * appliedRate + otHours * (appliedRate * 1.5) + midnightHoursPrice;
      } else {
        let ftHours3 = 0;
        let initialFtHours2 = 0;
        dtHours = Math.max(timeDiff - fullDay - otHours, 0, fixedFt);
        initialFtHours2 = timeDiff - dtHours - otHours;
        if (initialFtHours2 <= halfDay && !isHourlyRate) {
          ftHours3 = halfDay;
        } else if (initialFtHours2 <= fullDay && !isHourlyRate) {
          ftHours3 = fullDay;
        } else {
          ftHours3 = Math.ceil(initialFtHours2 * 2) / 2;
        }
        estimate = ftHours3 * appliedRate + otHours * (appliedRate * 1.5) + dtHours * (appliedRate * 2) + midnightHoursPrice;
      }
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        ftHours: ftHours2,
        otHours,
        dtHours,
        overT: givenMOt,
        travelAmount
      };
    } else if (gDt && !gOt) {
      let ftHours2 = 0;
      let initialFtHours = 0;
      dtHours = givenDt;
      let estimate = 0;
      if (timeDiff <= fullDay) {
        initialFtHours = timeDiff - dtHours;
        if (initialFtHours <= halfDay && !isHourlyRate) {
          ftHours2 = halfDay;
        } else if (initialFtHours <= fullDay && !isHourlyRate) {
          ftHours2 = fullDay;
        } else {
          ftHours2 = Math.ceil(initialFtHours * 2) / 2;
        }
        estimate = ftHours2 * appliedRate + dtHours * (appliedRate * 2) + midnightHoursPrice;
      } else {
        let ftHours3 = 0;
        let initialFtHours2 = 0;
        otHours = Math.max(timeDiff - fullDay - dtHours, 0, fixedFt);
        initialFtHours2 = timeDiff - otHours - dtHours;
        if (initialFtHours2 <= halfDay && !isHourlyRate) {
          ftHours3 = halfDay;
        } else if (initialFtHours2 <= fullDay && !isHourlyRate) {
          ftHours3 = fullDay;
        } else {
          ftHours3 = Math.ceil(initialFtHours2 * 2) / 2;
        }
        estimate = ftHours3 * appliedRate + otHours * (appliedRate * 1.5) + dtHours * (appliedRate * 2) + midnightHoursPrice;
      }
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        ftHours: ftHours2,
        otHours,
        dtHours,
        overT: givenMOt,
        travelAmount
      };
    }
  }
};
var calcEstimateCalifornia = ({
  terms: term,
  appliedRate,
  data,
  breaks,
  isHalfDay,
  isHourlyRate = false
}) => {
  let terms = {
    halfDay: isHalfDay ? 0 : term == null ? void 0 : term.halfDay,
    fullDay: isHalfDay ? term == null ? void 0 : term.halfDay : term == null ? void 0 : term.fullDay,
    overTime: term == null ? void 0 : term.overTime
  };
  let fixedTerms = {
    halfDay: isHalfDay ? 0 : term == null ? void 0 : term.halfDay,
    fullDay: isHalfDay ? term == null ? void 0 : term.halfDay : term == null ? void 0 : term.fullDay,
    overTime: term == null ? void 0 : term.overTime
  };
  const { start, end, timezone: timezone2, numberOfHours, travelDays, isClient } = data;
  const originalStart = convertTime({ dateStr: start, timezone: timezone2 });
  const originalEnd = convertTime({ dateStr: end, timezone: timezone2 });
  const {
    timeDiff: tD,
    afterFullTime,
    overtime: overT
  } = getTimeDiff(originalStart, originalEnd, terms);
  let timeDiff = parseFloat(tD || numberOfHours);
  if (afterFullTime) {
    const { halfDay: hD, fullDay: fD, overTime: oT } = terms;
    const halfDay = parseFloat(hD);
    const fullDay = parseFloat(fD);
    const overTime = parseFloat(oT);
    const travelAmount = getTravelDaysPay({
      data: travelDays,
      isClient,
      halfDay: data == null ? void 0 : data.halfDay,
      fullDay: data == null ? void 0 : data.fullDay,
      appliedRate
    });
    const firstBreak = parseFloat(breaks == null ? void 0 : breaks.firstBreak) || 0;
    const secondBreak = parseFloat(breaks == null ? void 0 : breaks.secondBreak) || 0;
    if (firstBreak) {
      timeDiff -= firstBreak;
    }
    if (secondBreak) {
      timeDiff -= secondBreak;
    }
    let estimate = 0;
    if (!timeDiff) {
      timeDiff = fullDay;
    }
    let californiaPermanentOt = 0;
    let californiaPermanentOtHours = 0;
    if (timeDiff <= fullDay + 2 && timeDiff > halfDay && !isHourlyRate && !isHalfDay) {
      californiaPermanentOt = 2 * appliedRate * 1.5;
      californiaPermanentOtHours = 2;
    }
    if (halfDay === 0 && fullDay === 0 && overTime === 0) {
      return 0 + travelAmount;
    }
    if (timeDiff <= halfDay) {
      if (isHourlyRate) {
        estimate = appliedRate * timeDiff;
      } else {
        estimate = appliedRate * halfDay;
      }
    } else if (timeDiff <= fixedTerms.fullDay + californiaPermanentOtHours) {
      if (isHourlyRate || isHalfDay) {
        if (isHalfDay) {
          estimate = appliedRate * fullDay;
        } else if (isHourlyRate) {
          if (timeDiff > fullDay) {
            estimate = appliedRate * fullDay + appliedRate * 1.5 * (timeDiff - fullDay);
          } else {
            estimate = appliedRate * timeDiff;
          }
        }
      } else {
        estimate = appliedRate * fullDay + californiaPermanentOt;
      }
    } else if (timeDiff <= Number(fullDay) + Number(overTime)) {
      estimate = appliedRate * fullDay + Math.max(timeDiff - fullDay, 0) * (appliedRate * 1.5);
    } else {
      estimate = appliedRate * fullDay + overTime * (appliedRate * 1.5) + (timeDiff - fullDay - overTime) * (appliedRate * 2);
    }
    return roundToNearestHalf(estimate + travelAmount || 0);
  } else {
    const { halfDay: hD, fullDay: fD, overTime: oT } = terms;
    const halfDay = parseFloat(hD);
    const fullDay = parseFloat(fD);
    const overTime = parseFloat(oT);
    const travelAmount = getTravelDaysPay({
      data: travelDays,
      isClient,
      halfDay: data == null ? void 0 : data.halfDay,
      fullDay: data == null ? void 0 : data.fullDay,
      appliedRate
    });
    const firstBreak = parseFloat(breaks == null ? void 0 : breaks.firstBreak) || 0;
    const secondBreak = parseFloat(breaks == null ? void 0 : breaks.secondBreak) || 0;
    if (firstBreak) {
      timeDiff -= firstBreak;
    }
    if (secondBreak) {
      timeDiff -= secondBreak;
    }
    let overTimePay = overT * appliedRate * 1.5;
    let estimate = 0;
    if (!timeDiff) {
      timeDiff = fullDay;
    }
    let californiaPermanentOt = 0;
    let californiaPermanentOtHours = 0;
    if (timeDiff <= fullDay + 2 && timeDiff > halfDay && !isHourlyRate && !isHalfDay) {
      californiaPermanentOt = 2 * appliedRate * 1.5;
      californiaPermanentOtHours = 2;
    }
    if (halfDay === 0 && fullDay === 0 && overTime === 0) {
      return 0 + travelAmount;
    }
    if (timeDiff <= fixedTerms.halfDay) {
      if (isHourlyRate) {
        estimate = appliedRate * (timeDiff - overT) + overTimePay;
      } else {
        estimate = appliedRate * (halfDay - overT) + overTimePay;
      }
    } else if (timeDiff <= fixedTerms.fullDay + californiaPermanentOtHours) {
      if (isHourlyRate) {
        estimate = appliedRate * (timeDiff - overT) + overTimePay;
      } else {
        if (isHalfDay) {
          estimate = appliedRate * fullDay;
        } else {
          estimate = appliedRate * (fullDay - overT) + overTimePay + californiaPermanentOt;
        }
      }
    } else if (timeDiff <= Number(fullDay) + Number(overTime)) {
      estimate = appliedRate * (fullDay - overT) + (timeDiff - fullDay) * (appliedRate * 1.5) + overTimePay;
    } else {
      estimate = appliedRate * (fullDay - overT) + overTime * (appliedRate * 1.5) + (timeDiff - fullDay - overTime) * (appliedRate * 2) + overTimePay;
    }
    return roundToNearestHalf(estimate + travelAmount || 0);
  }
};
var hasOtForCaliforniaEstimate = ({
  terms: term,
  appliedRate,
  data,
  breaks,
  isHalfDay,
  isHourlyRate = false
}) => {
  let terms = {
    halfDay: isHalfDay ? 0 : term == null ? void 0 : term.halfDay,
    fullDay: isHalfDay ? term == null ? void 0 : term.halfDay : term == null ? void 0 : term.fullDay,
    overTime: term == null ? void 0 : term.overTime
  };
  let fixedTerms = {
    halfDay: isHalfDay ? 0 : 5,
    fullDay: isHalfDay ? term == null ? void 0 : term.halfDay : 10,
    overTime: 2
  };
  const { start, end, timezone: timezone2, numberOfHours } = data;
  const originalStart = convertTime({ dateStr: start, timezone: timezone2 });
  const originalEnd = convertTime({ dateStr: end, timezone: timezone2 });
  const {
    timeDiff: tD,
    afterFullTime,
    overtime: overT
  } = getTimeDiff(originalStart, originalEnd, terms);
  let timeDiff = parseFloat(tD || numberOfHours);
  if (afterFullTime) {
    const { halfDay: hD, fullDay: fD, overTime: oT } = terms;
    const halfDay = parseFloat(hD);
    const fullDay = parseFloat(fD);
    const overTime = parseFloat(oT);
    const firstBreak = parseFloat(breaks == null ? void 0 : breaks.firstBreak) || 0;
    const secondBreak = parseFloat(breaks == null ? void 0 : breaks.secondBreak) || 0;
    if (firstBreak) {
      timeDiff -= firstBreak;
    }
    if (secondBreak) {
      timeDiff -= secondBreak;
    }
    if (!timeDiff) {
      timeDiff = fullDay;
    }
    let californiaPermanentOtHours = 0;
    if (timeDiff <= fullDay + 2 && timeDiff > halfDay && !isHourlyRate && !isHalfDay) {
      californiaPermanentOtHours = 2;
    }
    if (halfDay === 0 && fullDay === 0 && overTime === 0) {
      return false;
    }
    if (timeDiff <= halfDay) {
      if (isHourlyRate) {
        return false;
      } else {
        return false;
      }
    } else if (timeDiff <= fixedTerms.fullDay + californiaPermanentOtHours) {
      if (isHourlyRate || isHalfDay) {
        if (isHalfDay) {
          return false;
        } else if (isHourlyRate) {
          if (timeDiff > fullDay) {
            return true;
          } else {
            return false;
          }
        }
      } else {
        return true;
      }
    } else if (timeDiff <= Number(fullDay) + Number(overTime)) {
      return true;
    } else {
      return true;
    }
  } else {
    const { halfDay: hD, fullDay: fD, overTime: oT } = terms;
    const halfDay = parseFloat(hD);
    const fullDay = parseFloat(fD);
    const overTime = parseFloat(oT);
    const firstBreak = parseFloat(breaks == null ? void 0 : breaks.firstBreak) || 0;
    const secondBreak = parseFloat(breaks == null ? void 0 : breaks.secondBreak) || 0;
    if (firstBreak) {
      timeDiff -= firstBreak;
    }
    if (secondBreak) {
      timeDiff -= secondBreak;
    }
    if (!timeDiff) {
      timeDiff = fullDay;
    }
    let californiaPermanentOtHours = 0;
    if (timeDiff <= fullDay + 2 && timeDiff > halfDay && !isHourlyRate && !isHalfDay) {
      californiaPermanentOtHours = 2;
    }
    if (halfDay === 0 && fullDay === 0 && overTime === 0) {
      return false;
    }
    if (timeDiff <= fixedTerms.halfDay) {
      if (isHourlyRate) {
        return false;
      } else {
        return false;
      }
    } else if (timeDiff <= fixedTerms.fullDay + californiaPermanentOtHours) {
      if (isHourlyRate) {
        return false;
      } else {
        if (isHalfDay) {
          return false;
        } else {
          return true;
        }
      }
    } else if (timeDiff <= Number(fullDay) + Number(overTime)) {
      return true;
    } else {
      return true;
    }
  }
};
var calcEstimateForCaliforniaPO = ({
  terms: term,
  appliedRate,
  data,
  breaks,
  givenOtAndDt,
  isHalfDay,
  isHourlyRate = false,
  isFullDayPos = false
}) => {
  const terms = {
    halfDay: isHalfDay ? 0 : term == null ? void 0 : term.halfDay,
    fullDay: isHalfDay ? term == null ? void 0 : term.halfDay : term == null ? void 0 : term.fullDay,
    overTime: term == null ? void 0 : term.overTime
  };
  let fixedTerms = {
    halfDay: 5,
    fullDay: 10,
    overTime: 2
  };
  const { start, end, timezone: timezone2, numberOfHours, travelDays, isClient } = data;
  const originalStart = convertTime({ dateStr: start, timezone: timezone2 });
  const originalEnd = convertTime({ dateStr: end, timezone: timezone2 });
  const {
    timeDiff: tD,
    afterFullTime,
    overtime: overT
  } = getTimeDiff(originalStart, originalEnd, terms);
  const { givenOt: gOt, givenDt: gDt, givenMOt: gMOt } = givenOtAndDt;
  const givenOt = parseFloat(gOt || 0);
  const givenDt = parseFloat(gDt || 0);
  const givenMOt = parseFloat(gMOt || 0);
  let timeDiff = parseFloat(tD || numberOfHours);
  const { halfDay: hD, fullDay: fD, overTime: oT } = terms;
  const halfDay = parseFloat(hD);
  const fullDay = parseFloat(fD);
  const overTime = parseFloat(oT);
  const travelAmount = getTravelDaysPay({
    data: travelDays,
    isClient,
    halfDay: data == null ? void 0 : data.halfDay,
    fullDay: data == null ? void 0 : data.fullDay,
    appliedRate
  });
  const firstBreak = parseFloat(breaks == null ? void 0 : breaks.firstBreak) || 0;
  const secondBreak = parseFloat(breaks == null ? void 0 : breaks.secondBreak) || 0;
  let otHours = 0;
  let dtHours = 0;
  let ftHours = 0;
  if (!(gOt || gDt || gMOt)) {
    if (afterFullTime) {
      if (firstBreak) {
        timeDiff -= firstBreak;
      }
      if (secondBreak) {
        timeDiff -= secondBreak;
      }
      let estimate = 0;
      if (!timeDiff) {
        timeDiff = fullDay;
      }
      let californiaPermanentOt = 0;
      let californiaPermanentOtHours = 0;
      if (timeDiff <= fullDay + 2 && timeDiff > halfDay && !isHourlyRate && !isHalfDay) {
        californiaPermanentOt = 2 * appliedRate * 1.5;
        californiaPermanentOtHours = 2;
      }
      if (halfDay === 0 && fullDay === 0 && overTime === 0) {
        return 0 + travelAmount;
      }
      if (timeDiff <= halfDay) {
        if (isHourlyRate) {
          estimate = appliedRate * timeDiff;
          ftHours = timeDiff;
        } else {
          estimate = appliedRate * halfDay;
          ftHours = halfDay;
        }
      } else if (timeDiff <= (fixedTerms == null ? void 0 : fixedTerms.fullDay)) {
        if (isHourlyRate) {
          estimate = appliedRate * timeDiff;
          ftHours = timeDiff;
        } else if (isHalfDay || isHourlyRate) {
          estimate = appliedRate * fullDay + Math.max(timeDiff - fullDay, 0) * 1.5 * appliedRate;
          ftHours = fullDay;
          otHours = Math.max(timeDiff - fullDay, 0);
        } else {
          estimate = appliedRate * fullDay + californiaPermanentOt;
          ftHours = fullDay;
          otHours = californiaPermanentOtHours;
        }
      } else if (timeDiff <= Number(fullDay) + Number(overTime)) {
        otHours = timeDiff - fullDay;
        estimate = appliedRate * fullDay + otHours * (appliedRate * 1.5);
        ftHours = fullDay;
      } else {
        otHours = overTime;
        dtHours = timeDiff - fullDay - overTime;
        ftHours = fullDay;
        estimate = appliedRate * fullDay + overTime * (appliedRate * 1.5) + dtHours * (appliedRate * 2);
      }
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        overT: 0,
        ftHours,
        otHours,
        dtHours,
        travelAmount
      };
    } else {
      if (firstBreak) {
        timeDiff -= firstBreak;
      }
      if (secondBreak) {
        timeDiff -= secondBreak;
      }
      let overTimePay = overT * appliedRate * 1.5;
      let estimate = 0;
      if (!timeDiff) {
        timeDiff = fullDay;
      }
      let californiaPermanentOt = 0;
      let californiaPermanentOtHours = 0;
      if (timeDiff <= fullDay + 2 && timeDiff < halfDay && !isHalfDay && !isHourlyRate) {
        californiaPermanentOt = 2 * appliedRate * 1.5;
        californiaPermanentOtHours = 2;
      }
      if (halfDay === 0 && fullDay === 0 && overTime === 0) {
        return 0 + travelAmount;
      }
      if (timeDiff <= halfDay) {
        if (isHourlyRate) {
          otHours = overT;
          ftHours = timeDiff - overT;
          estimate = appliedRate * (timeDiff - overT) + overTimePay;
        } else {
          otHours = overT;
          ftHours = halfDay - overT;
          estimate = appliedRate * (halfDay - overT) + overTimePay;
        }
      } else if (timeDiff <= fixedTerms.fullDay + californiaPermanentOtHours) {
        if (isHourlyRate) {
          ftHours = timeDiff - overT;
          estimate = appliedRate * (timeDiff - overT) + overTimePay;
        } else {
          otHours = californiaPermanentOtHours;
          ftHours = fullDay - overT;
          estimate = appliedRate * (fullDay - overT) + overTimePay + californiaPermanentOt;
        }
      } else if (timeDiff <= Number(fullDay) + Number(overTime)) {
        otHours = timeDiff - fullDay;
        ftHours = fullDay - overT;
        estimate = appliedRate * (fullDay - overT) + (timeDiff - fullDay) * (appliedRate * 1.5) + overTimePay;
      } else {
        otHours = overTime;
        dtHours = timeDiff - fullDay - overTime;
        ftHours = fullDay - overT;
        estimate = appliedRate * (fullDay - overT) + overTime * (appliedRate * 1.5) + dtHours * (appliedRate * 2) + overTimePay;
      }
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        ftHours: ftHours + overT,
        otHours,
        dtHours,
        overT,
        travelAmount
      };
    }
  } else {
    if (firstBreak) {
      timeDiff -= firstBreak;
    }
    if (secondBreak) {
      timeDiff -= secondBreak;
    }
    let fixedFt = 0;
    if (!(givenOt || givenDt)) {
      if (timeDiff <= (terms == null ? void 0 : terms.fullDay) && timeDiff > (terms == null ? void 0 : terms.halfDay)) {
        fixedFt = terms == null ? void 0 : terms.fullDay;
      } else if (timeDiff <= (terms == null ? void 0 : terms.halfDay) && timeDiff > 0) {
        fixedFt = terms == null ? void 0 : terms.halfDay;
      }
    } else {
      if ((terms == null ? void 0 : terms.halfDay) == 0 && isFullDayPos) {
        fixedFt = terms == null ? void 0 : terms.fullDay;
      }
    }
    let midnightHoursPrice = givenMOt * 0.5 * appliedRate;
    if (gOt && gDt) {
      otHours = givenOt;
      dtHours = givenDt;
      let initialFtHours = 0;
      if (isHourlyRate) {
        initialFtHours = Math.max(timeDiff - givenOt - givenDt, 0);
      } else {
        initialFtHours = Math.max(timeDiff - givenOt - givenDt, 0, fixedFt);
      }
      let ftHours2;
      if (initialFtHours <= halfDay && !isHourlyRate) {
        ftHours2 = halfDay;
      } else if (initialFtHours <= fullDay && !isHourlyRate) {
        ftHours2 = fullDay;
      } else {
        ftHours2 = Math.ceil(initialFtHours * 2) / 2;
      }
      let estimate = 0;
      estimate = ftHours2 * appliedRate + otHours * (appliedRate * 1.5) + dtHours * (appliedRate * 2) + midnightHoursPrice;
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        ftHours: ftHours2,
        otHours,
        dtHours,
        overT: givenMOt,
        travelAmount
      };
    } else if (gOt && !gDt) {
      otHours = givenOt;
      let estimate = 0;
      let ftHours2 = 0;
      let initialFtHours = 0;
      if (timeDiff <= fullDay) {
        initialFtHours = timeDiff - otHours;
        if (initialFtHours <= halfDay && !isHourlyRate) {
          ftHours2 = halfDay;
        } else if (initialFtHours <= fullDay && !isHourlyRate) {
          ftHours2 = fullDay;
        } else {
          ftHours2 = Math.ceil(initialFtHours * 2) / 2;
        }
        estimate = ftHours2 * appliedRate + otHours * (appliedRate * 1.5) + midnightHoursPrice;
      } else {
        let ftHours3 = 0;
        let initialFtHours2 = 0;
        dtHours = Math.max(timeDiff - fullDay - otHours, 0, fixedFt);
        initialFtHours2 = timeDiff - dtHours - otHours;
        if (initialFtHours2 <= halfDay && !isHourlyRate) {
          ftHours3 = halfDay;
        } else if (initialFtHours2 <= fullDay && !isHourlyRate) {
          ftHours3 = fullDay;
        } else {
          ftHours3 = Math.ceil(initialFtHours2 * 2) / 2;
        }
        estimate = ftHours3 * appliedRate + otHours * (appliedRate * 1.5) + dtHours * (appliedRate * 2) + midnightHoursPrice;
      }
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        ftHours: ftHours2,
        otHours,
        dtHours,
        overT: givenMOt,
        travelAmount
      };
    } else if (gDt && !gOt) {
      let ftHours2 = 0;
      let initialFtHours = 0;
      dtHours = givenDt;
      let estimate = 0;
      if (timeDiff <= fullDay) {
        if (timeDiff <= fixedTerms.fullDay && timeDiff > halfDay) {
          ftHours2 = timeDiff - dtHours;
          otHours = 2;
          estimate = ftHours2 * appliedRate + dtHours * (appliedRate * 2) + midnightHoursPrice;
        } else {
          initialFtHours = timeDiff - dtHours;
          if (initialFtHours <= halfDay && !isHourlyRate) {
            ftHours2 = halfDay;
          } else if (initialFtHours <= fullDay && !isHourlyRate) {
            ftHours2 = fullDay;
          } else {
            ftHours2 = Math.ceil(initialFtHours * 2) / 2;
          }
          estimate = ftHours2 * appliedRate + dtHours * (appliedRate * 2) + midnightHoursPrice;
        }
      } else {
        let ftHours3 = 0;
        let initialFtHours2 = 0;
        otHours = Math.max(timeDiff - fullDay - dtHours, 0, fixedFt);
        initialFtHours2 = timeDiff - otHours - dtHours;
        if (initialFtHours2 <= halfDay && !isHourlyRate) {
          ftHours3 = halfDay;
        } else if (initialFtHours2 <= fullDay && !isHourlyRate) {
          ftHours3 = fullDay;
        } else {
          ftHours3 = Math.ceil(initialFtHours2 * 2) / 2;
        }
        estimate = ftHours3 * appliedRate + otHours * (appliedRate * 1.5) + dtHours * (appliedRate * 2) + midnightHoursPrice;
      }
      return {
        estimate: roundToNearestHalf(estimate + travelAmount || 0),
        totalHours: timeDiff,
        ftHours: ftHours2,
        otHours,
        dtHours,
        overT: givenMOt,
        travelAmount
      };
    }
  }
};
// Annotate the CommonJS export names for ESM import in node:
0 && (module.exports = {
  calcEstimate,
  calcEstimateCalifornia,
  calcEstimateForCaliforniaPO,
  calcEstimateForInvoice,
  calcEstimateForPO,
  calcFullAndOtEstimate,
  calculateBreakHours,
  hasOtForCaliforniaEstimate
});
//# sourceMappingURL=calculation.cjs.map