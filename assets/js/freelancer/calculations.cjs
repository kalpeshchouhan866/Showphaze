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

// src/appCalcutions/freelancer/calculations.js
var calculations_exports = {};
__export(calculations_exports, {
  getTotalOfFreelanceWithNewAdditionalExpense: () => getTotalOfFreelanceWithNewAdditionalExpense,
  getTotalOfFreelancer: () => getTotalOfFreelancer
});
module.exports = __toCommonJS(calculations_exports);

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
// Annotate the CommonJS export names for ESM import in node:
0 && (module.exports = {
  getTotalOfFreelanceWithNewAdditionalExpense,
  getTotalOfFreelancer
});
//# sourceMappingURL=calculations.cjs.map