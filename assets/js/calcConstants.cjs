var __defProp = Object.defineProperty;
var __getOwnPropDesc = Object.getOwnPropertyDescriptor;
var __getOwnPropNames = Object.getOwnPropertyNames;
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
var __toCommonJS = (mod) => __copyProps(__defProp({}, "__esModule", { value: true }), mod);

// src/appCalcutions/calcConstants.js
var calcConstants_exports = {};
__export(calcConstants_exports, {
  TRAVEL_DAYS: () => TRAVEL_DAYS,
  TRAVEL_DAYS_VALUE_LABELS: () => TRAVEL_DAYS_VALUE_LABELS
});
module.exports = __toCommonJS(calcConstants_exports);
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
// Annotate the CommonJS export names for ESM import in node:
0 && (module.exports = {
  TRAVEL_DAYS,
  TRAVEL_DAYS_VALUE_LABELS
});
//# sourceMappingURL=calcConstants.cjs.map