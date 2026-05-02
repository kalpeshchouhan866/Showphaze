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

// src/appCalcutions/calcLayoutUtils.js
var calcLayoutUtils_exports = {};
__export(calcLayoutUtils_exports, {
  formatValue: () => formatValue,
  getDescriptionThoughHoursIdx: () => getDescriptionThoughHoursIdx,
  getDescriptionThoughHoursIdxInvoice: () => getDescriptionThoughHoursIdxInvoice,
  getRateThoughHoursIdx: () => getRateThoughHoursIdx,
  getTimeDiffOfPositionsOnlyNumberOfHours: () => getTimeDiffOfPositionsOnlyNumberOfHours
});
module.exports = __toCommonJS(calcLayoutUtils_exports);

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
// Annotate the CommonJS export names for ESM import in node:
0 && (module.exports = {
  formatValue,
  getDescriptionThoughHoursIdx,
  getDescriptionThoughHoursIdxInvoice,
  getRateThoughHoursIdx,
  getTimeDiffOfPositionsOnlyNumberOfHours
});
//# sourceMappingURL=calcLayoutUtils.cjs.map