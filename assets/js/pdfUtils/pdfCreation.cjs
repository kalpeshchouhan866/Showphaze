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

// src/appCalcutions/pdfUtils/pdfCreation.js
var pdfCreation_exports = {};
__export(pdfCreation_exports, {
  generatePDFOFInvoice: () => generatePDFOFInvoice,
  generatePDFOfDepositInvoice: () => generatePDFOfDepositInvoice,
  generatePDFOfEstimate: () => generatePDFOfEstimate
});
module.exports = __toCommonJS(pdfCreation_exports);
var generatePDFOfEstimate = ({
  sessions,
  client,
  terms,
  tax,
  grandTotal,
  estimate,
  pdfName
}) => {
  return null;
};
var generatePDFOfDepositInvoice = ({
  sessions,
  client,
  terms,
  tax,
  grandTotal,
  estimate,
  pdfName
}) => {
  return null;
};
var generatePDFOFInvoice = ({
  session,
  client,
  terms,
  tax,
  grandTotal,
  estimate,
  pdfName
}) => {
  return null;
};
// Annotate the CommonJS export names for ESM import in node:
0 && (module.exports = {
  generatePDFOFInvoice,
  generatePDFOfDepositInvoice,
  generatePDFOfEstimate
});
//# sourceMappingURL=pdfCreation.cjs.map