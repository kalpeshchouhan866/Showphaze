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

// src/appCalcutions/client/clientUtils.js
var clientUtils_exports = {};
__export(clientUtils_exports, {
  getRecipient: () => getRecipient,
  getRecipientFromObj: () => getRecipientFromObj
});
module.exports = __toCommonJS(clientUtils_exports);
var getRecipient = ({ eventInfo }) => {
  var _a;
  const foundC = (_a = eventInfo == null ? void 0 : eventInfo.foundClients) == null ? void 0 : _a.find(
    (item) => (item == null ? void 0 : item._id) === (eventInfo == null ? void 0 : eventInfo.userId)
  );
  return (foundC == null ? void 0 : foundC.companyName) || (foundC == null ? void 0 : foundC.firstName) + " " + (foundC == null ? void 0 : foundC.lastName);
};
var getRecipientFromObj = ({ client }) => {
  return (client == null ? void 0 : client.companyName) || (client == null ? void 0 : client.firstName) + " " + (client == null ? void 0 : client.lastName);
};
// Annotate the CommonJS export names for ESM import in node:
0 && (module.exports = {
  getRecipient,
  getRecipientFromObj
});
//# sourceMappingURL=clientUtils.cjs.map