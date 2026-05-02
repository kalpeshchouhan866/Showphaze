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

// src/appCalcutions/calcTime.js
var calcTime_exports = {};
__export(calcTime_exports, {
  convertFromUTCToGivenTimezone: () => convertFromUTCToGivenTimezone,
  formatAMPM: () => formatAMPM,
  formatDateTimeWithTimezone: () => formatDateTimeWithTimezone,
  generateSurroundingDates: () => generateSurroundingDates,
  getAbbr: () => getAbbr,
  getUTCTimeDifferenceWithDate: () => getUTCTimeDifferenceWithDate,
  getUniversalDateTimeFormat: () => getUniversalDateTimeFormat,
  getUniversalDateTimeWithTimeForMedia: () => getUniversalDateTimeWithTimeForMedia,
  getUniversalDateWithTimeFormat: () => getUniversalDateWithTimeFormat,
  getUniversalDateWithTimeFormatForChat: () => getUniversalDateWithTimeFormatForChat,
  getUniversalTimeFormat: () => getUniversalTimeFormat
});
module.exports = __toCommonJS(calcTime_exports);
var import_dayjs = __toESM(require("dayjs"), 1);
var import_luxon = require("luxon");
var import_utc = __toESM(require("dayjs/plugin/utc"), 1);
var import_timezone = __toESM(require("dayjs/plugin/timezone"), 1);
import_dayjs.default.extend(import_utc.default);
import_dayjs.default.extend(import_timezone.default);
function getUTCTimeDifferenceWithDate(utcDate1, utcDate2) {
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
    return `${(_b = (_a = (0, import_dayjs.default)(dateTime)) == null ? void 0 : _a.format) == null ? void 0 : _b.call(_a, "ddd")} ${(_d = (_c = (0, import_dayjs.default)(dateTime)) == null ? void 0 : _c.format) == null ? void 0 : _d.call(_c, "MM/DD/YYYY")}`;
  } else {
    return null;
  }
};
var getUniversalDateTimeWithTimeForMedia = ({ dateTime }) => {
  if (dateTime) {
    let formatted = (0, import_dayjs.default)(dateTime).format("ddd M/D/YYYY hh:mm a");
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
    const timezone2 = (_a = (0, import_dayjs.default)(dateTime)) == null ? void 0 : _a.format("zzz");
    return `${(_c = (_b = (0, import_dayjs.default)(dateTime)) == null ? void 0 : _b.format) == null ? void 0 : _c.call(_b, "ddd MM/DD/YYYY [at] hh:mm a")} (${getAbbr(timezone2)})`;
  } else {
    return null;
  }
};
var getUniversalDateWithTimeFormatForChat = ({ dateTime }) => {
  var _a, _b, _c;
  if (dateTime) {
    const timezone2 = (_a = (0, import_dayjs.default)(dateTime)) == null ? void 0 : _a.format("zzz");
    return `${(_c = (_b = (0, import_dayjs.default)(dateTime)) == null ? void 0 : _b.format) == null ? void 0 : _c.call(_b, "hh:mm a, MM/DD/YY")}`;
  } else {
    return null;
  }
};
var getUniversalTimeFormat = ({ dateTime }) => {
  var _a, _b, _c;
  if (dateTime) {
    const timezone2 = (_a = (0, import_dayjs.default)(dateTime)) == null ? void 0 : _a.format("zzz");
    return `${(_c = (_b = (0, import_dayjs.default)(dateTime)) == null ? void 0 : _b.format) == null ? void 0 : _c.call(_b, "hh:mm A")} (${getAbbr(timezone2)})`;
  } else {
    return null;
  }
};
var generateSurroundingDates = (baseDate, n, options = { includeBefore: true, includeAfter: true }) => {
  const result = [];
  const { includeBefore, includeAfter } = options;
  if (includeBefore) {
    for (let i = n; i >= 1; i--) {
      result.push((0, import_dayjs.default)(baseDate).subtract(i, "day").format("YYYY-MM-DD"));
    }
  }
  if (includeAfter) {
    for (let i = 1; i <= n; i++) {
      result.push((0, import_dayjs.default)(baseDate).add(i, "day").format("YYYY-MM-DD"));
    }
  }
  return result;
};
var convertFromUTCToGivenTimezone = ({ dateStr, timezone: timezone2 }) => {
  var _a, _b, _c;
  let returnVal = "";
  const utcDateTime = import_luxon.DateTime.fromISO(dateStr, { zone: "UTC" });
  const localDateTime = utcDateTime.setZone(timezone2);
  const splittedDate = (_a = localDateTime == null ? void 0 : localDateTime.toISO()) == null ? void 0 : _a.split("T");
  const time = (_c = (_b = splittedDate == null ? void 0 : splittedDate[1]) == null ? void 0 : _b.split("-")) == null ? void 0 : _c[0];
  returnVal = (splittedDate == null ? void 0 : splittedDate[0]) + "T" + time;
  return returnVal;
};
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
var formatDateTimeWithTimezone = (dateString) => {
  if (!dateString) return "";
  const formattedDate = (0, import_dayjs.default)(dateString).format("D MMM, h:mm a");
  const timezone2 = (0, import_dayjs.default)(dateString).format("zzz");
  const timezoneAbbr = getAbbr(timezone2);
  return `${formattedDate} (${timezoneAbbr})`;
};
// Annotate the CommonJS export names for ESM import in node:
0 && (module.exports = {
  convertFromUTCToGivenTimezone,
  formatAMPM,
  formatDateTimeWithTimezone,
  generateSurroundingDates,
  getAbbr,
  getUTCTimeDifferenceWithDate,
  getUniversalDateTimeFormat,
  getUniversalDateTimeWithTimeForMedia,
  getUniversalDateWithTimeFormat,
  getUniversalDateWithTimeFormatForChat,
  getUniversalTimeFormat
});
//# sourceMappingURL=calcTime.cjs.map