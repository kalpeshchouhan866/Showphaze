class OpportunitiesModel {
  String? sId;
  String? firstName;
  String? middleName;
  String? lastName;
  String? email;
  String? mobile;
  String? companyName;
  bool? isGustoApproved;
  bool? isApproved;
  bool? isInviteContractor;
  bool? isADPCompleted;
  bool? isActive;
  String? contractorId;
  String? preferredName;
  String? preferredname;
  String? updatedDate;
  OpportunityResponse? response;
  String? positionId;
  String? positionName;
  String? startDate;
  String? contractorType;
  String? workBookId;

  String? timeIn;
  String? timeEnd;
  String? complexity;
  String? attire;
  String? info;
  String? comments;
  String? location;
  String? eventTimeZone;
  String? opportunityId;
  String? eventName;
  String? clientName;
  String? coordinatorName;
  String? timeOut;
  String? sessionId;
  String? id;
  String? lat;
  String? long;
  bool? pending;
  bool? applied;
  bool? declined;
  String? eventLocation;
  bool? isContractorRestricted;
  bool? isContractorFlagged;
  String? restrictedRemark;
  String? flaggedRemark;
  String? profileId;
  bool? smsConsentStatusBySms;
  bool? smsPermissionStatus;
  bool? smsOptedOut;
  bool? isAgreementAccepted;

  OpportunitiesModel({
    this.sId,
    this.firstName,
    this.middleName,
    this.lastName,
    this.email,
    this.mobile,
    this.eventTimeZone,
    this.companyName,
    this.contractorId,
    this.preferredName,
    this.preferredname,
    this.contractorType,
    this.updatedDate,
    this.response,
    this.positionId,
    this.isGustoApproved,
    this.isActive,
    this.isInviteContractor,
    this.isApproved,
    this.isADPCompleted,
    this.positionName,
    this.startDate,
    this.timeIn,
    this.timeEnd,
    this.complexity,
    this.attire,
    this.info,
    this.comments,
    this.location,
    this.opportunityId,
    this.eventName,
    this.clientName,
    this.coordinatorName,
    this.timeOut,
    this.sessionId,
    this.id,
    this.lat,
    this.long,
    this.pending,
    this.applied,
    this.declined,
    this.eventLocation,
    this.isContractorRestricted,
    this.isContractorFlagged,
    this.restrictedRemark,
    this.flaggedRemark,
    this.profileId,
    this.workBookId,
    this.smsConsentStatusBySms,
    this.smsPermissionStatus,
    this.smsOptedOut,
    this.isAgreementAccepted,
  });

  OpportunitiesModel.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    firstName = json['firstName'];
    middleName = json['middleName'];
    lastName = json['lastName'];
    email = json['email'];
    mobile = json['mobile'];
    companyName = json['companyName'];
    eventTimeZone = json['eventTimeZone'];
    isInviteContractor = json['isInviteContractor'];
    contractorId = json['contractorId'];
    preferredName = json['preferredName'];
    preferredname = json['preferredname'];
    contractorType = json['contractorType'];
    isGustoApproved = json['isGustoApproved'];
    isActive = json['isActive'];
    isApproved = json['isApproved'];
    isADPCompleted = json['isADPCompleted'];

    updatedDate = json['updatedDate'];
    response = json['response'] != null
        ? OpportunityResponse.fromJson(json['response'])
        : null;
    positionId = json['positionId'];
    positionName = json['positionName'];
    startDate = json['startDate'];
    timeIn = json['timeIn'];
    timeEnd = json['timeEnd'] ?? json['timeOut'];
    complexity = json['complexity'];
    attire = json['attire'];
    info = json['info'];
    comments = json['comments'];
    location = json['location'];
    opportunityId = json['opportunityId'];
    eventName = json['eventName'];
    clientName = json['clientName'];
    coordinatorName = json['coordinatorName'];
    timeOut = json['timeOut'];
    sessionId = json['sessionId'];
    id = json['id'];
    lat = json['lat'];
    long = json['long'];
    pending = json['pending'];
    applied = json['applied'];
    declined = json['declined'];
    eventLocation = json['eventLocation'];
    isContractorRestricted = json['isContractorRestricted'];
    isContractorFlagged = json['isContractorFlagged'];
    restrictedRemark = json['restrictedRemark'];
    flaggedRemark = json['flaggedRemark'];
    profileId = json['profileId'];
    workBookId = json['workBookId'];
    smsConsentStatusBySms = json['smsConsentStatusBySms'];
    smsPermissionStatus = json['smsPermissionStatus'];
    smsOptedOut = json['smsOptedOut'];
    isAgreementAccepted = json['isAgreementAccepted'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['firstName'] = firstName;
    data['middleName'] = middleName;
    data['lastName'] = lastName;
    data['eventTimeZone'] = eventTimeZone;
    data['email'] = email;
    data['mobile'] = mobile;
    data['companyName'] = companyName;
    data['isGustoApproved'] = isGustoApproved;
    data['isActive'] = isActive;
    data['isApproved'] = isApproved;
    data['isADPCompleted'] = isADPCompleted;
    data['isInviteContractor'] = isInviteContractor;
    data['contractorId'] = contractorId;
    data['preferredName'] = preferredName;
    data['preferredname'] = preferredname;
    data['updatedDate'] = updatedDate;
    if (response != null) {
      data['response'] = response!.toJson();
    }
    data['positionId'] = positionId;
    data['positionName'] = positionName;
    data['startDate'] = startDate;
    data['timeIn'] = timeIn;
    data['timeEnd'] = timeEnd;
    data['complexity'] = complexity;
    data['attire'] = attire;
    data['info'] = info;
    data['comments'] = comments;
    data['location'] = location;
    data['opportunityId'] = opportunityId;
    data['eventName'] = eventName;
    data['clientName'] = clientName;
    data['coordinatorName'] = coordinatorName;
    data['timeOut'] = timeOut;
    data['sessionId'] = sessionId;
    data['contractorType'] = contractorType;
    data['id'] = id;
    data['lat'] = lat;
    data['long'] = long;
    data['pending'] = pending;
    data['applied'] = applied;
    data['declined'] = declined;
    data['eventLocation'] = eventLocation;
    data['isContractorRestricted'] = isContractorRestricted;
    data['isContractorFlagged'] = isContractorFlagged;
    data['restrictedRemark'] = restrictedRemark;
    data['flaggedRemark'] = flaggedRemark;
    data['profileId'] = profileId;
    data['workBookId'] = workBookId;
    data['smsConsentStatusBySms'] = smsConsentStatusBySms;
    data['smsPermissionStatus'] = smsPermissionStatus;
    data['smsOptedOut'] = smsOptedOut;
    data['isAgreementAccepted'] = isAgreementAccepted;
    return data;
  }
}

class OpportunityResponse {
  bool? pending;
  bool? applied;
  bool? declined;

  OpportunityResponse({this.pending, this.applied, this.declined});

  OpportunityResponse.fromJson(Map<String, dynamic> json) {
    pending = json['pending'];
    applied = json['applied'];
    declined = json['declined'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['pending'] = pending;
    data['applied'] = applied;
    data['declined'] = declined;
    return data;
  }
}
