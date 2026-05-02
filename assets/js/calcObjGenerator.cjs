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

// src/appCalcutions/calcObjGenerator.js
var calcObjGenerator_exports = {};
__export(calcObjGenerator_exports, {
  combinePosAndEventTerms: () => combinePosAndEventTerms,
  convertPositionTerms: () => convertPositionTerms,
  getAllPositionTerms: () => getAllPositionTerms,
  getFinalTerms: () => getFinalTerms,
  getHalfDayWithDefaultCheck: () => getHalfDayWithDefaultCheck,
  getObjForEstimateCalculation: () => getObjForEstimateCalculation,
  getObjForInvoiceCalculation: () => getObjForInvoiceCalculation,
  getObjForPOCalculation: () => getObjForPOCalculation
});
module.exports = __toCommonJS(calcObjGenerator_exports);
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

// src/appCalcutions/calcObjGenerator.js
var getUndefineOrOriginalValue = ({ value, isPrefill }) => {
  return isPrefill ? value : value || "0";
};
var convertPositionTerms = ({ position }) => {
  var _a, _b, _c, _d, _e, _f, _g, _h, _i, _j;
  return {
    halfDay: !(0, import_lodash3.isUndefined)((_a = position == null ? void 0 : position.positionTerms) == null ? void 0 : _a.halfDayHours) ? (_b = position == null ? void 0 : position.positionTerms) == null ? void 0 : _b.halfDayHours : 0,
    fullDay: !(0, import_lodash3.isUndefined)((_c = position == null ? void 0 : position.positionTerms) == null ? void 0 : _c.fullDayHours) ? (_d = position == null ? void 0 : position.positionTerms) == null ? void 0 : _d.fullDayHours : 0,
    overTime: !(0, import_lodash3.isUndefined)((_e = position == null ? void 0 : position.positionTerms) == null ? void 0 : _e.overTimeHours) ? (_f = position == null ? void 0 : position.positionTerms) == null ? void 0 : _f.overTimeHours : 0,
    contractorHourlyRate: !(0, import_lodash3.isUndefined)(
      (_g = position == null ? void 0 : position.positionTerms) == null ? void 0 : _g.contractorHourlyRate
    ) ? (_h = position == null ? void 0 : position.positionTerms) == null ? void 0 : _h.contractorHourlyRate : false,
    clientHourlyRate: !(0, import_lodash3.isUndefined)((_i = position == null ? void 0 : position.positionTerms) == null ? void 0 : _i.clientHourlyRate) ? (_j = position == null ? void 0 : position.positionTerms) == null ? void 0 : _j.clientHourlyRate : false
  };
};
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
var combinePosAndEventTerms = ({ position, eventTerms }) => {
  var _a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k, _l, _m, _n;
  return {
    halfDay: !(0, import_lodash3.isUndefined)((_a = position == null ? void 0 : position.positionTerms) == null ? void 0 : _a.halfDayHours) ? (_b = position == null ? void 0 : position.positionTerms) == null ? void 0 : _b.halfDayHours : (eventTerms == null ? void 0 : eventTerms.halfDayHours) || (eventTerms == null ? void 0 : eventTerms.halfDay),
    fullDay: !(0, import_lodash3.isUndefined)((_c = position == null ? void 0 : position.positionTerms) == null ? void 0 : _c.fullDayHours) ? (_d = position == null ? void 0 : position.positionTerms) == null ? void 0 : _d.fullDayHours : (eventTerms == null ? void 0 : eventTerms.fullDayHours) || (eventTerms == null ? void 0 : eventTerms.fullDay),
    overTime: !(0, import_lodash3.isUndefined)((_e = position == null ? void 0 : position.positionTerms) == null ? void 0 : _e.overTimeHours) ? (_f = position == null ? void 0 : position.positionTerms) == null ? void 0 : _f.overTimeHours : (eventTerms == null ? void 0 : eventTerms.overTimeHours) || (eventTerms == null ? void 0 : eventTerms.overTime),
    contractorHourlyRate: !(0, import_lodash3.isUndefined)(
      (_g = position == null ? void 0 : position.positionTerms) == null ? void 0 : _g.contractorHourlyRate
    ) ? (_h = position == null ? void 0 : position.positionTerms) == null ? void 0 : _h.contractorHourlyRate : eventTerms == null ? void 0 : eventTerms.contractorHourlyRate,
    clientHourlyRate: !(0, import_lodash3.isUndefined)((_i = position == null ? void 0 : position.positionTerms) == null ? void 0 : _i.clientHourlyRate) ? (_j = position == null ? void 0 : position.positionTerms) == null ? void 0 : _j.clientHourlyRate : eventTerms == null ? void 0 : eventTerms.clientHourlyRate,
    clientHalfDayInc: !(0, import_lodash3.isUndefined)((_k = position == null ? void 0 : position.positionTerms) == null ? void 0 : _k.clientHalfDayInc) ? (_l = position == null ? void 0 : position.positionTerms) == null ? void 0 : _l.clientHalfDayInc : eventTerms == null ? void 0 : eventTerms.clientHalfDayInc,
    contractorHalfDayInc: !(0, import_lodash3.isUndefined)(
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
var getAllPositionTerms = ({ positions }) => {
  var _a;
  let positionObj = {};
  (_a = Object.keys(positions)) == null ? void 0 : _a.forEach((ses) => {
    var _a2;
    (_a2 = positions == null ? void 0 : positions[ses]) == null ? void 0 : _a2.forEach((pos) => {
      if ((0, import_lodash3.isUndefined)(pos == null ? void 0 : pos.positionTerms)) positionObj[pos == null ? void 0 : pos._id] = null;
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
// Annotate the CommonJS export names for ESM import in node:
0 && (module.exports = {
  combinePosAndEventTerms,
  convertPositionTerms,
  getAllPositionTerms,
  getFinalTerms,
  getHalfDayWithDefaultCheck,
  getObjForEstimateCalculation,
  getObjForInvoiceCalculation,
  getObjForPOCalculation
});
//# sourceMappingURL=calcObjGenerator.cjs.map