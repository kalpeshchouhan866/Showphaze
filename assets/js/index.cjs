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

// src/appCalcutions/index.js
var index_exports = {};
__export(index_exports, {
  ADJUSTMENT_TYPES: () => ADJUSTMENT_TYPES,
  REIMBURSEMNET_STATUS: () => REIMBURSEMNET_STATUS,
  TRAVEL_DAYS: () => TRAVEL_DAYS,
  TRAVEL_DAYS_VALUE_LABELS: () => TRAVEL_DAYS_VALUE_LABELS,
  calcEstimate: () => calcEstimate,
  calcEstimateCalifornia: () => calcEstimateCalifornia,
  calcEstimateForCaliforniaPO: () => calcEstimateForCaliforniaPO,
  calcEstimateForInvoice: () => calcEstimateForInvoice,
  calcEstimateForPO: () => calcEstimateForPO,
  calcFullAndOtEstimate: () => calcFullAndOtEstimate,
  calculateBreakHours: () => calculateBreakHours,
  combinePosAndEventTerms: () => combinePosAndEventTerms,
  convertFromUTCToGivenTimezone: () => convertFromUTCToGivenTimezone2,
  convertPositionTerms: () => convertPositionTerms,
  convertTime: () => convertTime,
  dateRegex: () => dateRegex,
  formatAMPM: () => formatAMPM2,
  formatDateTimeWithTimezone: () => formatDateTimeWithTimezone,
  formatDeductionsGroupedDataForPO: () => formatDeductionsGroupedDataForPO,
  formatNumber: () => formatNumber,
  formatReimbursementGroupedDataForPO: () => formatReimbursementGroupedDataForPO,
  formatValue: () => formatValue,
  generateAccountingCSVString: () => generateAccountingCSVString,
  generateDepositInvoiceCSVStringStep2: () => generateDepositInvoiceCSVStringStep2,
  generateDepositInvoiceCsvStringStep1: () => generateDepositInvoiceCsvStringStep1,
  generateInvoiceCsvString: () => generateInvoiceCsvString,
  generatePDFOFInvoice: () => generatePDFOFInvoice,
  generatePDFOfDepositInvoice: () => generatePDFOfDepositInvoice,
  generatePDFOfEstimate: () => generatePDFOfEstimate,
  generatePdfOfSubmittedDepositInvoice: () => generatePdfOfSubmittedDepositInvoice,
  generatePdfOfSubmittedEstimate: () => generatePdfOfSubmittedEstimate,
  generateSurroundingDates: () => generateSurroundingDates,
  getAbbr: () => getAbbr,
  getAllPositionTerms: () => getAllPositionTerms,
  getBreaks: () => getBreaks,
  getBreaksEstimate: () => getBreaksEstimate,
  getCaliforniaContractorRate: () => getCaliforniaContractorRate,
  getDeductionCategoryTotals: () => getDeductionCategoryTotals,
  getDescriptionThoughHoursIdx: () => getDescriptionThoughHoursIdx,
  getDescriptionThoughHoursIdxInvoice: () => getDescriptionThoughHoursIdxInvoice,
  getFinalTerms: () => getFinalTerms,
  getFullTimeEstimate: () => getFullTimeEstimate2,
  getHalfDayWithDefaultCheck: () => getHalfDayWithDefaultCheck,
  getInvoiceRows: () => getInvoiceRows,
  getNonTaxableCategoryTotals: () => getNonTaxableCategoryTotals,
  getObjForEstimateCalculation: () => getObjForEstimateCalculation,
  getObjForInvoiceCalculation: () => getObjForInvoiceCalculation,
  getObjForPOCalculation: () => getObjForPOCalculation,
  getOverTimeEstimate: () => getOverTimeEstimate2,
  getPOTimeSheetName: () => getPOTimeSheetName,
  getRateThoughHoursIdx: () => getRateThoughHoursIdx,
  getRecipient: () => getRecipient,
  getRecipientFromObj: () => getRecipientFromObj,
  getReimbursementCategoryTotals: () => getReimbursementCategoryTotals,
  getReimbursementStatusTotals: () => getReimbursementStatusTotals,
  getStartAndEndTime: () => getStartAndEndTime,
  getTimeDiff: () => getTimeDiff,
  getTimeDiffOfPositionsOnlyNumberOfHours: () => getTimeDiffOfPositionsOnlyNumberOfHours,
  getTotalOfFreelanceWithNewAdditionalExpense: () => getTotalOfFreelanceWithNewAdditionalExpense,
  getTotalOfFreelancer: () => getTotalOfFreelancer,
  getTravelDaysPay: () => getTravelDaysPay,
  getUTCTimeDifferenceWithDate: () => getUTCTimeDifferenceWithDate2,
  getUniversalDateTimeFormat: () => getUniversalDateTimeFormat,
  getUniversalDateTimeWithTimeForMedia: () => getUniversalDateTimeWithTimeForMedia,
  getUniversalDateWithTimeFormat: () => getUniversalDateWithTimeFormat,
  getUniversalDateWithTimeFormatForChat: () => getUniversalDateWithTimeFormatForChat,
  getUniversalTimeFormat: () => getUniversalTimeFormat,
  groupDeductionsByContractor: () => groupDeductionsByContractor,
  groupNonTaxableChargesByCategoryType: () => groupNonTaxableChargesByCategoryType,
  groupReimbursementsByContractor: () => groupReimbursementsByContractor,
  handleMobileChange: () => handleMobileChange,
  hasOtForCaliforniaEstimate: () => hasOtForCaliforniaEstimate,
  invoicePDFGeneration: () => invoicePDFGeneration,
  isClientAndConPosTermsDiffrent: () => isClientAndConPosTermsDiffrent,
  isContractorDiffForPO: () => isContractorDiffForPO,
  isContractorFieldsAvailable: () => isContractorFieldsAvailable,
  isThirdPartyContractor: () => isThirdPartyContractor,
  isTimeTBD: () => isTimeTBD2,
  phoneNumberFormat: () => phoneNumberFormat,
  roundOffValue: () => roundOffValue,
  roundToNearestHalf: () => roundToNearestHalf
});
module.exports = __toCommonJS(index_exports);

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
var TRAVEL_DAYS_VALUE_LABELS = {
  proceedingPosition: "Proceeding Position",
  followingPosition: "Following Position",
  both: "Both (Proceeding and Following Position)",
  fullDay: "Full Day",
  halfDay: "Half Day",
  custom: "Custom Amount",
  perDay: "Per Day",
  lumpSum: "Lump Sum",
  contractor: "Contractor Only",
  customer: "Customer Only"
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
var getUniversalDateTimeWithTimeForMedia = ({ dateTime }) => {
  if (dateTime) {
    let formatted = (0, import_dayjs3.default)(dateTime).format("ddd M/D/YYYY hh:mm a");
    formatted = formatted.replace(" am", "am").replace(" pm", "pm");
    return formatted;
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
var getUniversalDateWithTimeFormatForChat = ({ dateTime }) => {
  var _a, _b, _c;
  if (dateTime) {
    const timezone2 = (_a = (0, import_dayjs3.default)(dateTime)) == null ? void 0 : _a.format("zzz");
    return `${(_c = (_b = (0, import_dayjs3.default)(dateTime)) == null ? void 0 : _b.format) == null ? void 0 : _c.call(_b, "hh:mm a, MM/DD/YY")}`;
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
var generateSurroundingDates = (baseDate, n, options = { includeBefore: true, includeAfter: true }) => {
  const result = [];
  const { includeBefore, includeAfter } = options;
  if (includeBefore) {
    for (let i = n; i >= 1; i--) {
      result.push((0, import_dayjs3.default)(baseDate).subtract(i, "day").format("YYYY-MM-DD"));
    }
  }
  if (includeAfter) {
    for (let i = 1; i <= n; i++) {
      result.push((0, import_dayjs3.default)(baseDate).add(i, "day").format("YYYY-MM-DD"));
    }
  }
  return result;
};
var convertFromUTCToGivenTimezone2 = ({ dateStr, timezone: timezone2 }) => {
  var _a, _b, _c;
  let returnVal = "";
  const utcDateTime = import_luxon3.DateTime.fromISO(dateStr, { zone: "UTC" });
  const localDateTime = utcDateTime.setZone(timezone2);
  const splittedDate = (_a = localDateTime == null ? void 0 : localDateTime.toISO()) == null ? void 0 : _a.split("T");
  const time = (_c = (_b = splittedDate == null ? void 0 : splittedDate[1]) == null ? void 0 : _b.split("-")) == null ? void 0 : _c[0];
  returnVal = (splittedDate == null ? void 0 : splittedDate[0]) + "T" + time;
  return returnVal;
};
var formatAMPM2 = (date) => {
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
var formatDateTimeWithTimezone = (dateString) => {
  if (!dateString) return "";
  const formattedDate = (0, import_dayjs3.default)(dateString).format("D MMM, h:mm a");
  const timezone2 = (0, import_dayjs3.default)(dateString).format("zzz");
  const timezoneAbbr = getAbbr(timezone2);
  return `${formattedDate} (${timezoneAbbr})`;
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
  const timePart = (_d = time == null ? void 0 : time.split("+")) == null ? void 0 : _d[0];

  // Remove 'Z' if present in timePart
  const cleanTimePart = (_e = timePart == null ? void 0 : timePart.replace(/Z$/, '')) != null ? _e : '';

  returnVal = (splittedDate == null ? void 0 : splittedDate[0]) + "T" + cleanTimePart;

  // Only add 'Z' if not already ending with 'Z'
  if (returnVal && !returnVal.endsWith("Z")) {
    returnVal += "Z";
  }
  // console.log("helllooconvertTime-returnVal", { returnVal })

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
  const formattedInput = input.replace(/\D/g, "").replace(/(\d{1,3})(\d{1,3})?(\d{1,4})?/, function (_5, p1, p2, p3) {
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

// src/appCalcutions/calculation.js
var import_lodash3 = require("lodash");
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

// src/appCalcutions/calcLayoutUtils.js
function formatValue(value) {
  try {
    if (value == null || isNaN(value)) throw new Error("Invalid input");
    let num = typeof value === "string" ? parseFloat(value) : value;
    if (isNaN(num)) throw new Error("Invalid number");
    num = Math.round(num * 10) / 10;
    return Number.isInteger(num) ? num.toString() : num.toFixed(1);
  } catch (e) {
    return "";
  }
}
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
function getTimeDiffOfPositionsOnlyNumberOfHours({
  pos,
  eventInfo,
  terms
}) {
  if (isTimeTBD2(pos == null ? void 0 : pos.timeIn) || isTimeTBD2(pos == null ? void 0 : pos.timeOut))
    return pos == null ? void 0 : pos.numberOfHours;
  else {
    const { timeDiff } = getTimeDiff(
      convertTime({ dateStr: pos == null ? void 0 : pos.timeIn, timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone }),
      convertTime({
        dateStr: pos == null ? void 0 : pos.timeOut,
        timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone
      }),
      {
        halfDay: terms == null ? void 0 : terms.halfDay,
        fullDay: terms == null ? void 0 : terms.fullDay,
        overTime: terms == null ? void 0 : terms.overTime
      }
    );
    return timeDiff;
  }
}

// src/appCalcutions/calcObjGenerator.js
var import_lodash4 = require("lodash");
var getUndefineOrOriginalValue = ({ value, isPrefill }) => {
  return isPrefill ? value : value || "0";
};
var convertPositionTerms = ({ position }) => {
  var _a, _b, _c, _d, _e, _f, _g, _h, _i, _j;
  return {
    halfDay: !(0, import_lodash4.isUndefined)((_a = position == null ? void 0 : position.positionTerms) == null ? void 0 : _a.halfDayHours) ? (_b = position == null ? void 0 : position.positionTerms) == null ? void 0 : _b.halfDayHours : 0,
    fullDay: !(0, import_lodash4.isUndefined)((_c = position == null ? void 0 : position.positionTerms) == null ? void 0 : _c.fullDayHours) ? (_d = position == null ? void 0 : position.positionTerms) == null ? void 0 : _d.fullDayHours : 0,
    overTime: !(0, import_lodash4.isUndefined)((_e = position == null ? void 0 : position.positionTerms) == null ? void 0 : _e.overTimeHours) ? (_f = position == null ? void 0 : position.positionTerms) == null ? void 0 : _f.overTimeHours : 0,
    contractorHourlyRate: !(0, import_lodash4.isUndefined)(
      (_g = position == null ? void 0 : position.positionTerms) == null ? void 0 : _g.contractorHourlyRate
    ) ? (_h = position == null ? void 0 : position.positionTerms) == null ? void 0 : _h.contractorHourlyRate : false,
    clientHourlyRate: !(0, import_lodash4.isUndefined)((_i = position == null ? void 0 : position.positionTerms) == null ? void 0 : _i.clientHourlyRate) ? (_j = position == null ? void 0 : position.positionTerms) == null ? void 0 : _j.clientHourlyRate : false
  };
};
var getFinalTerms = ({ position, eventTerms, isClient = true }) => {
  var _a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k, _l, _m, _n, _o, _p;
  if (isClient && ((_a = position == null ? void 0 : position.positionTerms) == null ? void 0 : _a.termsForClient) || !isClient && ((_b = position == null ? void 0 : position.positionTerms) == null ? void 0 : _b.termsForContractor)) {
    return {
      halfDay: !(0, import_lodash4.isUndefined)((_c = position == null ? void 0 : position.positionTerms) == null ? void 0 : _c.halfDayHours) ? (_d = position == null ? void 0 : position.positionTerms) == null ? void 0 : _d.halfDayHours : (eventTerms == null ? void 0 : eventTerms.halfDayHours) || (eventTerms == null ? void 0 : eventTerms.halfDay),
      fullDay: !(0, import_lodash4.isUndefined)((_e = position == null ? void 0 : position.positionTerms) == null ? void 0 : _e.fullDayHours) ? (_f = position == null ? void 0 : position.positionTerms) == null ? void 0 : _f.fullDayHours : (eventTerms == null ? void 0 : eventTerms.fullDayHours) || (eventTerms == null ? void 0 : eventTerms.fullDay),
      overTime: !(0, import_lodash4.isUndefined)((_g = position == null ? void 0 : position.positionTerms) == null ? void 0 : _g.overTimeHours) ? (_h = position == null ? void 0 : position.positionTerms) == null ? void 0 : _h.overTimeHours : (eventTerms == null ? void 0 : eventTerms.overTimeHours) || (eventTerms == null ? void 0 : eventTerms.overTime),
      contractorHourlyRate: !(0, import_lodash4.isUndefined)(
        (_i = position == null ? void 0 : position.positionTerms) == null ? void 0 : _i.contractorHourlyRate
      ) ? (_j = position == null ? void 0 : position.positionTerms) == null ? void 0 : _j.contractorHourlyRate : eventTerms == null ? void 0 : eventTerms.contractorHourlyRate,
      clientHourlyRate: !(0, import_lodash4.isUndefined)((_k = position == null ? void 0 : position.positionTerms) == null ? void 0 : _k.clientHourlyRate) ? (_l = position == null ? void 0 : position.positionTerms) == null ? void 0 : _l.clientHourlyRate : eventTerms == null ? void 0 : eventTerms.clientHourlyRate,
      clientHalfDayInc: !(0, import_lodash4.isUndefined)((_m = position == null ? void 0 : position.positionTerms) == null ? void 0 : _m.clientHalfDayInc) ? (_n = position == null ? void 0 : position.positionTerms) == null ? void 0 : _n.clientHalfDayInc : eventTerms == null ? void 0 : eventTerms.clientHalfDayInc,
      contractorHalfDayInc: !(0, import_lodash4.isUndefined)(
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
var combinePosAndEventTerms = ({ position, eventTerms }) => {
  var _a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k, _l, _m, _n;
  return {
    halfDay: !(0, import_lodash4.isUndefined)((_a = position == null ? void 0 : position.positionTerms) == null ? void 0 : _a.halfDayHours) ? (_b = position == null ? void 0 : position.positionTerms) == null ? void 0 : _b.halfDayHours : (eventTerms == null ? void 0 : eventTerms.halfDayHours) || (eventTerms == null ? void 0 : eventTerms.halfDay),
    fullDay: !(0, import_lodash4.isUndefined)((_c = position == null ? void 0 : position.positionTerms) == null ? void 0 : _c.fullDayHours) ? (_d = position == null ? void 0 : position.positionTerms) == null ? void 0 : _d.fullDayHours : (eventTerms == null ? void 0 : eventTerms.fullDayHours) || (eventTerms == null ? void 0 : eventTerms.fullDay),
    overTime: !(0, import_lodash4.isUndefined)((_e = position == null ? void 0 : position.positionTerms) == null ? void 0 : _e.overTimeHours) ? (_f = position == null ? void 0 : position.positionTerms) == null ? void 0 : _f.overTimeHours : (eventTerms == null ? void 0 : eventTerms.overTimeHours) || (eventTerms == null ? void 0 : eventTerms.overTime),
    contractorHourlyRate: !(0, import_lodash4.isUndefined)(
      (_g = position == null ? void 0 : position.positionTerms) == null ? void 0 : _g.contractorHourlyRate
    ) ? (_h = position == null ? void 0 : position.positionTerms) == null ? void 0 : _h.contractorHourlyRate : eventTerms == null ? void 0 : eventTerms.contractorHourlyRate,
    clientHourlyRate: !(0, import_lodash4.isUndefined)((_i = position == null ? void 0 : position.positionTerms) == null ? void 0 : _i.clientHourlyRate) ? (_j = position == null ? void 0 : position.positionTerms) == null ? void 0 : _j.clientHourlyRate : eventTerms == null ? void 0 : eventTerms.clientHourlyRate,
    clientHalfDayInc: !(0, import_lodash4.isUndefined)((_k = position == null ? void 0 : position.positionTerms) == null ? void 0 : _k.clientHalfDayInc) ? (_l = position == null ? void 0 : position.positionTerms) == null ? void 0 : _l.clientHalfDayInc : eventTerms == null ? void 0 : eventTerms.clientHalfDayInc,
    contractorHalfDayInc: !(0, import_lodash4.isUndefined)(
      (_m = position == null ? void 0 : position.positionTerms) == null ? void 0 : _m.contractorHalfDayInc
    ) ? (_n = position == null ? void 0 : position.positionTerms) == null ? void 0 : _n.contractorHalfDayInc : eventTerms == null ? void 0 : eventTerms.contractorHalfDayInc
  };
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
  const halfDayResult = addHalfDay && (pos == null ? void 0 : pos.isHalfdayHours) ? (0, import_lodash4.isUndefined)((_a = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _a[halfDayKey]) ? terms == null ? void 0 : terms[halfDayKey] : (_b = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _b[halfDayKey] : false;
  const hourlyRateResult = (0, import_lodash4.isUndefined)((_c = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _c[hourlyRateKey]) ? terms == null ? void 0 : terms[hourlyRateKey] : (_d = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _d[hourlyRateKey];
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
var getAllPositionTerms = ({ positions }) => {
  var _a;
  let positionObj = {};
  (_a = Object.keys(positions)) == null ? void 0 : _a.forEach((ses) => {
    var _a2;
    (_a2 = positions == null ? void 0 : positions[ses]) == null ? void 0 : _a2.forEach((pos) => {
      if ((0, import_lodash4.isUndefined)(pos == null ? void 0 : pos.positionTerms)) positionObj[pos == null ? void 0 : pos._id] = null;
      else positionObj[pos == null ? void 0 : pos._id] = pos == null ? void 0 : pos.positionTerms;
    });
  });
};
var getObjForPOCalculation = ({
  timezone: timezone2,
  pos,
  addHalfDay = true,
  terms,
  appliedRate,
  isClient = true,
  isContractorDiff = false,
  disableGivenOTDT = false,
  isPrefill = false
}) => {
  var _a, _b, _c, _d, _e;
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
  const halfDayResult = addHalfDay && (pos == null ? void 0 : pos.isHalfdayHours) ? (0, import_lodash4.isUndefined)((_a = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _a[halfDayKey]) ? terms == null ? void 0 : terms[halfDayKey] : (_b = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _b[halfDayKey] : false;
  const hourlyRateResult = (0, import_lodash4.isUndefined)((_c = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _c[hourlyRateKey]) ? terms == null ? void 0 : terms[hourlyRateKey] : (_d = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _d[hourlyRateKey];
  return {
    terms: getHalfDayWithDefaultCheck({
      terms: newTerms,
      halfDay: halfDayResult,
      hourlyRate: hourlyRateResult,
      pos
    }),
    appliedRate,
    data: {
      start: isContractorDiff ? (pos == null ? void 0 : pos.contractorActualStart) || (pos == null ? void 0 : pos.timeIn) : (pos == null ? void 0 : pos.actualStart) || (pos == null ? void 0 : pos.timeIn),
      end: isContractorDiff ? (pos == null ? void 0 : pos.contractorActualEnd) || (pos == null ? void 0 : pos.timeOut) : (pos == null ? void 0 : pos.actualEnd) || (pos == null ? void 0 : pos.timeOut),
      timezone: timezone2,
      numberOfHours: pos == null ? void 0 : pos.numberOfHours,
      travelDays: pos == null ? void 0 : pos.traveldayId,
      fullDay: newTerms == null ? void 0 : newTerms.fullDay,
      halfDay: newTerms == null ? void 0 : newTerms.halfDay,
      isClient
    },
    breaks: getBreaks(pos, false, isContractorDiff && !isClient),
    isHalfDay: halfDayResult,
    isHourlyRate: hourlyRateResult,
    givenOtAndDt: disableGivenOTDT ? {} : {
      givenOt: getUndefineOrOriginalValue({
        value: isContractorDiff ? pos == null ? void 0 : pos.contractorOT : pos == null ? void 0 : pos.oT,
        isPrefill
      }),
      givenDt: getUndefineOrOriginalValue({
        value: isContractorDiff ? pos == null ? void 0 : pos.contractorDT : pos == null ? void 0 : pos.dT,
        isPrefill
      }),
      givenMOt: getUndefineOrOriginalValue({
        value: isContractorDiff ? pos == null ? void 0 : pos.contractorActualMidnightOT : pos == null ? void 0 : pos.actualMidnightOT,
        isPrefill
      })
    },
    isFullDayPos: (((_e = pos == null ? void 0 : pos.positionData) == null ? void 0 : _e.isFullDay) || (pos == null ? void 0 : pos.isFullDay)) && !halfDayResult && !hourlyRateResult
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
  const halfDayResult = addHalfDay && (pos == null ? void 0 : pos.isHalfdayHours) ? (0, import_lodash4.isUndefined)((_a = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _a[halfDayKey]) ? terms == null ? void 0 : terms[halfDayKey] : (_b = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _b[halfDayKey] : false;
  const hourlyRateResult = (0, import_lodash4.isUndefined)((_c = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _c[hourlyRateKey]) ? terms == null ? void 0 : terms[hourlyRateKey] : (_d = pos == null ? void 0 : pos.positionTerms) == null ? void 0 : _d[hourlyRateKey];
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
var generatePDFOfEstimate = ({
  sessions,
  client,
  terms,
  tax,
  grandTotal,
  estimate,
  pdfName
}) => {
  return null;
};
var generatePDFOfDepositInvoice = ({
  sessions,
  client,
  terms,
  tax,
  grandTotal,
  estimate,
  pdfName
}) => {
  return null;
};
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

// src/appCalcutions/pdfUtils/pdfObjCreation.js
var import_lodash7 = __toESM(require("lodash"), 1);
var import_dayjs6 = __toESM(require("dayjs"), 1);

// src/appCalcutions/table/invoiceTable.js
var import_lodash6 = __toESM(require("lodash"), 1);
var import_dayjs5 = __toESM(require("dayjs"), 1);

// src/appCalcutions/reimbursement/reimb.js
var import_dayjs4 = __toESM(require("dayjs"), 1);
var import_lodash5 = __toESM(require("lodash"), 1);
function groupReimbursementsByContractor({
  reimbursements,
  contractorArr
}) {
  if (!Array.isArray(reimbursements)) return [];
  const contractorMap = import_lodash5.default.keyBy(contractorArr != null ? contractorArr : [], "_id");
  const filtered = reimbursements.filter(
    (r) => !!(r == null ? void 0 : r.contractorId) || !!(r == null ? void 0 : r.positionId)
  );
  const grouped = import_lodash5.default.groupBy(
    filtered,
    (r) => (r == null ? void 0 : r.contractorId) || `pos_${r == null ? void 0 : r.positionId}`
  );
  const rows = Object.entries(grouped).map(([groupKey, items]) => {
    var _a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k;
    let claimedAmount = 0;
    let approvedAmount = 0;
    let pendings = 0;
    let rStatus = "N/A";
    const rTypesSet = /* @__PURE__ */ new Set();
    const positionsSet = /* @__PURE__ */ new Set();
    items == null ? void 0 : items.forEach((r) => {
      var _a2, _b2, _c2, _d2;
      const status = (_a2 = r == null ? void 0 : r.reImbursementStatus) == null ? void 0 : _a2.toLowerCase();
      if (["pending", "accepted"].includes(status) && typeof (r == null ? void 0 : r.claimAmount) === "number") {
        claimedAmount += (_b2 = r == null ? void 0 : r.claimAmount) != null ? _b2 : 0;
      }
      if (status === "accepted" && typeof (r == null ? void 0 : r.approvedAmount) === "number") {
        approvedAmount += (_c2 = r == null ? void 0 : r.approvedAmount) != null ? _c2 : 0;
      }
      if (status === "pending") {
        pendings += 1;
        rStatus = "Pending";
      }
      if (r == null ? void 0 : r.reImbursementType) {
        rTypesSet.add(r.reImbursementType);
      }
      if ((r == null ? void 0 : r.positionName) || (r == null ? void 0 : r.positionStartDate)) {
        const display = `${(_d2 = r == null ? void 0 : r.positionName) != null ? _d2 : "N/A"}${(r == null ? void 0 : r.positionSuffix) ? `-${r == null ? void 0 : r.positionSuffix}` : ""}`;
        if (r == null ? void 0 : r.positionName) {
          positionsSet.add(display);
        }
      }
    });
    if (rStatus === "N/A" && (items == null ? void 0 : items.length) > 0) {
      rStatus = (_b = (_a = items == null ? void 0 : items[items.length - 1]) == null ? void 0 : _a.reImbursementStatus) != null ? _b : "N/A";
    }
    const first = (_c = items == null ? void 0 : items[0]) != null ? _c : {};
    const contractorId = (_d = first == null ? void 0 : first.contractorId) != null ? _d : null;
    const contractorData = contractorId ? (_e = contractorMap == null ? void 0 : contractorMap[contractorId]) != null ? _e : {} : {};
    const statusInfo = import_lodash5.default.groupBy(items != null ? items : [], "reImbursementStatus");
    const positionsArr = Array.from(positionsSet);
    return {
      contractorId,
      contractorName: (_f = contractorData == null ? void 0 : contractorData.name) != null ? _f : null,
      contractorEmail: (_g = contractorData == null ? void 0 : contractorData.email) != null ? _g : null,
      claimedAmount,
      approvedAmount,
      pendings,
      rStatus,
      rType: Array.from(rTypesSet).join(", "),
      reimbursements: items != null ? items : [],
      positionId: (_h = first == null ? void 0 : first.positionId) != null ? _h : null,
      positionName: (_i = first == null ? void 0 : first.positionName) != null ? _i : null,
      positionStartDate: (_j = first == null ? void 0 : first.positionStartDate) != null ? _j : null,
      moreNo: positionsArr.length - 3,
      positionDisplay: positionsArr.length > 3 ? [...positionsArr.slice(0, 3)].join("\n") : positionsArr.join("\n"),
      hoverData: positionsArr.length > 3 ? positionsArr.slice(3) : [],
      sessionId: groupKey,
      statusInfo: (_k = Object.entries(statusInfo != null ? statusInfo : {})) == null ? void 0 : _k.map(([key, value]) => {
        var _a2;
        return `${key}: ${(_a2 = value == null ? void 0 : value.length) != null ? _a2 : 0}`;
      }).join("\n"),
      city: (contractorData == null ? void 0 : contractorData.city) || null,
      state: (contractorData == null ? void 0 : contractorData.state) || null
    };
  });
  return rows;
}
function getReimbursementStatusTotals({ reimbursements }) {
  const groupedData = import_lodash5.default.groupBy(reimbursements, "reImbursementStatus");
  let finalData = {
    approvedAmount: 0,
    claimedAmount: 0,
    pendingAmount: 0
  };
  finalData.pendingAmount = parseFloat(
    import_lodash5.default.sumBy(
      groupedData == null ? void 0 : groupedData[REIMBURSEMNET_STATUS.PENDING],
      (item) => (item == null ? void 0 : item.claimAmount) || 0
    )
  ).toFixed(2);
  finalData.claimedAmount = parseFloat(
    import_lodash5.default.sumBy(reimbursements, (item) => (item == null ? void 0 : item.claimAmount) || 0)
  ).toFixed(2);
  finalData.approvedAmount = parseFloat(
    import_lodash5.default.sumBy(
      groupedData == null ? void 0 : groupedData[REIMBURSEMNET_STATUS.ACCEPTED],
      (item) => (item == null ? void 0 : item.approvedAmount) || 0
    )
  ).toFixed(2);
  return finalData;
}
function groupDeductionsByContractor({ deductions, contractorArr }) {
  if (!Array.isArray(deductions)) return [];
  const contractorMap = import_lodash5.default.keyBy(contractorArr != null ? contractorArr : [], "_id");
  const filtered = deductions.filter(
    (d) => !!(d == null ? void 0 : d.contractorId) || !!(d == null ? void 0 : d.positionId)
  );
  const grouped = import_lodash5.default.groupBy(
    filtered,
    (d) => (d == null ? void 0 : d.contractorId) || `pos_${d == null ? void 0 : d.positionId}`
  );
  const rows = Object.entries(grouped).map(([groupKey, items]) => {
    var _a, _b, _c, _d, _e;
    const first = (_a = items == null ? void 0 : items[0]) != null ? _a : {};
    const contractorId = (_b = first == null ? void 0 : first.contractorId) != null ? _b : null;
    const contractor = contractorId ? contractorMap == null ? void 0 : contractorMap[contractorId] : null;
    const positionsSet = /* @__PURE__ */ new Set();
    let totalAmount = 0;
    items == null ? void 0 : items.forEach((item) => {
      var _a2, _b2, _c2;
      const name = `${(_a2 = item == null ? void 0 : item.positionName) != null ? _a2 : "N/A"}${(item == null ? void 0 : item.positionSuffix) ? `-${item == null ? void 0 : item.positionSuffix}` : ""}`;
      const date = (_b2 = item == null ? void 0 : item.positionStartDate) != null ? _b2 : "No Start Date";
      if (item == null ? void 0 : item.positionName) {
        positionsSet.add(`${name}`);
      }
      totalAmount += (_c2 = item == null ? void 0 : item.deductionAmount) != null ? _c2 : 0;
    });
    const positionsArr = Array.from(positionsSet);
    return {
      contractorId,
      contractorName: (_c = contractor == null ? void 0 : contractor.name) != null ? _c : "N/A",
      contractorEmail: (_d = contractor == null ? void 0 : contractor.email) != null ? _d : null,
      moreNo: positionsArr.length - 3,
      positionDisplay: positionsArr.length > 3 ? [...positionsArr.slice(0, 3)].join("\n") : positionsArr.join("\n"),
      hoverData: positionsArr.length > 3 ? positionsArr.slice(3) : [],
      deductionType: "Other",
      amount: totalAmount,
      deductions: items != null ? items : [],
      positionId: (_e = first == null ? void 0 : first.positionId) != null ? _e : null,
      sessionId: groupKey,
      city: (contractor == null ? void 0 : contractor.city) || null,
      state: (contractor == null ? void 0 : contractor.state) || null
    };
  });
  return rows;
}
var ADJUSTMENT_TYPES = {
  REIMBURSEMENT: "reimbursement",
  DEDUCTION: "deduction",
  NON_TAXABLE_CHARGES: "non-taxable-charges"
};
var REIMBURSEMNET_STATUS = {
  PENDING: "Pending",
  ACCEPTED: "Accepted",
  REJECTED: "Rejected"
};
function formatReimbursementGroupedDataForPO(data) {
  return (0, import_lodash5.default)(data).groupBy((item) => {
    const date = (0, import_dayjs4.default)(item.expanseDate).format("YYYY-MM-DD");
    const category = item.reImbursementCategoryType || (item == null ? void 0 : item.reImbursementType) || "N/A";
    return `${date}__${category}`;
  }).map((items, key) => {
    const [date, category] = key.split("__");
    const amount = import_lodash5.default.sumBy(items, "approvedAmount") || 0;
    return `${date} - ${category} - $${amount}`;
  }).orderBy().value();
}
function formatDeductionsGroupedDataForPO(data) {
  return (0, import_lodash5.default)(data).groupBy((item) => {
    const category = item.deductionCategoryType || (item == null ? void 0 : item.categoryType) || "N/A";
    return `${category}`;
  }).map((items, key) => {
    const category = key;
    const amount = import_lodash5.default.sumBy(items, "deductionAmount") || 0;
    return `${category} - $${amount}`;
  }).orderBy().value();
}
function groupNonTaxableChargesByCategoryType({
  nonTaxableCharges = []
}) {
  if (!Array.isArray(nonTaxableCharges)) return [];
  const filtered = nonTaxableCharges.filter(
    (item) => !!item.nonTaxableCategoryType
  );
  const grouped = import_lodash5.default.groupBy(filtered, "nonTaxableCategoryType");
  const rows = Object.entries(grouped).map(([categoryType, items]) => {
    let totalAmount = 0;
    const notesSet = /* @__PURE__ */ new Set();
    const datesSet = /* @__PURE__ */ new Set();
    items.forEach((item) => {
      totalAmount += item.nonTaxableAmount || 0;
      if (item.nonTaxableNotes) {
        notesSet.add(item.nonTaxableNotes);
      }
      if (item.nonTaxableDate) {
        const formattedDate = getUniversalDateTimeFormat({
          dateTime: item == null ? void 0 : item.nonTaxableDate
        });
        datesSet.add(formattedDate);
      }
    });
    return {
      categoryType,
      amount: totalAmount || 0,
      notes: Array.from(notesSet).join("\n"),
      dates: Array.from(datesSet).join("\n"),
      nonTaxableCharges: items
    };
  });
  return rows;
}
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

// src/appCalcutions/csvUtils/csvObjCreation.js
var import_dayjs8 = __toESM(require("dayjs"), 1);

// src/appCalcutions/table/DepositInvoiceTable.js
var import_lodash8 = __toESM(require("lodash"), 1);
var import_dayjs7 = __toESM(require("dayjs"), 1);
function generateTableForSubmittedDepositInvoice({
  eventInfo,
  sessions,
  positions,
  contactInfo
}) {
  var _a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k, _l, _m, _n, _o, _p;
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
      var _a2, _b2, _c2;
      const estimateObj = getObjForEstimateCalculation({
        timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
        pos,
        terms: newTerms,
        appliedRate: (pos == null ? void 0 : pos.estimateAppliedRate) || ((_a2 = pos == null ? void 0 : pos.positionData) == null ? void 0 : _a2.defaultRate)
      });
      positionOtAndDt[pos == null ? void 0 : pos._id] = calcFullAndOtEstimate(estimateObj);
      positionEstimate[pos == null ? void 0 : pos._id] = parseFloat((_b2 = positionOtAndDt == null ? void 0 : positionOtAndDt[pos == null ? void 0 : pos._id]) == null ? void 0 : _b2.overTimeEstimate) + parseFloat((_c2 = positionOtAndDt == null ? void 0 : positionOtAndDt[pos == null ? void 0 : pos._id]) == null ? void 0 : _c2.fullTimeEstimate);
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
      positions: (_b2 = import_lodash8.default.chain(positions == null ? void 0 : positions[sItem == null ? void 0 : sItem._id]).groupBy((p) => {
        var _a3, _b3;
        const rate = (p == null ? void 0 : p.estimateAppliedRate) || ((_a3 = p == null ? void 0 : p.positionData) == null ? void 0 : _a3.defaultRate);
        const { overT, hours, otHours, dtHours } = calcFullAndOtEstimate(
          getObjForEstimateCalculation({
            timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
            pos: p,
            terms: newTerms,
            appliedRate: rate
          })
        ) || {};
        return [
          p == null ? void 0 : p.positionId,
          (_b3 = (0, import_dayjs7.default)(p == null ? void 0 : p.startDate)) == null ? void 0 : _b3.format("YYYY-MM-DD"),
          overT,
          hours,
          otHours,
          dtHours,
          p == null ? void 0 : p.isHalfdayHours,
          rate
        ].join("_");
      }).map((groupedItems) => {
        var _a3, _b3, _c2;
        sessionOTDT += import_lodash8.default.sumBy(
          groupedItems,
          (item) => {
            var _a4;
            return ((_a4 = positionOtAndDt == null ? void 0 : positionOtAndDt[item == null ? void 0 : item._id]) == null ? void 0 : _a4.overTimeEstimate) || 0;
          }
        );
        const baseItem = groupedItems == null ? void 0 : groupedItems[0];
        const rateHere = (baseItem == null ? void 0 : baseItem.estimateAppliedRate) || ((_a3 = baseItem == null ? void 0 : baseItem.positionData) == null ? void 0 : _a3.defaultRate);
        const { overT, hours, otHours, dtHours } = calcFullAndOtEstimate(
          getObjForEstimateCalculation({
            timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
            pos: baseItem,
            terms: newTerms,
            appliedRate: rateHere
          })
        ) || {};
        const subSection = (_c2 = (_b3 = [hours, overT, otHours, dtHours]) == null ? void 0 : _b3.map((h, idx) => {
          if (!h) return null;
          const rate = getRateThoughHoursIdx(idx, baseItem == null ? void 0 : baseItem.isHalfdayHours);
          const applied = rateHere;
          const people = (groupedItems == null ? void 0 : groupedItems.length) || 1;
          const totalHours = idx == 0 ? hours + overT : h;
          const totalFullEstimate = idx == 0 ? getFullTimeEstimate2({
            totalHours,
            rate: rate * applied * people
          }) : h * rate * applied * people;
          return {
            appliedRate: rate * applied,
            description: getDescriptionThoughHoursIdxInvoice(
              idx,
              baseItem == null ? void 0 : baseItem.isHalfdayHours
            ),
            hours: totalHours,
            people,
            estimate: totalFullEstimate
          };
        })) == null ? void 0 : _c2.filter(Boolean);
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
      dateTime: (eventInfo == null ? void 0 : eventInfo.date) || (0, import_dayjs7.default)().toDate()
    }),
    time: ((_k = (0, import_dayjs7.default)(eventInfo == null ? void 0 : eventInfo.date)) == null ? void 0 : _k.isValid()) ? getUniversalTimeFormat({ dateTime: eventInfo == null ? void 0 : eventInfo.date }) : (0, import_dayjs7.default)(/* @__PURE__ */ new Date()).format("hh:mm A"),
    recipient: getRecipientFromObj({ client: contactInfo == null ? void 0 : contactInfo.client }),
    timezone: eventInfo == null ? void 0 : eventInfo.eventTimezone,
    event: eventInfo == null ? void 0 : eventInfo.eventName,
    email: contactInfo == null ? void 0 : contactInfo.email,
    phone: contactInfo == null ? void 0 : contactInfo.mobile,
    poNumber: contactInfo == null ? void 0 : contactInfo.poNumber,
    estimateNumber: contactInfo == null ? void 0 : contactInfo.estimateNumber,
    depositNumber: contactInfo == null ? void 0 : contactInfo.depositNumber,
    DEPOSIT_AMOUNT: depositInvoiceRatio,
    creationTime: eventInfo == null ? void 0 : eventInfo.date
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
    excludingOTDT: parseFloat(sessionTotalsFullTime - totalOtDt).toFixed(2)
  };
  let taxAmount = parseFloat(
    parseFloat((_n = eventInfo == null ? void 0 : eventInfo.tax) == null ? void 0 : _n.taxValue) / 100 * (parseFloat(estimate == null ? void 0 : estimate.otdt) + parseFloat(estimate == null ? void 0 : estimate.excludingOTDT))
  ).toFixed(2);
  const newTax = {
    name: (_o = eventInfo == null ? void 0 : eventInfo.tax) == null ? void 0 : _o.taxName,
    percentage: (_p = eventInfo == null ? void 0 : eventInfo.tax) == null ? void 0 : _p.taxValue,
    taxAmount
  };
  const grandTotal = parseFloat(taxAmount) + parseFloat(estimate == null ? void 0 : estimate.otdt) + parseFloat(estimate == null ? void 0 : estimate.excludingOTDT);
  return {
    sessions: sessionData,
    client: clientData,
    terms: newTerms,
    tax: newTax,
    grandTotal: parseFloat(grandTotal).toFixed(2),
    estimate,
    depositGrandTotal: grandTotal * depositInvoiceRatio,
    pdfName: `${eventInfo == null ? void 0 : eventInfo.eventName} Deposit Invoice`
  };
}

// src/appCalcutions/csvUtils/csvObjCreation.js
var generateAccountingCSVString = (invoiceData) => {
  const formatDate = (dateString) => {
    if (!dateString) return "";
    try {
      const date = new Date(dateString);
      const month = String(date.getMonth() + 1).padStart(2, "0");
      const day = String(date.getDate()).padStart(2, "0");
      const year = date.getFullYear();
      return `${month}/${day}/${year}`;
    } catch (e) {
      return "";
    }
  };
  const escapeCsvCell = (cell) => {
    if (cell == null) return "";
    const strCell = String(cell);
    if (strCell.includes(",") || strCell.includes('"') || strCell.includes("\n")) {
      const escapedCell = strCell.replace(/"/g, '""');
      return `"${escapedCell}"`;
    }
    return strCell;
  };
  const headers = [
    "Invoice No",
    "Customer",
    "Memo",
    "Client PO #",
    "Service Date",
    "Invoice Date",
    "Due Date",
    "Terms",
    "Item (Product/Service)",
    "Item Description",
    "Item Quantity",
    "Item Rate",
    "Item Amount"
  ];
  const dataRows = invoiceData.lineItems.map((item) => {
    var _a, _b;
    const description = `${(item == null ? void 0 : item.contractorName) || "N/A"} \u2013 ${formatDate(
      item == null ? void 0 : item.serviceDate
    )}`;
    const row = [
      invoiceData == null ? void 0 : invoiceData.invoiceNumber,
      invoiceData == null ? void 0 : invoiceData.clientName,
      invoiceData == null ? void 0 : invoiceData.showName,
      (invoiceData == null ? void 0 : invoiceData.clientPO) || "",
      // Use empty string if PO is null/undefined
      formatDate(item == null ? void 0 : item.serviceDate),
      formatDate(invoiceData == null ? void 0 : invoiceData.invoiceDate),
      formatDate(invoiceData == null ? void 0 : invoiceData.invoiceDate),
      invoiceData == null ? void 0 : invoiceData.terms,
      item == null ? void 0 : item.item,
      description,
      item == null ? void 0 : item.quantity,
      (_a = item == null ? void 0 : item.rate) != null ? _a : "00.00",
      (_b = item == null ? void 0 : item.amount) != null ? _b : "00.00"
    ];
    return row;
  });
  const allRows = [headers, ...dataRows];
  return allRows == null ? void 0 : allRows.map((row) => row == null ? void 0 : row.map(escapeCsvCell).join(",")).join("\n");
};
var generateInvoiceCsvString = ({
  eventInfo,
  sessions,
  positions,
  contactInfo,
  config,
  type,
  reimAmount
}) => {
  var _a, _b, _c, _d, _e, _f, _g;
  const data = getInvoiceRows({
    eventInfo,
    sessions,
    positions,
    contactInfo,
    config,
    type,
    reimAmount
  });
  const requiredString = {
    invoiceNumber: (_a = data == null ? void 0 : data.client) == null ? void 0 : _a.invoiceNumber,
    clientName: (_b = data == null ? void 0 : data.client) == null ? void 0 : _b.recipient,
    showName: (_c = data == null ? void 0 : data.client) == null ? void 0 : _c.event,
    clientPO: (_d = data == null ? void 0 : data.client) == null ? void 0 : _d.poNumber,
    invoiceDate: (_e = data == null ? void 0 : data.estimate) == null ? void 0 : _e.creationTime,
    dueDate: "",
    terms: "Due on receipt",
    lineItems: []
  };
  (_f = data == null ? void 0 : data.sessions) == null ? void 0 : _f.forEach((ses) => {
    var _a2;
    (_a2 = ses == null ? void 0 : ses.positions) == null ? void 0 : _a2.forEach((pos) => {
      var _a3, _b2;
      (_b2 = (_a3 = pos == null ? void 0 : pos.subSection) == null ? void 0 : _a3.filter((i) => !(i == null ? void 0 : i.subTotal))) == null ? void 0 : _b2.forEach((item) => {
        var _a4, _b3, _c2, _d2;
        (_d2 = requiredString == null ? void 0 : requiredString.lineItems) == null ? void 0 : _d2.push({
          item: `${(pos == null ? void 0 : pos.positionName) || ""}${(item == null ? void 0 : item.description) ? ` (${item.description})` : ""}`,
          contractorName: pos == null ? void 0 : pos.contractorName,
          serviceDate: (_b3 = (0, import_dayjs8.default)((_a4 = (0, import_dayjs8.default)(pos == null ? void 0 : pos.startDate)) == null ? void 0 : _a4.toDate())) == null ? void 0 : _b3.format(
            "MM-DD-YYYY"
          ),
          quantity: (item == null ? void 0 : item.people) * (item == null ? void 0 : item.hours),
          rate: `$${item == null ? void 0 : item.appliedRate}`,
          amount: `$${(_c2 = item == null ? void 0 : item.estimate) == null ? void 0 : _c2.toFixed(2)}`
        });
      });
    });
  });
  requiredString.lineItems = [
    ...(requiredString == null ? void 0 : requiredString.lineItems) || [],
    ...((_g = data == null ? void 0 : data.reimbursementRows) == null ? void 0 : _g.map((r) => {
      var _a2;
      return {
        item: `Reimbursement ${r == null ? void 0 : r.categoryType}`,
        contractorName: "",
        serviceDate: "",
        quantity: "",
        rate: "",
        amount: `$${(_a2 = parseFloat(r == null ? void 0 : r.amount)) == null ? void 0 : _a2.toFixed(2)}`
      };
    })) || []
  ];
  const str = generateAccountingCSVString(requiredString);
  return str;
};
var generateDepositInvoiceCsvStringStep1 = ({
  eventInfo,
  sessions,
  positions,
  contactInfo
}) => {
  var _a, _b, _c, _d, _e, _f, _g, _h, _i;
  const data = generateTableForSubmittedDepositInvoice({
    eventInfo,
    sessions,
    positions,
    contactInfo
  });
  const depositInvoiceRatio = (contactInfo == null ? void 0 : contactInfo.depositAmount) ? (_b = parseFloat(
    ((_a = parseFloat(contactInfo == null ? void 0 : contactInfo.depositAmount)) == null ? void 0 : _a.toFixed(2)) / 100
  )) == null ? void 0 : _b.toFixed(2) : 0.5;
  const requiredString = {
    depositInvoiceNumber: (_c = data == null ? void 0 : data.client) == null ? void 0 : _c.depositNumber,
    clientName: (_d = data == null ? void 0 : data.client) == null ? void 0 : _d.recipient,
    showName: (_e = data == null ? void 0 : data.client) == null ? void 0 : _e.event,
    clientPO: (_f = data == null ? void 0 : data.client) == null ? void 0 : _f.poNumber,
    depositInvoiceDate: (_g = data == null ? void 0 : data.client) == null ? void 0 : _g.creationTime,
    dueDate: (_h = data == null ? void 0 : data.client) == null ? void 0 : _h.creationTime,
    terms: "Due on receipt",
    lineItems: []
  };
  (_i = data == null ? void 0 : data.sessions) == null ? void 0 : _i.forEach((ses) => {
    var _a2;
    (_a2 = ses == null ? void 0 : ses.positions) == null ? void 0 : _a2.forEach((pos) => {
      var _a3, _b2;
      (_b2 = (_a3 = pos == null ? void 0 : pos.subSection) == null ? void 0 : _a3.filter((i) => !(i == null ? void 0 : i.subTotal))) == null ? void 0 : _b2.forEach((item) => {
        var _a4, _b3, _c2, _d2;
        (_d2 = requiredString == null ? void 0 : requiredString.lineItems) == null ? void 0 : _d2.push({
          item: `${(pos == null ? void 0 : pos.positionName) || ""}${(item == null ? void 0 : item.description) ? ` (${item.description})` : ""}`,
          contractorName: pos == null ? void 0 : pos.contractorName,
          serviceDate: (_b3 = (0, import_dayjs8.default)((_a4 = (0, import_dayjs8.default)(pos == null ? void 0 : pos.startDate)) == null ? void 0 : _a4.toDate())) == null ? void 0 : _b3.format(
            "MM-DD-YYYY"
          ),
          quantity: (item == null ? void 0 : item.people) * (item == null ? void 0 : item.hours),
          rate: `$${item == null ? void 0 : item.appliedRate}`,
          amount: `$${(_c2 = item == null ? void 0 : item.estimate) == null ? void 0 : _c2.toFixed(2)}`,
          depositAmount: `$${roundOffValue((item == null ? void 0 : item.estimate) * depositInvoiceRatio)}`
        });
      });
    });
  });
  const str = generateDepositInvoiceCSVStringStep2(requiredString);
  return str;
};
var generateDepositInvoiceCSVStringStep2 = (invoiceData) => {
  const formatDate = (dateString) => {
    if (!dateString) return "";
    try {
      const date = new Date(dateString);
      const month = String(date.getMonth() + 1).padStart(2, "0");
      const day = String(date.getDate()).padStart(2, "0");
      const year = date.getFullYear();
      return `${month}/${day}/${year}`;
    } catch (e) {
      return "";
    }
  };
  const escapeCsvCell = (cell) => {
    if (cell == null) return "";
    const strCell = String(cell);
    if (strCell.includes(",") || strCell.includes('"') || strCell.includes("\n")) {
      const escapedCell = strCell.replace(/"/g, '""');
      return `"${escapedCell}"`;
    }
    return strCell;
  };
  const headers = [
    "Deposit Invoice No",
    "Customer",
    "Memo",
    "Client PO #",
    "Invoice Date",
    "Due Date",
    "Terms",
    "Item (Product/Service)",
    "Item Description",
    "Item Quantity",
    "Item Rate",
    "Item Amount",
    "Item Deposit Amount"
  ];
  const dataRows = invoiceData.lineItems.map((item) => {
    var _a, _b, _c;
    const description = (item == null ? void 0 : item.description) || "N/A";
    const row = [
      invoiceData == null ? void 0 : invoiceData.depositInvoiceNumber,
      invoiceData == null ? void 0 : invoiceData.clientName,
      invoiceData == null ? void 0 : invoiceData.showName,
      (invoiceData == null ? void 0 : invoiceData.clientPO) || "",
      // Use empty string if PO is null/undefined
      formatDate(invoiceData == null ? void 0 : invoiceData.depositInvoiceDate),
      formatDate(invoiceData == null ? void 0 : invoiceData.depositInvoiceDate),
      invoiceData == null ? void 0 : invoiceData.terms,
      item == null ? void 0 : item.item,
      description,
      item == null ? void 0 : item.quantity,
      (_a = item == null ? void 0 : item.rate) != null ? _a : "00.00",
      (_b = item == null ? void 0 : item.amount) != null ? _b : "00.00",
      (_c = item == null ? void 0 : item.depositAmount) != null ? _c : "00.00"
    ];
    return row;
  });
  const allRows = [headers, ...dataRows];
  return allRows == null ? void 0 : allRows.map((row) => row == null ? void 0 : row.map(escapeCsvCell).join(",")).join("\n");
};

// src/appCalcutions/freelancer/calculations.js
var getTotalOfFreelancer = ({ row }) => {
  var _a;
  let total = 0;
  (_a = row == null ? void 0 : row.positionDetails) == null ? void 0 : _a.forEach((p) => {
    total += parseFloat(p == null ? void 0 : p.freelanceEcRate) || 0;
  });
  if (row == null ? void 0 : row.extraCompensation) {
    total += parseFloat(row == null ? void 0 : row.extraCompensation) || 0;
  }
  return roundToNearestHalf(parseFloat(total) || 0);
};
var getTotalOfFreelanceWithNewAdditionalExpense = ({
  row,
  newExpense
}) => {
  var _a;
  let total = 0;
  (_a = row == null ? void 0 : row.positionDetails) == null ? void 0 : _a.forEach((p) => {
    total += parseFloat(p == null ? void 0 : p.freelanceEcRate) || 0;
  });
  total += parseFloat(newExpense);
  return roundToNearestHalf(parseFloat(total) || 0);
};

// src/appCalcutions/po/utils.js
var getPOTimeSheetName = (isFull, userRole) => {
  try {
    if (!userRole) {
      throw new Error(".");
    } else {
      const contractorType = userRole;
      if (contractorType == "w2") {
        return "TimeSheet";
      } else {
        if (isFull) return "Purchase Order/TimeSheet";
        else return "PO/TimeSheet";
      }
    }
  } catch (_5) {
    if (isFull) {
      return "Purchase Order/TimeSheet";
    } else {
      return "PO/TimeSheet";
    }
  }
};
var dateRegex = /^\d{4}\-(0?[1-9]|1[012])\-(0?[1-9]|[12][0-9]|3[01])$/;
// Annotate the CommonJS export names for ESM import in node:
0 && (module.exports = {
  ADJUSTMENT_TYPES,
  REIMBURSEMNET_STATUS,
  TRAVEL_DAYS,
  TRAVEL_DAYS_VALUE_LABELS,
  calcEstimate,
  calcEstimateCalifornia,
  calcEstimateForCaliforniaPO,
  calcEstimateForInvoice,
  calcEstimateForPO,
  calcFullAndOtEstimate,
  calculateBreakHours,
  combinePosAndEventTerms,
  convertFromUTCToGivenTimezone,
  convertPositionTerms,
  convertTime,
  dateRegex,
  formatAMPM,
  formatDateTimeWithTimezone,
  formatDeductionsGroupedDataForPO,
  formatNumber,
  formatReimbursementGroupedDataForPO,
  formatValue,
  generateAccountingCSVString,
  generateDepositInvoiceCSVStringStep2,
  generateDepositInvoiceCsvStringStep1,
  generateInvoiceCsvString,
  generatePDFOFInvoice,
  generatePDFOfDepositInvoice,
  generatePDFOfEstimate,
  generatePdfOfSubmittedDepositInvoice,
  generatePdfOfSubmittedEstimate,
  generateSurroundingDates,
  getAbbr,
  getAllPositionTerms,
  getBreaks,
  getBreaksEstimate,
  getCaliforniaContractorRate,
  getDeductionCategoryTotals,
  getDescriptionThoughHoursIdx,
  getDescriptionThoughHoursIdxInvoice,
  getFinalTerms,
  getFullTimeEstimate,
  getHalfDayWithDefaultCheck,
  getInvoiceRows,
  getNonTaxableCategoryTotals,
  getObjForEstimateCalculation,
  getObjForInvoiceCalculation,
  getObjForPOCalculation,
  getOverTimeEstimate,
  getPOTimeSheetName,
  getRateThoughHoursIdx,
  getRecipient,
  getRecipientFromObj,
  getReimbursementCategoryTotals,
  getReimbursementStatusTotals,
  getStartAndEndTime,
  getTimeDiff,
  getTimeDiffOfPositionsOnlyNumberOfHours,
  getTotalOfFreelanceWithNewAdditionalExpense,
  getTotalOfFreelancer,
  getTravelDaysPay,
  getUTCTimeDifferenceWithDate,
  getUniversalDateTimeFormat,
  getUniversalDateTimeWithTimeForMedia,
  getUniversalDateWithTimeFormat,
  getUniversalDateWithTimeFormatForChat,
  getUniversalTimeFormat,
  groupDeductionsByContractor,
  groupNonTaxableChargesByCategoryType,
  groupReimbursementsByContractor,
  handleMobileChange,
  hasOtForCaliforniaEstimate,
  invoicePDFGeneration,
  isClientAndConPosTermsDiffrent,
  isContractorDiffForPO,
  isContractorFieldsAvailable,
  isThirdPartyContractor,
  isTimeTBD,
  phoneNumberFormat,
  roundOffValue,
  roundToNearestHalf
});
//# sourceMappingURL=index.cjs.map