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

// src/appCalcutions/reimbursement/reimb.js
var reimb_exports = {};
__export(reimb_exports, {
  ADJUSTMENT_TYPES: () => ADJUSTMENT_TYPES,
  REIMBURSEMNET_STATUS: () => REIMBURSEMNET_STATUS,
  formatDeductionsGroupedDataForPO: () => formatDeductionsGroupedDataForPO,
  formatReimbursementGroupedDataForPO: () => formatReimbursementGroupedDataForPO,
  getDeductionCategoryTotals: () => getDeductionCategoryTotals,
  getNonTaxableCategoryTotals: () => getNonTaxableCategoryTotals,
  getReimbursementCategoryTotals: () => getReimbursementCategoryTotals,
  getReimbursementStatusTotals: () => getReimbursementStatusTotals,
  groupDeductionsByContractor: () => groupDeductionsByContractor,
  groupNonTaxableChargesByCategoryType: () => groupNonTaxableChargesByCategoryType,
  groupReimbursementsByContractor: () => groupReimbursementsByContractor
});
module.exports = __toCommonJS(reimb_exports);
var import_dayjs2 = __toESM(require("dayjs"), 1);
var import_lodash = __toESM(require("lodash"), 1);

// src/appCalcutions/calcTime.js
var import_dayjs = __toESM(require("dayjs"), 1);
var import_luxon = require("luxon");
var import_utc = __toESM(require("dayjs/plugin/utc"), 1);
var import_timezone = __toESM(require("dayjs/plugin/timezone"), 1);
import_dayjs.default.extend(import_utc.default);
import_dayjs.default.extend(import_timezone.default);
var getUniversalDateTimeFormat = ({ dateTime }) => {
  var _a, _b, _c, _d;
  if (dateTime) {
    return `${(_b = (_a = (0, import_dayjs.default)(dateTime)) == null ? void 0 : _a.format) == null ? void 0 : _b.call(_a, "ddd")} ${(_d = (_c = (0, import_dayjs.default)(dateTime)) == null ? void 0 : _c.format) == null ? void 0 : _d.call(_c, "MM/DD/YYYY")}`;
  } else {
    return null;
  }
};

// src/appCalcutions/reimbursement/reimb.js
function groupReimbursementsByContractor({
  reimbursements,
  contractorArr
}) {
  if (!Array.isArray(reimbursements)) return [];
  const contractorMap = import_lodash.default.keyBy(contractorArr != null ? contractorArr : [], "_id");
  const filtered = reimbursements.filter(
    (r) => !!(r == null ? void 0 : r.contractorId) || !!(r == null ? void 0 : r.positionId)
  );
  const grouped = import_lodash.default.groupBy(
    filtered,
    (r) => (r == null ? void 0 : r.contractorId) || `pos_${r == null ? void 0 : r.positionId}`
  );
  const rows = Object.entries(grouped).map(([groupKey, items]) => {
    var _a, _b, _c, _d, _e, _f, _g, _h, _i, _j, _k;
    let claimedAmount = 0;
    let approvedAmount = 0;
    let pendings = 0;
    let rStatus = "N/A";
    const rTypesSet = /* @__PURE__ */ new Set();
    const positionsSet = /* @__PURE__ */ new Set();
    items == null ? void 0 : items.forEach((r) => {
      var _a2, _b2, _c2, _d2;
      const status = (_a2 = r == null ? void 0 : r.reImbursementStatus) == null ? void 0 : _a2.toLowerCase();
      if (["pending", "accepted"].includes(status) && typeof (r == null ? void 0 : r.claimAmount) === "number") {
        claimedAmount += (_b2 = r == null ? void 0 : r.claimAmount) != null ? _b2 : 0;
      }
      if (status === "accepted" && typeof (r == null ? void 0 : r.approvedAmount) === "number") {
        approvedAmount += (_c2 = r == null ? void 0 : r.approvedAmount) != null ? _c2 : 0;
      }
      if (status === "pending") {
        pendings += 1;
        rStatus = "Pending";
      }
      if (r == null ? void 0 : r.reImbursementType) {
        rTypesSet.add(r.reImbursementType);
      }
      if ((r == null ? void 0 : r.positionName) || (r == null ? void 0 : r.positionStartDate)) {
        const display = `${(_d2 = r == null ? void 0 : r.positionName) != null ? _d2 : "N/A"}${(r == null ? void 0 : r.positionSuffix) ? `-${r == null ? void 0 : r.positionSuffix}` : ""}`;
        if (r == null ? void 0 : r.positionName) {
          positionsSet.add(display);
        }
      }
    });
    if (rStatus === "N/A" && (items == null ? void 0 : items.length) > 0) {
      rStatus = (_b = (_a = items == null ? void 0 : items[items.length - 1]) == null ? void 0 : _a.reImbursementStatus) != null ? _b : "N/A";
    }
    const first = (_c = items == null ? void 0 : items[0]) != null ? _c : {};
    const contractorId = (_d = first == null ? void 0 : first.contractorId) != null ? _d : null;
    const contractorData = contractorId ? (_e = contractorMap == null ? void 0 : contractorMap[contractorId]) != null ? _e : {} : {};
    const statusInfo = import_lodash.default.groupBy(items != null ? items : [], "reImbursementStatus");
    const positionsArr = Array.from(positionsSet);
    return {
      contractorId,
      contractorName: (_f = contractorData == null ? void 0 : contractorData.name) != null ? _f : null,
      contractorEmail: (_g = contractorData == null ? void 0 : contractorData.email) != null ? _g : null,
      claimedAmount,
      approvedAmount,
      pendings,
      rStatus,
      rType: Array.from(rTypesSet).join(", "),
      reimbursements: items != null ? items : [],
      positionId: (_h = first == null ? void 0 : first.positionId) != null ? _h : null,
      positionName: (_i = first == null ? void 0 : first.positionName) != null ? _i : null,
      positionStartDate: (_j = first == null ? void 0 : first.positionStartDate) != null ? _j : null,
      moreNo: positionsArr.length - 3,
      positionDisplay: positionsArr.length > 3 ? [...positionsArr.slice(0, 3)].join("\n") : positionsArr.join("\n"),
      hoverData: positionsArr.length > 3 ? positionsArr.slice(3) : [],
      sessionId: groupKey,
      statusInfo: (_k = Object.entries(statusInfo != null ? statusInfo : {})) == null ? void 0 : _k.map(([key, value]) => {
        var _a2;
        return `${key}: ${(_a2 = value == null ? void 0 : value.length) != null ? _a2 : 0}`;
      }).join("\n"),
      city: (contractorData == null ? void 0 : contractorData.city) || null,
      state: (contractorData == null ? void 0 : contractorData.state) || null
    };
  });
  return rows;
}
function getReimbursementStatusTotals({ reimbursements }) {
  const groupedData = import_lodash.default.groupBy(reimbursements, "reImbursementStatus");
  let finalData = {
    approvedAmount: 0,
    claimedAmount: 0,
    pendingAmount: 0
  };
  finalData.pendingAmount = parseFloat(
    import_lodash.default.sumBy(
      groupedData == null ? void 0 : groupedData[REIMBURSEMNET_STATUS.PENDING],
      (item) => (item == null ? void 0 : item.claimAmount) || 0
    )
  ).toFixed(2);
  finalData.claimedAmount = parseFloat(
    import_lodash.default.sumBy(reimbursements, (item) => (item == null ? void 0 : item.claimAmount) || 0)
  ).toFixed(2);
  finalData.approvedAmount = parseFloat(
    import_lodash.default.sumBy(
      groupedData == null ? void 0 : groupedData[REIMBURSEMNET_STATUS.ACCEPTED],
      (item) => (item == null ? void 0 : item.approvedAmount) || 0
    )
  ).toFixed(2);
  return finalData;
}
function groupDeductionsByContractor({ deductions, contractorArr }) {
  if (!Array.isArray(deductions)) return [];
  const contractorMap = import_lodash.default.keyBy(contractorArr != null ? contractorArr : [], "_id");
  const filtered = deductions.filter(
    (d) => !!(d == null ? void 0 : d.contractorId) || !!(d == null ? void 0 : d.positionId)
  );
  const grouped = import_lodash.default.groupBy(
    filtered,
    (d) => (d == null ? void 0 : d.contractorId) || `pos_${d == null ? void 0 : d.positionId}`
  );
  const rows = Object.entries(grouped).map(([groupKey, items]) => {
    var _a, _b, _c, _d, _e;
    const first = (_a = items == null ? void 0 : items[0]) != null ? _a : {};
    const contractorId = (_b = first == null ? void 0 : first.contractorId) != null ? _b : null;
    const contractor = contractorId ? contractorMap == null ? void 0 : contractorMap[contractorId] : null;
    const positionsSet = /* @__PURE__ */ new Set();
    let totalAmount = 0;
    items == null ? void 0 : items.forEach((item) => {
      var _a2, _b2, _c2;
      const name = `${(_a2 = item == null ? void 0 : item.positionName) != null ? _a2 : "N/A"}${(item == null ? void 0 : item.positionSuffix) ? `-${item == null ? void 0 : item.positionSuffix}` : ""}`;
      const date = (_b2 = item == null ? void 0 : item.positionStartDate) != null ? _b2 : "No Start Date";
      if (item == null ? void 0 : item.positionName) {
        positionsSet.add(`${name}`);
      }
      totalAmount += (_c2 = item == null ? void 0 : item.deductionAmount) != null ? _c2 : 0;
    });
    const positionsArr = Array.from(positionsSet);
    return {
      contractorId,
      contractorName: (_c = contractor == null ? void 0 : contractor.name) != null ? _c : "N/A",
      contractorEmail: (_d = contractor == null ? void 0 : contractor.email) != null ? _d : null,
      moreNo: positionsArr.length - 3,
      positionDisplay: positionsArr.length > 3 ? [...positionsArr.slice(0, 3)].join("\n") : positionsArr.join("\n"),
      hoverData: positionsArr.length > 3 ? positionsArr.slice(3) : [],
      deductionType: "Other",
      amount: totalAmount,
      deductions: items != null ? items : [],
      positionId: (_e = first == null ? void 0 : first.positionId) != null ? _e : null,
      sessionId: groupKey,
      city: (contractor == null ? void 0 : contractor.city) || null,
      state: (contractor == null ? void 0 : contractor.state) || null
    };
  });
  return rows;
}
var ADJUSTMENT_TYPES = {
  REIMBURSEMENT: "reimbursement",
  DEDUCTION: "deduction",
  NON_TAXABLE_CHARGES: "non-taxable-charges"
};
var REIMBURSEMNET_STATUS = {
  PENDING: "Pending",
  ACCEPTED: "Accepted",
  REJECTED: "Rejected"
};
function formatReimbursementGroupedDataForPO(data) {
  return (0, import_lodash.default)(data).groupBy((item) => {
    const date = (0, import_dayjs2.default)(item.expanseDate).format("YYYY-MM-DD");
    const category = item.reImbursementCategoryType || (item == null ? void 0 : item.reImbursementType) || "N/A";
    return `${date}__${category}`;
  }).map((items, key) => {
    const [date, category] = key.split("__");
    const amount = import_lodash.default.sumBy(items, "approvedAmount") || 0;
    return `${date} - ${category} - $${amount}`;
  }).orderBy().value();
}
function formatDeductionsGroupedDataForPO(data) {
  return (0, import_lodash.default)(data).groupBy((item) => {
    const category = item.deductionCategoryType || (item == null ? void 0 : item.categoryType) || "N/A";
    return `${category}`;
  }).map((items, key) => {
    const category = key;
    const amount = import_lodash.default.sumBy(items, "deductionAmount") || 0;
    return `${category} - $${amount}`;
  }).orderBy().value();
}
function groupNonTaxableChargesByCategoryType({
  nonTaxableCharges = []
}) {
  if (!Array.isArray(nonTaxableCharges)) return [];
  const filtered = nonTaxableCharges.filter(
    (item) => !!item.nonTaxableCategoryType
  );
  const grouped = import_lodash.default.groupBy(filtered, "nonTaxableCategoryType");
  const rows = Object.entries(grouped).map(([categoryType, items]) => {
    let totalAmount = 0;
    const notesSet = /* @__PURE__ */ new Set();
    const datesSet = /* @__PURE__ */ new Set();
    items.forEach((item) => {
      totalAmount += item.nonTaxableAmount || 0;
      if (item.nonTaxableNotes) {
        notesSet.add(item.nonTaxableNotes);
      }
      if (item.nonTaxableDate) {
        const formattedDate = getUniversalDateTimeFormat({
          dateTime: item == null ? void 0 : item.nonTaxableDate
        });
        datesSet.add(formattedDate);
      }
    });
    return {
      categoryType,
      amount: totalAmount || 0,
      notes: Array.from(notesSet).join("\n"),
      dates: Array.from(datesSet).join("\n"),
      nonTaxableCharges: items
    };
  });
  return rows;
}
function getNonTaxableCategoryTotals({ nonTaxableCharges = [] }) {
  if (!Array.isArray(nonTaxableCharges))
    return {
      categoryTotal: [],
      grandTotalAmount: 0
    };
  const filteredCat = nonTaxableCharges == null ? void 0 : nonTaxableCharges.filter(
    (n) => n == null ? void 0 : n.nonTaxableCategoryType
  );
  const grouped = import_lodash.default.groupBy(filteredCat, "nonTaxableCategoryType");
  const categoryTotal = Object.entries(grouped).map(([category, items]) => {
    const total = items.reduce(
      (sum, item) => sum + (item.nonTaxableAmount || 0),
      0
    );
    return {
      category,
      total
    };
  });
  const grandTotalAmount = categoryTotal.reduce((sum, c) => sum + c.total, 0);
  return {
    categoryTotal,
    grandTotalAmount
  };
}
function getReimbursementCategoryTotals({ reimbursements = [] }) {
  if (!Array.isArray(reimbursements))
    return {
      categoryTotal: [],
      grandTotalAmount: 0
    };
  const filteredCat = reimbursements == null ? void 0 : reimbursements.filter(
    (n) => ((n == null ? void 0 : n.reImbursementCategoryType) || (n == null ? void 0 : n.reImbursementType)) && (n == null ? void 0 : n.reImburseAddInClientInvoice)
  );
  const grouped = import_lodash.default.groupBy(
    filteredCat,
    (i) => (i == null ? void 0 : i.reImbursementCategoryType) || (i == null ? void 0 : i.reImbursementType)
  );
  const categoryTotal = Object.entries(grouped).map(([category, items]) => {
    const total = items.reduce(
      (sum, item) => sum + (item.approvedAmount || 0),
      0
    );
    return {
      category,
      total
    };
  });
  const grandTotalAmount = categoryTotal.reduce((sum, c) => sum + c.total, 0);
  return {
    categoryTotal,
    grandTotalAmount
  };
}
function getDeductionCategoryTotals({ deductions = [] }) {
  if (!Array.isArray(deductions))
    return {
      categoryTotal: [],
      grandTotalAmount: 0
    };
  const filteredCat = deductions == null ? void 0 : deductions.filter(
    (n) => (n == null ? void 0 : n.deductionCategoryType) && (n == null ? void 0 : n.deductionFromClientInvoice)
  );
  const grouped = import_lodash.default.groupBy(filteredCat, (i) => i == null ? void 0 : i.deductionCategoryType);
  const categoryTotal = Object.entries(grouped).map(([category, items]) => {
    const total = items.reduce(
      (sum, item) => sum + (item.deductionAmount || 0),
      0
    );
    return {
      category,
      total
    };
  });
  const grandTotalAmount = categoryTotal.reduce((sum, c) => sum + c.total, 0);
  return {
    categoryTotal,
    grandTotalAmount
  };
}
// Annotate the CommonJS export names for ESM import in node:
0 && (module.exports = {
  ADJUSTMENT_TYPES,
  REIMBURSEMNET_STATUS,
  formatDeductionsGroupedDataForPO,
  formatReimbursementGroupedDataForPO,
  getDeductionCategoryTotals,
  getNonTaxableCategoryTotals,
  getReimbursementCategoryTotals,
  getReimbursementStatusTotals,
  groupDeductionsByContractor,
  groupNonTaxableChargesByCategoryType,
  groupReimbursementsByContractor
});
//# sourceMappingURL=reimb.cjs.map