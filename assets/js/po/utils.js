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
  } catch (_) {
    if (isFull) {
      return "Purchase Order/TimeSheet";
    } else {
      return "PO/TimeSheet";
    }
  }
};
var dateRegex = /^\d{4}\-(0?[1-9]|1[012])\-(0?[1-9]|[12][0-9]|3[01])$/;
export {
  dateRegex,
  getPOTimeSheetName
};
//# sourceMappingURL=utils.js.map