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
function roundToNearestHalf(num) {
  return num;
}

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
export {
  getTotalOfFreelanceWithNewAdditionalExpense,
  getTotalOfFreelancer
};
//# sourceMappingURL=calculations.js.map