// src/appCalcutions/calcTime.js
import dayjs from "dayjs";
import { DateTime } from "luxon";
import utc from "dayjs/plugin/utc";
import timezone from "dayjs/plugin/timezone";
dayjs.extend(utc);
dayjs.extend(timezone);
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
    return `${(_b = (_a = dayjs(dateTime)) == null ? void 0 : _a.format) == null ? void 0 : _b.call(_a, "ddd")} ${(_d = (_c = dayjs(dateTime)) == null ? void 0 : _c.format) == null ? void 0 : _d.call(_c, "MM/DD/YYYY")}`;
  } else {
    return null;
  }
};
var getUniversalDateTimeWithTimeForMedia = ({ dateTime }) => {
  if (dateTime) {
    let formatted = dayjs(dateTime).format("ddd M/D/YYYY hh:mm a");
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
    const timezone2 = (_a = dayjs(dateTime)) == null ? void 0 : _a.format("zzz");
    return `${(_c = (_b = dayjs(dateTime)) == null ? void 0 : _b.format) == null ? void 0 : _c.call(_b, "ddd MM/DD/YYYY [at] hh:mm a")} (${getAbbr(timezone2)})`;
  } else {
    return null;
  }
};
var getUniversalDateWithTimeFormatForChat = ({ dateTime }) => {
  var _a, _b, _c;
  if (dateTime) {
    const timezone2 = (_a = dayjs(dateTime)) == null ? void 0 : _a.format("zzz");
    return `${(_c = (_b = dayjs(dateTime)) == null ? void 0 : _b.format) == null ? void 0 : _c.call(_b, "hh:mm a, MM/DD/YY")}`;
  } else {
    return null;
  }
};
var getUniversalTimeFormat = ({ dateTime }) => {
  var _a, _b, _c;
  if (dateTime) {
    const timezone2 = (_a = dayjs(dateTime)) == null ? void 0 : _a.format("zzz");
    return `${(_c = (_b = dayjs(dateTime)) == null ? void 0 : _b.format) == null ? void 0 : _c.call(_b, "hh:mm A")} (${getAbbr(timezone2)})`;
  } else {
    return null;
  }
};
var generateSurroundingDates = (baseDate, n, options = { includeBefore: true, includeAfter: true }) => {
  const result = [];
  const { includeBefore, includeAfter } = options;
  if (includeBefore) {
    for (let i = n; i >= 1; i--) {
      result.push(dayjs(baseDate).subtract(i, "day").format("YYYY-MM-DD"));
    }
  }
  if (includeAfter) {
    for (let i = 1; i <= n; i++) {
      result.push(dayjs(baseDate).add(i, "day").format("YYYY-MM-DD"));
    }
  }
  return result;
};
var convertFromUTCToGivenTimezone = ({ dateStr, timezone: timezone2 }) => {
  var _a, _b, _c;
  let returnVal = "";
  const utcDateTime = DateTime.fromISO(dateStr, { zone: "UTC" });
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
  const formattedDate = dayjs(dateString).format("D MMM, h:mm a");
  const timezone2 = dayjs(dateString).format("zzz");
  const timezoneAbbr = getAbbr(timezone2);
  return `${formattedDate} (${timezoneAbbr})`;
};
export {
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
};
//# sourceMappingURL=calcTime.js.map