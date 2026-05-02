// src/utils/methods/dateAndTimeMethods.js
import { DateTime as DateTime2 } from "luxon";

// src/utils/methods/formatters.js
import { isNaN as isNaN2 } from "lodash";

// src/utils/methods/calculations.js
import { parseInt as parseInt2 } from "lodash";

// src/utils/methods/timeDiff.js
import dayjs from "dayjs";

// src/utils/methods/calculations.js
import { DateTime } from "luxon";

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
import dayjs2 from "dayjs";

// src/appCalcutions/calcTime.js
import dayjs3 from "dayjs";
import { DateTime as DateTime3 } from "luxon";
import utc from "dayjs/plugin/utc";
import timezone from "dayjs/plugin/timezone";
dayjs3.extend(utc);
dayjs3.extend(timezone);

// src/appCalcutions/calcUtils.js
import { DateTime as DateTime4 } from "luxon";
function isTimeTBD2(str) {
  if (!str) return true;
  if ((str == null ? void 0 : str.toLowerCase()) === "tbd") return true;
  else return false;
}
var convertTime = ({ dateStr, timezone: timezone2 }) => {
  var _a, _b, _c, _d;
  let returnVal = "";
  const utcDateTime = DateTime4.fromISO(dateStr, { zone: "UTC" });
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
export {
  formatValue,
  getDescriptionThoughHoursIdx,
  getDescriptionThoughHoursIdxInvoice,
  getRateThoughHoursIdx,
  getTimeDiffOfPositionsOnlyNumberOfHours
};
//# sourceMappingURL=calcLayoutUtils.js.map