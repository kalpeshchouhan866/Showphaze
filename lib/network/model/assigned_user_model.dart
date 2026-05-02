class AssignedUserModel {
  String? id;
  String? email;
  String? userRole;
  bool? isGustoApproved;
  bool? smsPermissionStatus;
  bool? smsConsentStatusBySms;
  bool? isAgreementAccepted;
  String? name;
  String? preferredName;
  bool? isADPCompleted;

  AssignedUserModel({
    this.id,
    this.email,
    this.userRole,
    this.isGustoApproved,
    this.smsPermissionStatus,
    this.smsConsentStatusBySms,
    this.isAgreementAccepted,
    this.name,
    this.preferredName,
    this.isADPCompleted,
  });

  AssignedUserModel.fromJson(Map<String, dynamic> json) {
    id = json['_id'];
    email = json['email'];
    userRole = json['userRole'];
    isGustoApproved = json['isGustoApproved'];
    smsPermissionStatus = json['smsPermissionStatus'];
    smsConsentStatusBySms = json['smsConsentStatusBySms'];
    isAgreementAccepted = json['isAgreementAccepted'];
    name = json['name'];
    preferredName = json['preferredName'];
    isADPCompleted = json['isADPCompleted'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    data['email'] = email;
    data['userRole'] = userRole;
    data['isGustoApproved'] = isGustoApproved;
    data['smsPermissionStatus'] = smsPermissionStatus;
    data['smsConsentStatusBySms'] = smsConsentStatusBySms;
    data['isAgreementAccepted'] = isAgreementAccepted;
    data['name'] = name;
    data['preferredName'] = preferredName;
    data['isADPCompleted'] = isADPCompleted;
    return data;
  }
}
