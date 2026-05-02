var __create = Object.create;
var __defProp = Object.defineProperty;
var __defProps = Object.defineProperties;
var __getOwnPropDesc = Object.getOwnPropertyDescriptor;
var __getOwnPropDescs = Object.getOwnPropertyDescriptors;
var __getOwnPropNames = Object.getOwnPropertyNames;
var __getOwnPropSymbols = Object.getOwnPropertySymbols;
var __getProtoOf = Object.getPrototypeOf;
var __hasOwnProp = Object.prototype.hasOwnProperty;
var __propIsEnum = Object.prototype.propertyIsEnumerable;
var __defNormalProp = (obj, key, value) => key in obj ? __defProp(obj, key, { enumerable: true, configurable: true, writable: true, value }) : obj[key] = value;
var __spreadValues = (a, b) => {
  for (var prop in b || (b = {}))
    if (__hasOwnProp.call(b, prop))
      __defNormalProp(a, prop, b[prop]);
  if (__getOwnPropSymbols)
    for (var prop of __getOwnPropSymbols(b)) {
      if (__propIsEnum.call(b, prop))
        __defNormalProp(a, prop, b[prop]);
    }
  return a;
};
var __spreadProps = (a, b) => __defProps(a, __getOwnPropDescs(b));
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

// src/appCalcutions/pdfUtils/pdfObjCreation.js
var pdfObjCreation_exports = {};
__export(pdfObjCreation_exports, {
  generatePdfOfSubmittedDepositInvoice: () => generatePdfOfSubmittedDepositInvoice,
  generatePdfOfSubmittedEstimate: () => generatePdfOfSubmittedEstimate,
  invoicePDFGeneration: () => invoicePDFGeneration
});
module.exports = __toCommonJS(pdfObjCreation_exports);
var import_lodash7 = __toESM(require("lodash"), 1);

// src/appCalcutions/calcObjGenerator.js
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
var getUniversalDateTimeFormat = ({ dateTime }) => {
  var _a, _b, _c, _d;
  if (dateTime) {
    return `${(_b = (_a = (0, import_dayjs3.default)(dateTime)) == null ? void 0 : _a.format) == null ? void 0 : _b.call(_a, "ddd")} ${(_d = (_c = (0, import_dayjs3.default)(dateTime)) == null ? void 0 : _c.format) == null ? void 0 : _d.call(_c, "MM/DD/YYYY")}`;
  } else {
    return null;
  }
};
function getAbbr(str) {
  if (typeof str === "string") {
    return str.split(/\s+/).map((word) => {
      var _a;
      return ((_a = word[0]) == null ? void 0 : _a.toUpperCase()) || "";
    }).join("");
  } else {
    return str;
  }
}
var getUniversalDateWithTimeFormat = ({ dateTime }) => {
  var _a, _b, _c;
  if (dateTime) {
    const timezone2 = (_a = (0, import_dayjs3.default)(dateTime)) == null ? void 0 : _a.format("zzz");
    return `${(_c = (_b = (0, import_dayjs3.default)(dateTime)) == null ? void 0 : _b.format) == null ? void 0 : _c.call(_b, "ddd MM/DD/YYYY [at] hh:mm a")} (${getAbbr(timezone2)})`;
  } else {
    return null;
  }
};
var getUniversalTimeFormat = ({ dateTime }) => {
  var _a, _b, _c;
  if (dateTime) {
    const timezone2 = (_a = (0, import_dayjs3.default)(dateTime)) == null ? void 0 : _a.format("zzz");
    return `${(_c = (_b = (0, import_dayjs3.default)(dateTime)) == null ? void 0 : _b.format) == null ? void 0 : _c.call(_b, "hh:mm A")} (${getAbbr(timezone2)})`;
  } else {
    return null;
  }
};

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

// src/appCalcutions/calcObjGenerator.js
var getFinalTerms = ({ position, eventTerms, isClient = true }) => {
  var _a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k, _l, _m, _n, _o, _p;
  if (isClient && ((_a = position == null ? void 0 : position.positionTerms) == null ? void 0 : _a.termsForClient) || !isClient && ((_b = position == null ? void 0 : position.positionTerms) == null ? void 0 : _b.termsForContractor)) {
    return {
      halfDay: !(0, import_lodash3.isUndefined)((_c = position == null ? void 0 : position.positionTerms) == null ? void 0 : _c.halfDayHours) ? (_d = position == null ? void 0 : position.positionTerms) == null ? void 0 : _d.halfDayHours : (eventTerms == null ? void 0 : eventTerms.halfDayHours) || (eventTerms == null ? void 0 : eventTerms.halfDay),
      fullDay: !(0, import_lodash3.isUndefined)((_e = position == null ? void 0 : position.positionTerms) == null ? void 0 : _e.fullDayHours) ? (_f = position == null ? void 0 : position.positionTerms) == null ? void 0 : _f.fullDayHours : (eventTerms == null ? void 0 : eventTerms.fullDayHours) || (eventTerms == null ? void 0 : eventTerms.fullDay),
      overTime: !(0, import_lodash3.isUndefined)((_g = position == null ? void 0 : position.positionTerms) == null ? void 0 : _g.overTimeHours) ? (_h = position == null ? void 0 : position.positionTerms) == null ? void 0 : _h.overTimeHours : (eventTerms == null ? void 0 : eventTerms.overTimeHours) || (eventTerms == null ? void 0 : eventTerms.overTime),
      contractorHourlyRate: !(0, import_lodash3.isUndefined)(
        (_i = position == null ? void 0 : position.positionTerms) == null ? void 0 : _i.contractorHourlyRate
      ) ? (_j = position == null ? void 0 : position.positionTerms) == null ? void 0 : _j.contractorHourlyRate : eventTerms == null ? void 0 : eventTerms.contractorHourlyRate,
      clientHourlyRate: !(0, import_lodash3.isUndefined)((_k = position == null ? void 0 : position.positionTerms) == null ? void 0 : _k.clientHourlyRate) ? (_l = position == null ? void 0 : position.positionTerms) == null ? void 0 : _l.clientHourlyRate : eventTerms == null ? void 0 : eventTerms.clientHourlyRate,
      clientHalfDayInc: !(0, import_lodash3.isUndefined)((_m = position == null ? void 0 : position.positionTerms) == null ? void 0 : _m.clientHalfDayInc) ? (_n = position == null ? void 0 : position.positionTerms) == null ? void 0 : _n.clientHalfDayInc : eventTerms == null ? void 0 : eventTerms.clientHalfDayInc,
      contractorHalfDayInc: !(0, import_lodash3.isUndefined)(
        (_o = position == null ? void 0 : position.positionTerms) == null ? void 0 : _o.contractorHalfDayInc
      ) ? (_p = position == null ? void 0 : position.positionTerms) == null ? void 0 : _p.contractorHalfDayInc : eventTerms == null ? void 0 : eventTerms.contractorHalfDayInc,
      californiaContractorPO_SOW: eventTerms == null ? void 0 : eventTerms.californiaContractorPO_SOW
    };
  } else {
    return {
      halfDay: (eventTerms == null ? void 0 : eventTerms.halfDayHours) || (eventTerms == null ? void 0 : eventTerms.halfDay),
      fullDay: (eventTerms == null ? void 0 : eventTerms.fullDayHours) || (eventTerms == null ? void 0 : eventTerms.fullDay),
      overTime: (eventTerms == null ? void 0 : eventTerms.overTimeHours) || (eventTerms == null ? void 0 : eventTerms.overTime),
      contractorHourlyRate: eventTerms == null ? void 0 : eventTerms.contractorHourlyRate,
      clientHourlyRate: eventTerms == null ? void 0 : eventTerms.clientHourlyRate,
      clientHalfDayInc: eventTerms == null ? void 0 : eventTerms.clientHalfDayInc,
      contractorHalfDayInc: eventTerms == null ? void 0 : eventTerms.contractorHalfDayInc,
      californiaContractorPO_SOW: eventTerms == null ? void 0 : eventTerms.californiaContractorPO_SOW
    };
  }
};
function getHalfDayWithDefaultCheck({
  terms,
  halfDay,
  hourlyRate,
  pos
}) {
  var _a;
  if (!halfDay && !hourlyRate && (((_a = pos == null ? void 0 : pos.positionData) == null ? void 0 : _a.isFullDay) || (pos == null ? void 0 : pos.isFullDay))) {
    return __spreadProps(__spreadValues({}, terms), { halfDay: 0 });
  }
  return terms;
}
var getObjForEstimateCalculation = ({
  timezone: timezone2,
  pos,
  addHalfDay = true,
  terms,
  appliedRate,
  isClient = true
}) => {
  var _a, _b, _c, _d;
  const californaTerms = {
    halfDay: 5,
    fullDay: 8,
    overTime: 4
  };
  let newTerms = getFinalTerms({ eventTerms: terms, position: pos, isClient });
  if (!isClient && (terms == null ? void 0 : terms.californiaContractorPO_SOW)) {
    newTerms = __spreadValues(__spreadValues({}, newTerms), californaTerms);
  }
  const halfDayKey = isClient ? "clientHalfDayInc" : "contractorHalfDayInc";
  const hourlyRateKey = isClient ? "clientHourlyRate" : "contractorHourlyRate";
  const halfDayResult = addHalfDay && (pos == null ? void 0 : pos.isHalfdayHours) ? (0, import_lodash3.isUndefined)((_a = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _a[halfDayKey]) ? terms == null ? void 0 : terms[halfDayKey] : (_b = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _b[halfDayKey] : false;
  const hourlyRateResult = (0, import_lodash3.isUndefined)((_c = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _c[hourlyRateKey]) ? terms == null ? void 0 : terms[hourlyRateKey] : (_d = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _d[hourlyRateKey];
  return {
    terms: getHalfDayWithDefaultCheck({
      terms: newTerms,
      halfDay: halfDayResult,
      hourlyRate: hourlyRateResult,
      pos
    }),
    appliedRate,
    data: {
      start: pos == null ? void 0 : pos.timeIn,
      end: pos == null ? void 0 : pos.timeOut,
      timezone: timezone2,
      numberOfHours: pos == null ? void 0 : pos.numberOfHours,
      travelDays: pos == null ? void 0 : pos.traveldayId,
      fullDay: newTerms == null ? void 0 : newTerms.fullDay,
      halfDay: newTerms == null ? void 0 : newTerms.halfDay,
      isClient
    },
    breaks: getBreaksEstimate(pos, true),
    isHalfDay: halfDayResult,
    isHourlyRate: hourlyRateResult
  };
};
var getObjForInvoiceCalculation = ({
  timezone: timezone2,
  pos,
  addHalfDay = true,
  terms,
  appliedRate,
  isClient = true
}) => {
  var _a, _b, _c, _d;
  let newTerms = getFinalTerms({ eventTerms: terms, position: pos, isClient });
  const halfDayKey = isClient ? "clientHalfDayInc" : "contractorHalfDayInc";
  const hourlyRateKey = isClient ? "clientHourlyRate" : "contractorHourlyRate";
  const halfDayResult = addHalfDay && (pos == null ? void 0 : pos.isHalfdayHours) ? (0, import_lodash3.isUndefined)((_a = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _a[halfDayKey]) ? terms == null ? void 0 : terms[halfDayKey] : (_b = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _b[halfDayKey] : false;
  const hourlyRateResult = (0, import_lodash3.isUndefined)((_c = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _c[hourlyRateKey]) ? terms == null ? void 0 : terms[hourlyRateKey] : (_d = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _d[hourlyRateKey];
  return {
    terms: getHalfDayWithDefaultCheck({
      terms: newTerms,
      halfDay: halfDayResult,
      hourlyRate: hourlyRateResult || (halfDayResult ? pos == null ? void 0 : pos.isHalfDayManualOverride : false),
      pos
    }),
    appliedRate,
    data: {
      start: (pos == null ? void 0 : pos.actualStart) || (pos == null ? void 0 : pos.timeIn),
      end: (pos == null ? void 0 : pos.actualEnd) || (pos == null ? void 0 : pos.timeOut),
      timezone: timezone2,
      numberOfHours: pos == null ? void 0 : pos.numberOfHours,
      travelDays: pos == null ? void 0 : pos.traveldayId,
      fullDay: newTerms == null ? void 0 : newTerms.fullDay,
      halfDay: newTerms == null ? void 0 : newTerms.halfDay,
      isClient
    },
    breaks: getBreaks(pos),
    isHalfDay: halfDayResult,
    isHourlyRate: hourlyRateResult,
    isHDOverride: halfDayResult ? pos == null ? void 0 : pos.isHalfDayManualOverride : false,
    givenOtAndDt: {
      givenOt: (pos == null ? void 0 : pos.oT) || "0",
      givenDt: (pos == null ? void 0 : pos.dT) || "0",
      givenMOt: (pos == null ? void 0 : pos.actualMidnightOT) || "0"
    }
  };
};

// src/appCalcutions/calculation.js
var import_lodash4 = require("lodash");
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

// src/appCalcutions/pdfUtils/pdfObjCreation.js
var import_dayjs6 = __toESM(require("dayjs"), 1);

// src/appCalcutions/calcLayoutUtils.js
function getRateThoughHoursIdx(idx) {
  switch (idx) {
    case 0:
      return 1;
    case 1:
      return 0.5;
    case 2:
      return 1.5;
    case 3:
      return 2;
    case 4:
      return 1.5;
    case 5:
      return 1;
  }
}
function getDescriptionThoughHoursIdx(idx, isHalfDay) {
  switch (idx) {
    case 0:
      if (isHalfDay) {
        return "Half Day Rate -";
      } else {
        return null;
      }
    case 1:
      return "After Midnight Rate -";
    case 2:
      return "Over Time Rate -";
    case 3:
      return "Double Time Rate -";
    case 4:
      return "Meal Penalty Rate -";
    case 5:
      return "Travel Charges -";
  }
}
function getDescriptionThoughHoursIdxInvoice(idx, isHalfDay) {
  switch (idx) {
    case 0:
      if (isHalfDay) {
        return "HD";
      } else {
        return null;
      }
    case 1:
      return "Midnight OT";
    case 2:
      return "OT";
    case 3:
      return "DT";
    case 4:
      return "MP";
    case 5:
      return "Travel Charges";
  }
}

// src/appCalcutions/client/clientUtils.js
var getRecipient = ({ eventInfo }) => {
  var _a;
  const foundC = (_a = eventInfo == null ? void 0 : eventInfo.foundClients) == null ? void 0 : _a.find(
    (item) => (item == null ? void 0 : item._id) === (eventInfo == null ? void 0 : eventInfo.userId)
  );
  return (foundC == null ? void 0 : foundC.companyName) || (foundC == null ? void 0 : foundC.firstName) + " " + (foundC == null ? void 0 : foundC.lastName);
};
var getRecipientFromObj = ({ client }) => {
  return (client == null ? void 0 : client.companyName) || (client == null ? void 0 : client.firstName) + " " + (client == null ? void 0 : client.lastName);
};

// src/appCalcutions/pdfUtils/pdfCreation.js
var generatePDFOFInvoice = ({
  session,
  client,
  terms,
  tax,
  grandTotal,
  estimate,
  pdfName
}) => {
  return null;
};

// src/appCalcutions/table/invoiceTable.js
var import_lodash6 = __toESM(require("lodash"), 1);
var import_dayjs5 = __toESM(require("dayjs"), 1);

// src/appCalcutions/reimbursement/reimb.js
var import_dayjs4 = __toESM(require("dayjs"), 1);
var import_lodash5 = __toESM(require("lodash"), 1);
function getNonTaxableCategoryTotals({ nonTaxableCharges = [] }) {
  if (!Array.isArray(nonTaxableCharges))
    return {
      categoryTotal: [],
      grandTotalAmount: 0
    };
  const filteredCat = nonTaxableCharges == null ? void 0 : nonTaxableCharges.filter(
    (n) => n == null ? void 0 : n.nonTaxableCategoryType
  );
  const grouped = import_lodash5.default.groupBy(filteredCat, "nonTaxableCategoryType");
  const categoryTotal = Object.entries(grouped).map(([category, items]) => {
    const total = items.reduce(
      (sum, item) => sum + (item.nonTaxableAmount || 0),
      0
    );
    return {
      category,
      total
    };
  });
  const grandTotalAmount = categoryTotal.reduce((sum, c) => sum + c.total, 0);
  return {
    categoryTotal,
    grandTotalAmount
  };
}
function getReimbursementCategoryTotals({ reimbursements = [] }) {
  if (!Array.isArray(reimbursements))
    return {
      categoryTotal: [],
      grandTotalAmount: 0
    };
  const filteredCat = reimbursements == null ? void 0 : reimbursements.filter(
    (n) => ((n == null ? void 0 : n.reImbursementCategoryType) || (n == null ? void 0 : n.reImbursementType)) && (n == null ? void 0 : n.reImburseAddInClientInvoice)
  );
  const grouped = import_lodash5.default.groupBy(
    filteredCat,
    (i) => (i == null ? void 0 : i.reImbursementCategoryType) || (i == null ? void 0 : i.reImbursementType)
  );
  const categoryTotal = Object.entries(grouped).map(([category, items]) => {
    const total = items.reduce(
      (sum, item) => sum + (item.approvedAmount || 0),
      0
    );
    return {
      category,
      total
    };
  });
  const grandTotalAmount = categoryTotal.reduce((sum, c) => sum + c.total, 0);
  return {
    categoryTotal,
    grandTotalAmount
  };
}
function getDeductionCategoryTotals({ deductions = [] }) {
  if (!Array.isArray(deductions))
    return {
      categoryTotal: [],
      grandTotalAmount: 0
    };
  const filteredCat = deductions == null ? void 0 : deductions.filter(
    (n) => (n == null ? void 0 : n.deductionCategoryType) && (n == null ? void 0 : n.deductionFromClientInvoice)
  );
  const grouped = import_lodash5.default.groupBy(filteredCat, (i) => i == null ? void 0 : i.deductionCategoryType);
  const categoryTotal = Object.entries(grouped).map(([category, items]) => {
    const total = items.reduce(
      (sum, item) => sum + (item.deductionAmount || 0),
      0
    );
    return {
      category,
      total
    };
  });
  const grandTotalAmount = categoryTotal.reduce((sum, c) => sum + c.total, 0);
  return {
    categoryTotal,
    grandTotalAmount
  };
}

// src/appCalcutions/table/invoiceTable.js
function getInvoiceRows({
  eventInfo,
  sessions,
  positions,
  contactInfo,
  config,
  type,
  reimAmount,
  reimbursements,
  deductions,
  nonTaxableCharges
}) {
  var _a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k, _l, _m, _n, _o, _p, _q, _r;
  let newTerms = {
    halfDay: (_a = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _a.halfDayHours,
    fullDay: (_b = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _b.fullDayHours,
    overTime: (_c = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _c.overTimeHours,
    contractorHourlyRate: (_d = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _d.contractorHourlyRate,
    clientHourlyRate: (_e = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _e.clientHourlyRate,
    clientHalfDayInc: (_f = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _f.clientHalfDayInc,
    contractorHalfDayInc: (_g = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _g.contractorHalfDayInc
  };
  let positionOtAndDt = {};
  (_h = Object.entries(positions)) == null ? void 0 : _h.forEach(([key, value]) => {
    value == null ? void 0 : value.forEach((pos) => {
      var _a2;
      const appliedRate = (pos == null ? void 0 : pos.estimateAppliedRate) || ((_a2 = pos == null ? void 0 : pos.positionData) == null ? void 0 : _a2.defaultRate);
      const { ftHours, otHours, dtHours, overT, travelAmount } = calcEstimateForInvoice(
        getObjForInvoiceCalculation({
          timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
          pos,
          terms: newTerms,
          appliedRate
        })
      );
      if (!positionOtAndDt[pos == null ? void 0 : pos._id]) {
        positionOtAndDt[pos == null ? void 0 : pos._id] = {};
      }
      positionOtAndDt[pos == null ? void 0 : pos._id]["overTimeEstimate"] = parseFloat(otHours || 0) * 1.5 * appliedRate + parseFloat(dtHours || 0) * 2 * appliedRate + parseFloat(overT || 0) * 0.5 * appliedRate;
      positionOtAndDt[pos == null ? void 0 : pos._id]["fullTimeEstimate"] = parseFloat(ftHours || 0) * appliedRate;
      positionOtAndDt[pos == null ? void 0 : pos._id]["travelAmount"] = travelAmount;
    });
  });
  let sessionTotalsExcOtDt = {};
  let sessionFullTimeTotal = {};
  sessions == null ? void 0 : sessions.forEach((session) => {
    var _a2;
    let total = 0;
    let excTotal = 0;
    (_a2 = positions == null ? void 0 : positions[session == null ? void 0 : session._id]) == null ? void 0 : _a2.forEach((pos) => {
      var _a3, _b2;
      total += ((_a3 = positionOtAndDt[pos == null ? void 0 : pos._id]) == null ? void 0 : _a3.overTimeEstimate) || 0;
      excTotal += ((_b2 = positionOtAndDt[pos == null ? void 0 : pos._id]) == null ? void 0 : _b2.fullTimeEstimate) || 0;
    });
    sessionTotalsExcOtDt[session == null ? void 0 : session._id] = excTotal;
    sessionFullTimeTotal[session == null ? void 0 : session._id] = total;
  });
  let mealPenaltyTotal = 0;
  const sessionData = sessions == null ? void 0 : sessions.map((sItem) => {
    var _a2;
    let sessionOTDT = 0;
    return __spreadProps(__spreadValues({}, sItem), {
      subTotal: (_a2 = sessionTotalsExcOtDt == null ? void 0 : sessionTotalsExcOtDt[sItem == null ? void 0 : sItem._id]) == null ? void 0 : _a2.toFixed(2).toString(),
      positions: import_lodash6.default.chain(
        ((positions == null ? void 0 : positions[sItem == null ? void 0 : sItem._id]) || []).map((p) => {
          const breaks = getBreaks(p, false);
          return __spreadProps(__spreadValues({}, p), { breaks });
        })
      ).groupBy((p) => {
        var _a3, _b2, _c2;
        const rate = (p == null ? void 0 : p.estimateAppliedRate) || ((_a3 = p == null ? void 0 : p.positionData) == null ? void 0 : _a3.defaultRate);
        const breaks = getBreaks(p, false);
        p.breaks = breaks;
        const {
          overT,
          ftHours: hours,
          otHours,
          dtHours,
          travelAmount
        } = calcEstimateForInvoice(
          getObjForInvoiceCalculation({
            timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
            pos: p,
            terms: newTerms,
            appliedRate: rate
          })
        ) || {};
        return [
          (p == null ? void 0 : p.positionId) || ((_b2 = p == null ? void 0 : p.positionData) == null ? void 0 : _b2._id),
          (_c2 = (0, import_dayjs5.default)(p == null ? void 0 : p.startDate)) == null ? void 0 : _c2.format("YYYY-MM-DD"),
          overT,
          hours,
          otHours,
          dtHours,
          travelAmount,
          p == null ? void 0 : p.isHalfdayHours,
          p == null ? void 0 : p.isHalfDayManualOverride,
          p == null ? void 0 : p.assignedContractor,
          p == null ? void 0 : p.mealPenaltyHours,
          breaks,
          rate,
          ...(p == null ? void 0 : p.actualStart) && (p == null ? void 0 : p.actualEnd) ? [p == null ? void 0 : p.actualStart, p == null ? void 0 : p.actualEnd] : (p == null ? void 0 : p.timeIn) && (p == null ? void 0 : p.timeOut) ? [p == null ? void 0 : p.timeIn, p == null ? void 0 : p.timeOut] : [p == null ? void 0 : p.numberOfHours]
        ].join("_");
      }).map((groupedItems) => {
        var _a3, _b2, _c2;
        sessionOTDT += import_lodash6.default.sumBy(
          groupedItems,
          (item) => {
            var _a4;
            return ((_a4 = positionOtAndDt == null ? void 0 : positionOtAndDt[item == null ? void 0 : item._id]) == null ? void 0 : _a4.overTimeEstimate) || 0;
          }
        );
        const baseItem = groupedItems == null ? void 0 : groupedItems[0];
        const rateHere = (baseItem == null ? void 0 : baseItem.estimateAppliedRate) || ((_a3 = baseItem == null ? void 0 : baseItem.positionData) == null ? void 0 : _a3.defaultRate);
        const mp = parseFloat((baseItem == null ? void 0 : baseItem.mealPenaltyHours) || 0);
        mealPenaltyTotal += mp * rateHere * 1.5;
        const {
          overT,
          ftHours: hours,
          otHours,
          dtHours,
          travelAmount
        } = calcEstimateForInvoice(
          getObjForInvoiceCalculation({
            timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
            pos: baseItem,
            terms: newTerms,
            appliedRate: rateHere
          })
        ) || {};
        return __spreadProps(__spreadValues({}, baseItem), {
          subSection: (_c2 = (_b2 = [hours, overT, otHours, dtHours, mp, travelAmount]) == null ? void 0 : _b2.map((h, idx) => {
            var _a4;
            if (!h) return null;
            const rate = getRateThoughHoursIdx(
              idx,
              baseItem == null ? void 0 : baseItem.isHalfdayHours
            );
            const applied = rateHere;
            const people = (groupedItems == null ? void 0 : groupedItems.length) || 1;
            const totalHours = idx == 0 ? hours : h;
            const totalPositionRate = idx != 5 ? idx == 0 ? getFullTimeEstimate2({
              totalHours,
              rate: rate * applied * people
            }) : h * rate * applied * people : h;
            return {
              appliedRate: idx == 5 ? null : rate * applied,
              description: getDescriptionThoughHoursIdxInvoice(
                idx,
                (baseItem == null ? void 0 : baseItem.isHalfDayManualOverride) ? baseItem == null ? void 0 : baseItem.isHalfdayHours : hours + otHours + dtHours > ((_a4 = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _a4.halfDayHours) + 1 && (baseItem == null ? void 0 : baseItem.isHalfdayHours) ? false : baseItem == null ? void 0 : baseItem.isHalfdayHours
              ),
              hours: idx == 5 ? 1 : formatNumber(totalHours),
              people,
              estimate: formatNumber(totalPositionRate),
              contractor: baseItem == null ? void 0 : baseItem.contractorName,
              note: baseItem == null ? void 0 : baseItem.notes
            };
          })) == null ? void 0 : _c2.filter(Boolean)
        });
      }).groupBy((item) => {
        return type === "perPosition" ? `${(0, import_dayjs5.default)(item == null ? void 0 : item.startDate).format("YYYY-MM-DD")}-${item == null ? void 0 : item.positionId}` : (0, import_dayjs5.default)(item == null ? void 0 : item.startDate).format("YYYY-MM-DD");
      }).flatMap((groupedByDate) => {
        var _a3;
        const totalEstimate = import_lodash6.default.sumBy(
          groupedByDate,
          (item) => import_lodash6.default.sumBy(item == null ? void 0 : item.subSection, (s) => (s == null ? void 0 : s.estimate) || 0)
        );
        const fDate = (0, import_dayjs5.default)((_a3 = groupedByDate[0]) == null ? void 0 : _a3.timeIn).format("YYYY-MM-DD");
        return [
          ...groupedByDate,
          {
            isSubtotal: true,
            estimate: totalEstimate,
            date: fDate,
            startDate: fDate
          }
        ];
      }).value(),
      subTotalOTDT: sessionOTDT
    });
  });
  const clientData = {
    date: getUniversalDateTimeFormat({
      dateTime: (eventInfo == null ? void 0 : eventInfo.date) || (0, import_dayjs5.default)().toDate()
    }),
    time: (0, import_dayjs5.default)((eventInfo == null ? void 0 : eventInfo.date) || /* @__PURE__ */ new Date()).format("hh:mm A"),
    timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
    recipient: (_i = contactInfo == null ? void 0 : contactInfo.recipient) != null ? _i : getRecipient({ eventInfo }),
    event: eventInfo == null ? void 0 : eventInfo.eventName,
    email: contactInfo == null ? void 0 : contactInfo.email,
    phone: contactInfo == null ? void 0 : contactInfo.mobile,
    poNumber: contactInfo == null ? void 0 : contactInfo.poNumber,
    invoiceNumber: contactInfo == null ? void 0 : contactInfo.invoiceNumber
  };
  let totalOtDt = 0;
  (_j = Object.entries(positionOtAndDt)) == null ? void 0 : _j.forEach(([key, value]) => {
    totalOtDt += parseFloat(value == null ? void 0 : value.overTimeEstimate);
  });
  let sessionTotalsFullTime = 0;
  (_k = Object.entries(sessionFullTimeTotal)) == null ? void 0 : _k.forEach(([key, value]) => {
    sessionTotalsFullTime += parseFloat(value) + parseFloat(sessionTotalsExcOtDt == null ? void 0 : sessionTotalsExcOtDt[key]);
  });
  let travelTotal = 0;
  (_l = Object.entries(positionOtAndDt)) == null ? void 0 : _l.forEach(([key, value]) => {
    travelTotal += parseFloat(value == null ? void 0 : value.travelAmount);
  });
  const estimate = {
    otdt: parseFloat(totalOtDt).toFixed(2),
    excludingOTDT: parseFloat(sessionTotalsFullTime - totalOtDt).toFixed(2),
    estimateName: config == null ? void 0 : config.estimateName,
    generationTime: ((_n = contactInfo == null ? void 0 : contactInfo.generationTime) != null ? _n : (_m = (0, import_dayjs5.default)(config == null ? void 0 : config.invoiceGeneratedOn)) == null ? void 0 : _m.isValid()) ? getUniversalDateWithTimeFormat({
      dateTime: config == null ? void 0 : config.invoiceGeneratedOn
    }) : (_o = (0, import_dayjs5.default)((config == null ? void 0 : config.invoiceGeneratedOn) || /* @__PURE__ */ new Date())) == null ? void 0 : _o.format(
      "ddd MM/DD/YYYY [at] hh:mm a"
    ),
    creationTime: config == null ? void 0 : config.invoiceGeneratedOn
  };
  let reimbursementRows = (0, import_lodash6.default)(reimAmount).flatMap("reimbursements").groupBy(
    (item) => (item == null ? void 0 : item.reImbursementCategoryType) || (item == null ? void 0 : item.reImbursementType)
  ).map((items, categoryType) => ({
    category: categoryType,
    amount: import_lodash6.default.sumBy(items, "totalApprovedAmount")
  })).value();
  const reimbursementAmount = reimbursementRows == null ? void 0 : reimbursementRows.reduce(
    (acc, r) => acc + (r == null ? void 0 : r.amount),
    0
  );
  let reImbursementTotalAmount = getReimbursementCategoryTotals({
    reimbursements
  });
  let deductionTotalAmount = getDeductionCategoryTotals({
    deductions
  });
  let nonTaxableChargesTotalAmount = getNonTaxableCategoryTotals({
    nonTaxableCharges
  });
  let taxAmount = parseFloat(
    parseFloat((_p = eventInfo == null ? void 0 : eventInfo.tax) == null ? void 0 : _p.taxValue) / 100 * (parseFloat(estimate == null ? void 0 : estimate.otdt) + parseFloat(estimate == null ? void 0 : estimate.excludingOTDT) + parseFloat(mealPenaltyTotal) + parseFloat(
      (reimbursements == null ? void 0 : reimbursements.length) > 0 ? reImbursementTotalAmount == null ? void 0 : reImbursementTotalAmount.grandTotalAmount : reimbursementAmount
    ) - parseFloat((deductionTotalAmount == null ? void 0 : deductionTotalAmount.grandTotalAmount) + travelTotal))
  ).toFixed(2);
  const newTax = {
    name: (_q = eventInfo == null ? void 0 : eventInfo.tax) == null ? void 0 : _q.taxName,
    percentage: (_r = eventInfo == null ? void 0 : eventInfo.tax) == null ? void 0 : _r.taxValue,
    taxAmount
  };
  const grandTotal = parseFloat(taxAmount) + parseFloat(estimate == null ? void 0 : estimate.otdt) + parseFloat(estimate == null ? void 0 : estimate.excludingOTDT) + travelTotal + parseFloat(mealPenaltyTotal) + parseFloat(
    (reimbursements == null ? void 0 : reimbursements.length) > 0 ? reImbursementTotalAmount == null ? void 0 : reImbursementTotalAmount.grandTotalAmount : reimbursementAmount
  ) - parseFloat(deductionTotalAmount == null ? void 0 : deductionTotalAmount.grandTotalAmount) + parseFloat(nonTaxableChargesTotalAmount == null ? void 0 : nonTaxableChargesTotalAmount.grandTotalAmount);
  return {
    sessions: sessionData,
    client: clientData,
    terms: newTerms,
    tax: newTax,
    grandTotal: parseFloat(grandTotal).toFixed(2),
    estimate,
    pdfName: `${eventInfo == null ? void 0 : eventInfo.eventName}-Invoice`,
    type,
    reimbursementRows: (reimbursements == null ? void 0 : reimbursements.length) > 0 ? reImbursementTotalAmount == null ? void 0 : reImbursementTotalAmount.categoryTotal : reimbursementRows,
    deductionRows: deductionTotalAmount == null ? void 0 : deductionTotalAmount.categoryTotal,
    nonTaxableChargesRows: nonTaxableChargesTotalAmount == null ? void 0 : nonTaxableChargesTotalAmount.categoryTotal,
    invoiceDepositAmount: (contactInfo == null ? void 0 : contactInfo.invoiceDepositAmount) || 0
  };
}

// src/appCalcutions/pdfUtils/pdfObjCreation.js
function generatePdfOfSubmittedEstimate({
  eventInfo,
  sessions,
  positions,
  contactInfo,
  nonTaxableCharges
}) {
  var _a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k, _l, _m, _n, _o;
  let newTerms = {
    halfDay: (_a = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _a.halfDayHours,
    fullDay: (_b = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _b.fullDayHours,
    overTime: (_c = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _c.overTimeHours,
    contractorHourlyRate: (_d = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _d.contractorHourlyRate,
    clientHourlyRate: (_e = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _e.clientHourlyRate,
    clientHalfDayInc: (_f = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _f.clientHalfDayInc,
    contractorHalfDayInc: (_g = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _g.contractorHalfDayInc
  };
  let travelTotal = 0;
  let positionOtAndDt = {};
  let positionEstimate = {};
  (_h = Object.entries(positions)) == null ? void 0 : _h.forEach(([key, value]) => {
    value == null ? void 0 : value.forEach((pos) => {
      var _a2, _b2, _c2, _d2;
      const estimateObj = getObjForEstimateCalculation({
        timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
        pos,
        terms: newTerms,
        appliedRate: (pos == null ? void 0 : pos.estimateAppliedRate) || ((_a2 = pos == null ? void 0 : pos.positionData) == null ? void 0 : _a2.defaultRate)
      });
      positionOtAndDt[pos == null ? void 0 : pos._id] = calcFullAndOtEstimate(estimateObj);
      positionEstimate[pos == null ? void 0 : pos._id] = parseFloat((_b2 = positionOtAndDt == null ? void 0 : positionOtAndDt[pos == null ? void 0 : pos._id]) == null ? void 0 : _b2.overTimeEstimate) + parseFloat((_c2 = positionOtAndDt == null ? void 0 : positionOtAndDt[pos == null ? void 0 : pos._id]) == null ? void 0 : _c2.travelAmount) + parseFloat((_d2 = positionOtAndDt == null ? void 0 : positionOtAndDt[pos == null ? void 0 : pos._id]) == null ? void 0 : _d2.fullTimeEstimate);
    });
  });
  let sessionTotalsExcOtDt = {};
  let sessionFullTimeTotal = {};
  sessions == null ? void 0 : sessions.forEach((session) => {
    var _a2;
    let total = 0;
    let excTotal = 0;
    (_a2 = positions == null ? void 0 : positions[session == null ? void 0 : session._id]) == null ? void 0 : _a2.forEach((pos) => {
      var _a3, _b2;
      total += ((_a3 = positionOtAndDt[pos == null ? void 0 : pos._id]) == null ? void 0 : _a3.overTimeEstimate) || 0;
      excTotal += ((_b2 = positionOtAndDt[pos == null ? void 0 : pos._id]) == null ? void 0 : _b2.fullTimeEstimate) || 0;
    });
    sessionTotalsExcOtDt[session == null ? void 0 : session._id] = excTotal;
    sessionFullTimeTotal[session == null ? void 0 : session._id] = total;
  });
  const sessionData = sessions == null ? void 0 : sessions.map((sItem) => {
    var _a2, _b2;
    let sessionOTDT = 0;
    return __spreadProps(__spreadValues({}, sItem), {
      subTotal: (_a2 = sessionTotalsExcOtDt == null ? void 0 : sessionTotalsExcOtDt[sItem == null ? void 0 : sItem._id]) == null ? void 0 : _a2.toFixed(2).toString(),
      positions: (_b2 = import_lodash7.default.chain(positions == null ? void 0 : positions[sItem == null ? void 0 : sItem._id]).groupBy((p) => {
        var _a3, _b3, _c2, _d2, _e2;
        const rate = (p == null ? void 0 : p.estimateAppliedRate) || ((_a3 = p == null ? void 0 : p.positionData) == null ? void 0 : _a3.defaultRate);
        const { overT, hours, otHours, dtHours, travelAmount } = calcFullAndOtEstimate(
          getObjForEstimateCalculation({
            timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
            pos: p,
            terms: newTerms,
            appliedRate: rate,
            hourlyRate: (0, import_lodash7.isUndefined)((_b3 = p == null ? void 0 : p.positionTerms) == null ? void 0 : _b3.clientHourlyRate) ? newTerms == null ? void 0 : newTerms.clientHourlyRate : (_c2 = p == null ? void 0 : p.positionTerms) == null ? void 0 : _c2.clientHourlyRate
          })
        ) || {};
        travelTotal += travelAmount;
        return [
          (p == null ? void 0 : p.positionId) || ((_d2 = p == null ? void 0 : p.positionData) == null ? void 0 : _d2._id),
          (_e2 = (0, import_dayjs6.default)(p == null ? void 0 : p.startDate)) == null ? void 0 : _e2.format("YYYY-MM-DD"),
          overT,
          hours,
          otHours,
          dtHours,
          p == null ? void 0 : p.isHalfdayHours,
          rate,
          travelAmount,
          ...(p == null ? void 0 : p.timeIn) && (p == null ? void 0 : p.timeOut) ? [p == null ? void 0 : p.timeIn, p == null ? void 0 : p.timeOut] : [p == null ? void 0 : p.numberOfHours]
        ].join("_");
      }).map((groupedItems) => {
        var _a3, _b3, _c2, _d2, _e2;
        sessionOTDT += import_lodash7.default.sumBy(
          groupedItems,
          (item) => {
            var _a4;
            return ((_a4 = positionOtAndDt == null ? void 0 : positionOtAndDt[item == null ? void 0 : item._id]) == null ? void 0 : _a4.overTimeEstimate) || 0;
          }
        );
        const baseItem = groupedItems == null ? void 0 : groupedItems[0];
        const rateHere = (baseItem == null ? void 0 : baseItem.estimateAppliedRate) || ((_a3 = baseItem == null ? void 0 : baseItem.positionData) == null ? void 0 : _a3.defaultRate);
        const { overT, hours, otHours, dtHours, travelAmount } = calcFullAndOtEstimate(
          getObjForEstimateCalculation({
            timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
            pos: baseItem,
            terms: newTerms,
            appliedRate: rateHere,
            hourlyRate: (0, import_lodash7.isUndefined)(
              (_b3 = baseItem == null ? void 0 : baseItem.positionTerms) == null ? void 0 : _b3.clientHourlyRate
            ) ? newTerms == null ? void 0 : newTerms.clientHourlyRate : (_c2 = baseItem == null ? void 0 : baseItem.positionTerms) == null ? void 0 : _c2.clientHourlyRate
          })
        ) || {};
        return __spreadProps(__spreadValues({}, baseItem), {
          subSection: (_e2 = (_d2 = [hours, overT, otHours, dtHours, null, travelAmount]) == null ? void 0 : _d2.map((h, idx) => {
            if (!h) return null;
            const rate = getRateThoughHoursIdx(
              idx,
              baseItem == null ? void 0 : baseItem.isHalfdayHours
            );
            const applied = rateHere;
            const people = (groupedItems == null ? void 0 : groupedItems.length) || 1;
            const totalHours = idx == 0 ? hours + overT : idx == 5 ? 1 : h;
            const totalFullEstimate = idx == 0 ? getFullTimeEstimate2({
              totalHours,
              rate: rate * applied * people
            }) : idx == 5 ? h : h * rate * applied * people;
            return {
              appliedRate: idx == 5 ? h : rate * applied,
              description: getDescriptionThoughHoursIdx(
                idx,
                baseItem == null ? void 0 : baseItem.isHalfdayHours
              ),
              hours: totalHours,
              people,
              estimate: totalFullEstimate,
              isTravel: idx == 5
            };
          })) == null ? void 0 : _e2.filter(Boolean)
        });
      })) == null ? void 0 : _b2.value(),
      subTotalOTDT: sessionOTDT
    });
  });
  const clientData = {
    date: getUniversalDateTimeFormat({
      dateTime: (eventInfo == null ? void 0 : eventInfo.date) || (0, import_dayjs6.default)().toDate()
    }),
    time: ((_i = (0, import_dayjs6.default)(eventInfo == null ? void 0 : eventInfo.date)) == null ? void 0 : _i.isValid()) ? getUniversalTimeFormat({ dateTime: eventInfo == null ? void 0 : eventInfo.date }) : (0, import_dayjs6.default)(/* @__PURE__ */ new Date()).format("hh:mm A"),
    recipient: (_j = contactInfo == null ? void 0 : contactInfo.recipient) != null ? _j : getRecipient({ eventInfo }),
    timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
    event: eventInfo == null ? void 0 : eventInfo.eventName,
    email: contactInfo == null ? void 0 : contactInfo.email,
    phone: contactInfo == null ? void 0 : contactInfo.mobile,
    poNumber: contactInfo == null ? void 0 : contactInfo.poNumber,
    estimateNumber: contactInfo == null ? void 0 : contactInfo.estimateNumber
  };
  let totalOtDt = 0;
  (_k = Object.entries(positionOtAndDt)) == null ? void 0 : _k.forEach(([key, value]) => {
    totalOtDt += parseFloat(value == null ? void 0 : value.overTimeEstimate);
  });
  let sessionTotalsFullTime = 0;
  (_l = Object.entries(sessionFullTimeTotal)) == null ? void 0 : _l.forEach(([key, value]) => {
    sessionTotalsFullTime += parseFloat(value) + parseFloat(sessionTotalsExcOtDt == null ? void 0 : sessionTotalsExcOtDt[key]);
  });
  const estimate = {
    otdt: parseFloat(totalOtDt).toFixed(2),
    excludingOTDT: parseFloat(sessionTotalsFullTime - totalOtDt).toFixed(2),
    travelTotal
  };
  let taxAmount = parseFloat(
    parseFloat((_m = eventInfo == null ? void 0 : eventInfo.tax) == null ? void 0 : _m.taxValue) / 100 * (parseFloat(estimate == null ? void 0 : estimate.otdt) + parseFloat(estimate == null ? void 0 : estimate.excludingOTDT))
  ).toFixed(2);
  const newTax = {
    name: (_n = eventInfo == null ? void 0 : eventInfo.tax) == null ? void 0 : _n.taxName,
    percentage: (_o = eventInfo == null ? void 0 : eventInfo.tax) == null ? void 0 : _o.taxValue,
    taxAmount
  };
  const nonTaxableTotals = getNonTaxableCategoryTotals({ nonTaxableCharges });
  const grandTotal = parseFloat(taxAmount) + parseFloat(estimate == null ? void 0 : estimate.otdt) + (estimate == null ? void 0 : estimate.travelTotal) + parseFloat(estimate == null ? void 0 : estimate.excludingOTDT) + (nonTaxableTotals == null ? void 0 : nonTaxableTotals.grandTotalAmount);
  return {
    sessions: sessionData,
    client: clientData,
    terms: newTerms,
    tax: newTax,
    grandTotal: parseFloat(grandTotal).toFixed(2),
    estimate,
    nonTaxableRows: nonTaxableTotals == null ? void 0 : nonTaxableTotals.categoryTotal,
    pdfName: `${eventInfo == null ? void 0 : eventInfo.eventName} Estimate`
  };
}
function generatePdfOfSubmittedDepositInvoice({
  eventInfo,
  sessions,
  positions,
  contactInfo,
  nonTaxableCharges
}) {
  var _a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k, _l, _m, _n, _o, _p;
  let travelTotal = 0;
  let newTerms = {
    halfDay: (_a = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _a.halfDayHours,
    fullDay: (_b = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _b.fullDayHours,
    overTime: (_c = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _c.overTimeHours,
    contractorHourlyRate: (_d = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _d.contractorHourlyRate,
    clientHourlyRate: (_e = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _e.clientHourlyRate,
    clientHalfDayInc: (_f = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _f.clientHalfDayInc,
    contractorHalfDayInc: (_g = eventInfo == null ? void 0 : eventInfo.terms) == null ? void 0 : _g.contractorHalfDayInc
  };
  const depositInvoiceRatio = (contactInfo == null ? void 0 : contactInfo.depositAmount) ? (_i = parseFloat(
    ((_h = parseFloat(contactInfo == null ? void 0 : contactInfo.depositAmount)) == null ? void 0 : _h.toFixed(2)) / 100
  )) == null ? void 0 : _i.toFixed(2) : 0.5;
  let positionOtAndDt = {};
  let positionEstimate = {};
  (_j = Object.entries(positions)) == null ? void 0 : _j.forEach(([key, value]) => {
    value == null ? void 0 : value.forEach((pos) => {
      var _a2, _b2, _c2, _d2, _e2;
      const estimateObj = getObjForEstimateCalculation({
        timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
        pos,
        terms: newTerms,
        appliedRate: (pos == null ? void 0 : pos.estimateAppliedRate) || ((_a2 = pos == null ? void 0 : pos.positionData) == null ? void 0 : _a2.defaultRate),
        hourlyRate: (0, import_lodash7.isUndefined)((_b2 = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _b2.clientHourlyRate) ? newTerms == null ? void 0 : newTerms.clientHourlyRate : (_c2 = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _c2.clientHourlyRate
      });
      positionOtAndDt[pos == null ? void 0 : pos._id] = calcFullAndOtEstimate(estimateObj);
      positionEstimate[pos == null ? void 0 : pos._id] = parseFloat((_d2 = positionOtAndDt == null ? void 0 : positionOtAndDt[pos == null ? void 0 : pos._id]) == null ? void 0 : _d2.overTimeEstimate) + parseFloat((_e2 = positionOtAndDt == null ? void 0 : positionOtAndDt[pos == null ? void 0 : pos._id]) == null ? void 0 : _e2.fullTimeEstimate);
    });
  });
  let sessionTotalsExcOtDt = {};
  let sessionFullTimeTotal = {};
  sessions == null ? void 0 : sessions.forEach((session) => {
    var _a2;
    let total = 0;
    let excTotal = 0;
    (_a2 = positions == null ? void 0 : positions[session == null ? void 0 : session._id]) == null ? void 0 : _a2.forEach((pos) => {
      var _a3, _b2;
      total += ((_a3 = positionOtAndDt[pos == null ? void 0 : pos._id]) == null ? void 0 : _a3.overTimeEstimate) || 0;
      excTotal += ((_b2 = positionOtAndDt[pos == null ? void 0 : pos._id]) == null ? void 0 : _b2.fullTimeEstimate) || 0;
    });
    sessionTotalsExcOtDt[session == null ? void 0 : session._id] = excTotal;
    sessionFullTimeTotal[session == null ? void 0 : session._id] = total;
  });
  const sessionData = sessions == null ? void 0 : sessions.map((sItem) => {
    var _a2, _b2;
    let sessionOTDT = 0;
    return __spreadProps(__spreadValues({}, sItem), {
      subTotal: (_a2 = sessionTotalsExcOtDt == null ? void 0 : sessionTotalsExcOtDt[sItem == null ? void 0 : sItem._id]) == null ? void 0 : _a2.toFixed(2).toString(),
      positions: (_b2 = import_lodash7.default.chain(positions == null ? void 0 : positions[sItem == null ? void 0 : sItem._id]).groupBy((p) => {
        var _a3, _b3, _c2, _d2, _e2;
        const rate = (p == null ? void 0 : p.estimateAppliedRate) || ((_a3 = p == null ? void 0 : p.positionData) == null ? void 0 : _a3.defaultRate);
        const { overT, hours, otHours, dtHours, travelAmount } = calcFullAndOtEstimate(
          getObjForEstimateCalculation({
            timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
            pos: p,
            terms: newTerms,
            appliedRate: rate,
            hourlyRate: (0, import_lodash7.isUndefined)((_b3 = p == null ? void 0 : p.positionTerms) == null ? void 0 : _b3.clientHourlyRate) ? newTerms == null ? void 0 : newTerms.clientHourlyRate : (_c2 = p == null ? void 0 : p.positionTerms) == null ? void 0 : _c2.clientHourlyRate
          })
        ) || {};
        travelTotal += travelAmount;
        return [
          (p == null ? void 0 : p.positionId) || ((_d2 = p == null ? void 0 : p.positionData) == null ? void 0 : _d2._id),
          (_e2 = (0, import_dayjs6.default)(p == null ? void 0 : p.startDate)) == null ? void 0 : _e2.format("YYYY-MM-DD"),
          overT,
          hours,
          otHours,
          dtHours,
          p == null ? void 0 : p.isHalfdayHours,
          rate,
          travelAmount,
          ...(p == null ? void 0 : p.timeIn) && (p == null ? void 0 : p.timeOut) ? [p == null ? void 0 : p.timeIn, p == null ? void 0 : p.timeOut] : [p == null ? void 0 : p.numberOfHours]
        ].join("_");
      }).map((groupedItems) => {
        var _a3, _b3, _c2, _d2, _e2;
        sessionOTDT += import_lodash7.default.sumBy(
          groupedItems,
          (item) => {
            var _a4;
            return ((_a4 = positionOtAndDt == null ? void 0 : positionOtAndDt[item == null ? void 0 : item._id]) == null ? void 0 : _a4.overTimeEstimate) || 0;
          }
        );
        const baseItem = groupedItems == null ? void 0 : groupedItems[0];
        const rateHere = (baseItem == null ? void 0 : baseItem.estimateAppliedRate) || ((_a3 = baseItem == null ? void 0 : baseItem.positionData) == null ? void 0 : _a3.defaultRate);
        const { overT, hours, otHours, dtHours, travelAmount } = calcFullAndOtEstimate(
          getObjForEstimateCalculation({
            timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
            pos: baseItem,
            terms: newTerms,
            appliedRate: rateHere,
            hourlyRate: (0, import_lodash7.isUndefined)(
              (_b3 = baseItem == null ? void 0 : baseItem.positionTerms) == null ? void 0 : _b3.clientHourlyRate
            ) ? newTerms == null ? void 0 : newTerms.clientHourlyRate : (_c2 = baseItem == null ? void 0 : baseItem.positionTerms) == null ? void 0 : _c2.clientHourlyRate
          })
        ) || {};
        const subSection = (_e2 = (_d2 = [
          hours,
          overT,
          otHours,
          dtHours,
          null,
          travelAmount
        ]) == null ? void 0 : _d2.map((h, idx) => {
          if (!h) return null;
          const rate = getRateThoughHoursIdx(idx, baseItem == null ? void 0 : baseItem.isHalfdayHours);
          const applied = rateHere;
          const people = (groupedItems == null ? void 0 : groupedItems.length) || 1;
          const totalHours = idx == 0 ? hours + overT : idx == 5 ? 1 : h;
          const totalFullEstimate = idx == 0 ? getFullTimeEstimate2({
            totalHours,
            rate: rate * applied * people
          }) : idx == 5 ? h : h * rate * applied * people;
          return {
            appliedRate: idx == 5 ? h : rate * applied,
            description: getDescriptionThoughHoursIdx(
              idx,
              baseItem == null ? void 0 : baseItem.isHalfdayHours
            ),
            hours: totalHours,
            people,
            estimate: totalFullEstimate,
            isTravel: idx == 5
          };
        })) == null ? void 0 : _e2.filter(Boolean);
        return __spreadProps(__spreadValues({}, baseItem), {
          subSection,
          depositAmount: roundOffValue(
            subSection == null ? void 0 : subSection.reduce((acc, pos) => acc + (pos == null ? void 0 : pos.estimate), 0)
          ) * depositInvoiceRatio
        });
      })) == null ? void 0 : _b2.value(),
      subTotalOTDT: sessionOTDT
    });
  });
  const clientData = {
    date: getUniversalDateTimeFormat({
      dateTime: (eventInfo == null ? void 0 : eventInfo.date) || (0, import_dayjs6.default)().toDate()
    }),
    time: ((_k = (0, import_dayjs6.default)(eventInfo == null ? void 0 : eventInfo.date)) == null ? void 0 : _k.isValid()) ? getUniversalTimeFormat({ dateTime: eventInfo == null ? void 0 : eventInfo.date }) : (0, import_dayjs6.default)(/* @__PURE__ */ new Date()).format("hh:mm A"),
    recipient: (contactInfo == null ? void 0 : contactInfo.recipient) ? contactInfo == null ? void 0 : contactInfo.recipient : (eventInfo == null ? void 0 : eventInfo.userId) && (eventInfo == null ? void 0 : eventInfo.foundClients) ? getRecipient({ eventInfo }) : getRecipientFromObj({ client: contactInfo == null ? void 0 : contactInfo.client }),
    timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
    event: eventInfo == null ? void 0 : eventInfo.eventName,
    email: contactInfo == null ? void 0 : contactInfo.email,
    phone: contactInfo == null ? void 0 : contactInfo.mobile,
    poNumber: contactInfo == null ? void 0 : contactInfo.poNumber,
    estimateNumber: contactInfo == null ? void 0 : contactInfo.estimateNumber,
    depositNumber: contactInfo == null ? void 0 : contactInfo.depositNumber,
    DEPOSIT_AMOUNT: depositInvoiceRatio
  };
  let totalOtDt = 0;
  (_l = Object.entries(positionOtAndDt)) == null ? void 0 : _l.forEach(([key, value]) => {
    totalOtDt += parseFloat(value == null ? void 0 : value.overTimeEstimate);
  });
  let sessionTotalsFullTime = 0;
  (_m = Object.entries(sessionFullTimeTotal)) == null ? void 0 : _m.forEach(([key, value]) => {
    sessionTotalsFullTime += parseFloat(value) + parseFloat(sessionTotalsExcOtDt == null ? void 0 : sessionTotalsExcOtDt[key]);
  });
  const estimate = {
    otdt: parseFloat(totalOtDt).toFixed(2),
    excludingOTDT: parseFloat(sessionTotalsFullTime - totalOtDt).toFixed(2),
    travelTotal
  };
  let taxAmount = parseFloat(
    parseFloat((_n = eventInfo == null ? void 0 : eventInfo.tax) == null ? void 0 : _n.taxValue) / 100 * (parseFloat(estimate == null ? void 0 : estimate.otdt) + parseFloat(estimate == null ? void 0 : estimate.excludingOTDT))
  ).toFixed(2);
  const newTax = {
    name: (_o = eventInfo == null ? void 0 : eventInfo.tax) == null ? void 0 : _o.taxName,
    percentage: (_p = eventInfo == null ? void 0 : eventInfo.tax) == null ? void 0 : _p.taxValue,
    taxAmount
  };
  const nonTaxableTotals = getNonTaxableCategoryTotals({ nonTaxableCharges });
  const grandTotal = parseFloat(taxAmount) + parseFloat(estimate == null ? void 0 : estimate.otdt) + travelTotal + parseFloat(estimate == null ? void 0 : estimate.excludingOTDT) + (nonTaxableTotals == null ? void 0 : nonTaxableTotals.grandTotalAmount);
  return {
    sessions: sessionData,
    client: clientData,
    terms: newTerms,
    tax: newTax,
    grandTotal: parseFloat(grandTotal).toFixed(2),
    estimate,
    nonTaxableRows: nonTaxableTotals == null ? void 0 : nonTaxableTotals.categoryTotal,
    depositGrandTotal: grandTotal * depositInvoiceRatio,
    pdfName: `${eventInfo == null ? void 0 : eventInfo.eventName} Deposit Invoice`
  };
}
var invoicePDFGeneration = ({
  eventInfo,
  sessions,
  positions,
  contactInfo,
  config,
  type,
  reimAmount,
  reimbursements,
  deductions,
  nonTaxableCharges
}) => {
  return generatePDFOFInvoice(
    getInvoiceRows({
      eventInfo,
      sessions,
      positions,
      contactInfo,
      config,
      type,
      reimAmount,
      reimbursements,
      deductions,
      nonTaxableCharges
    })
  );
};
// Annotate the CommonJS export names for ESM import in node:
0 && (module.exports = {
  generatePdfOfSubmittedDepositInvoice,
  generatePdfOfSubmittedEstimate,
  invoicePDFGeneration
});
//# sourceMappingURL=pdfObjCreation.cjs.map