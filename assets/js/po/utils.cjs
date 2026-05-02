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

// src/appCalcutions/po/utils.js
var utils_exports = {};
__export(utils_exports, {
  dateRegex: () => dateRegex,
  getPOTimeSheetName: () => getPOTimeSheetName
});
module.exports = __toCommonJS(utils_exports);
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
  } catch (_) {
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
  dateRegex,
  getPOTimeSheetName
});
//# sourceMappingURL=utils.cjs.map