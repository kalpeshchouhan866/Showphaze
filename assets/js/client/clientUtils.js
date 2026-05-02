// src/appCalcutions/client/clientUtils.js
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
export {
  getRecipient,
  getRecipientFromObj
};
//# sourceMappingURL=clientUtils.js.map