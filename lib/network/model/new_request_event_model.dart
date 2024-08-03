class NewRequestEventModel {
  List<Events>? events;
  int? currentPage;
  int? totalPages;
  int? totalEvents;

  NewRequestEventModel(
      {this.events, this.currentPage, this.totalPages, this.totalEvents});

  NewRequestEventModel.fromJson(Map<String, dynamic> json) {
    if (json['events'] != null) {
      events = <Events>[];
      json['events'].forEach((v) {
        events!.add(new Events.fromJson(v));
      });
    }
    currentPage = json['currentPage'];
    totalPages = json['totalPages'];
    totalEvents = json['totalEvents'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.events != null) {
      data['events'] = this.events!.map((v) => v.toJson()).toList();
    }
    data['currentPage'] = this.currentPage;
    data['totalPages'] = this.totalPages;
    data['totalEvents'] = this.totalEvents;
    return data;
  }
}

class Events {
  String? sId;
  String? contactInformationId;
  List<String>? sessionId;
  List<String>? assignedCoordinatorId;
  List<String>? assignedContractorId;
  String? eventName;
  String? eventStart;
  String? eventEnd;
  String? venue;
  String? poNumber;
  String? venueAddressLine1;
  String? venueAddressLine2;
  String? venueCity;
  String? venueState;
  String? venueZipCode;
  bool? approved;
  bool? isRejected;
  bool? clientApproved;
  bool? submitted;
  bool? isDeleted;
  bool? isEstimateGenerated;
  bool? isEventEditedAfterEstimate;
  int? newEstimateRequestValue;
  bool? isNewEstimateRequest;
  bool? showContractorInitials;
  bool? markEventComplete;
  String? eventTimezone;
  int? jobNumber;
  List<String>? estimate;
  List<String>? estimateChat;
  String? createdAt;
  String? updatedAt;
  int? iV;
  String? userId;
  ContactInformation? contactInformation;
  ClientDetail? clientDetail;

  Events(
      {this.sId,
        this.contactInformationId,
        this.sessionId,
        this.assignedCoordinatorId,
        this.assignedContractorId,
        this.eventName,
        this.eventStart,
        this.eventEnd,
        this.venue,
        this.poNumber,
        this.venueAddressLine1,
        this.venueAddressLine2,
        this.venueCity,
        this.venueState,
        this.venueZipCode,
        this.approved,
        this.isRejected,
        this.clientApproved,
        this.submitted,
        this.isDeleted,
        this.isEstimateGenerated,
        this.isEventEditedAfterEstimate,
        this.newEstimateRequestValue,
        this.isNewEstimateRequest,
        this.showContractorInitials,
        this.markEventComplete,
        this.eventTimezone,
        this.jobNumber,
        this.estimate,
        this.estimateChat,
        this.createdAt,
        this.updatedAt,
        this.iV,
        this.userId,
        this.contactInformation,
        this.clientDetail});

  Events.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    contactInformationId = json['contactInformationId'];
    sessionId = json['sessionId'] != null ? List<String>.from(json['sessionId']) : null;
    assignedCoordinatorId = json['assignedCoordinatorId'] != null ? List<String>.from(json['assignedCoordinatorId']) : null;
    assignedContractorId = json['assignedContractorId'] != null ? List<String>.from(json['assignedContractorId']) : null;
    eventName = json['eventName'];
    eventStart = json['eventStart'];
    eventEnd = json['eventEnd'];
    venue = json['venue'];
    poNumber = json['poNumber'];
    venueAddressLine1 = json['venueAddressLine1'];
    venueAddressLine2 = json['venueAddressLine2'];
    venueCity = json['venueCity'];
    venueState = json['venueState'];
    venueZipCode = json['venueZipCode'];
    approved = json['approved'];
    isRejected = json['isRejected'];
    clientApproved = json['clientApproved'];
    submitted = json['submitted'];
    isDeleted = json['isDeleted'];
    isEstimateGenerated = json['isEstimateGenerated'];
    isEventEditedAfterEstimate = json['isEventEditedAfterEstimate'];
    newEstimateRequestValue = json['newEstimateRequestValue'];
    isNewEstimateRequest = json['isNewEstimateRequest'];
    showContractorInitials = json['showContractorInitials'];
    markEventComplete = json['markEventComplete'];
    eventTimezone = json['eventTimezone'];
    jobNumber = json['jobNumber'];
    estimate = json['estimate'] != null
        ? List<String>.from(
        (json['estimate'] as List).map((item) => item.toString()))
        : null;
    estimateChat = json['estimateChat'] != null
        ? List<String>.from(
        (json['estimateChat'] as List).map((item) => item.toString()))
        : null;
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
    userId = json['userId'];
    contactInformation = json['contactInformation'] != null
        ? new ContactInformation.fromJson(json['contactInformation'])
        : null;
    clientDetail = json['clientDetail'] != null
        ? new ClientDetail.fromJson(json['clientDetail'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['contactInformationId'] = this.contactInformationId;
    data['sessionId'] = this.sessionId;
    data['assignedCoordinatorId'] = this.assignedCoordinatorId;
    data['assignedContractorId'] = this.assignedContractorId;
    data['eventName'] = this.eventName;
    data['eventStart'] = this.eventStart;
    data['eventEnd'] = this.eventEnd;
    data['venue'] = this.venue;
    data['poNumber'] = this.poNumber;
    data['venueAddressLine1'] = this.venueAddressLine1;
    data['venueAddressLine2'] = this.venueAddressLine2;
    data['venueCity'] = this.venueCity;
    data['venueState'] = this.venueState;
    data['venueZipCode'] = this.venueZipCode;
    data['approved'] = this.approved;
    data['isRejected'] = this.isRejected;
    data['clientApproved'] = this.clientApproved;
    data['submitted'] = this.submitted;
    data['isDeleted'] = this.isDeleted;
    data['isEstimateGenerated'] = this.isEstimateGenerated;
    data['isEventEditedAfterEstimate'] = this.isEventEditedAfterEstimate;
    data['newEstimateRequestValue'] = this.newEstimateRequestValue;
    data['isNewEstimateRequest'] = this.isNewEstimateRequest;
    data['showContractorInitials'] = this.showContractorInitials;
    data['markEventComplete'] = this.markEventComplete;
    data['eventTimezone'] = this.eventTimezone;
    data['jobNumber'] = this.jobNumber;
    data['estimate'] = this.estimate;
    data['estimateChat'] = this.estimateChat;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    data['userId'] = this.userId;
    if (this.contactInformation != null) {
      data['contactInformation'] = this.contactInformation!.toJson();
    }
    if (this.clientDetail != null) {
      data['clientDetail'] = this.clientDetail!.toJson();
    }
    return data;
  }
}

class ContactInformation {
  String? sId;
  String? firstName;
  String? lastName;
  String? mobile;
  String? email;
  String? company;
  bool? isDeleted;
  String? createdAt;
  String? updatedAt;
  int? iV;
  String? eventId;

  ContactInformation(
      {this.sId,
        this.firstName,
        this.lastName,
        this.mobile,
        this.email,
        this.company,
        this.isDeleted,
        this.createdAt,
        this.updatedAt,
        this.iV,
        this.eventId});

  ContactInformation.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    mobile = json['mobile'];
    email = json['email'];
    company = json['company'];
    isDeleted = json['isDeleted'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
    eventId = json['eventId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['mobile'] = this.mobile;
    data['email'] = this.email;
    data['company'] = this.company;
    data['isDeleted'] = this.isDeleted;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    data['eventId'] = this.eventId;
    return data;
  }
}

class ClientDetail {
  EmailNotificationPreference? emailNotificationPreference;
  String? sId;
  List<String>? eventId;
  String? firstName;
  String? lastName;
  String? email;
  String? password;
  String? mobile;
  List<String>? citiesAbleToWork;
  String? companyName;
  String? userRole;
  bool? isActive;
  bool? isDeleted;
  bool? isApproved;
  String? createdBy;
  bool? isTwoFactorAuthentication;
  bool? otpUsed;
  List<String>? preferredPositions;
  String? createdAt;
  String? updatedAt;
  int? iV;

  ClientDetail(
      {this.emailNotificationPreference,
        this.sId,
        this.eventId,
        this.firstName,
        this.lastName,
        this.email,
        this.password,
        this.mobile,
        this.citiesAbleToWork,
        this.companyName,
        this.userRole,
        this.isActive,
        this.isDeleted,
        this.isApproved,
        this.createdBy,
        this.isTwoFactorAuthentication,
        this.otpUsed,
        this.preferredPositions,
        this.createdAt,
        this.updatedAt,
        this.iV});

  ClientDetail.fromJson(Map<String, dynamic> json) {
    emailNotificationPreference = json['emailNotificationPreference'] != null
        ? new EmailNotificationPreference.fromJson(
        json['emailNotificationPreference'])
        : null;
    sId = json['_id'];
    eventId = json['eventId'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    email = json['email'];
    password = json['password'];
    mobile = json['mobile'];
    citiesAbleToWork = json['citiesAbleToWork'].cast<String>();
    companyName = json['companyName'];
    userRole = json['userRole'];
    isActive = json['isActive'];
    isDeleted = json['isDeleted'];
    isApproved = json['isApproved'];
    createdBy = json['createdBy'];
    isTwoFactorAuthentication = json['isTwoFactorAuthentication'];
    otpUsed = json['otpUsed'];
    preferredPositions = json['preferredPositions'].cast<String>();
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.emailNotificationPreference != null) {
      data['emailNotificationPreference'] =
          this.emailNotificationPreference!.toJson();
    }
    data['_id'] = this.sId;
    data['eventId'] = this.eventId;
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['email'] = this.email;
    data['password'] = this.password;
    data['mobile'] = this.mobile;
    data['citiesAbleToWork'] = this.citiesAbleToWork;
    data['companyName'] = this.companyName;
    data['userRole'] = this.userRole;
    data['isActive'] = this.isActive;
    data['isDeleted'] = this.isDeleted;
    data['isApproved'] = this.isApproved;
    data['createdBy'] = this.createdBy;
    data['isTwoFactorAuthentication'] = this.isTwoFactorAuthentication;
    data['otpUsed'] = this.otpUsed;
    data['preferredPositions'] = this.preferredPositions;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    return data;
  }
}

class EmailNotificationPreference {
  bool? isProfileLogin;
  bool? isEventAdd;
  bool? isEventUpdate;
  bool? isGenerateEstimate;

  EmailNotificationPreference(
      {this.isProfileLogin,
        this.isEventAdd,
        this.isEventUpdate,
        this.isGenerateEstimate});

  EmailNotificationPreference.fromJson(Map<String, dynamic> json) {
    isProfileLogin = json['isProfileLogin'];
    isEventAdd = json['isEventAdd'];
    isEventUpdate = json['isEventUpdate'];
    isGenerateEstimate = json['isGenerateEstimate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['isProfileLogin'] = this.isProfileLogin;
    data['isEventAdd'] = this.isEventAdd;
    data['isEventUpdate'] = this.isEventUpdate;
    data['isGenerateEstimate'] = this.isGenerateEstimate;
    return data;
  }
}
