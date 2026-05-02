class ApprovedEventModel {
  List<ApprovedEvents>? events;
  int? currentPage;
  int? totalPages;
  int? totalEvents;

  ApprovedEventModel(
      {this.events, this.currentPage, this.totalPages, this.totalEvents});

  ApprovedEventModel.fromJson(Map<String, dynamic> json) {
    if (json['events'] != null) {
      events = <ApprovedEvents>[];
      json['events'].forEach((v) {
        events!.add(ApprovedEvents.fromJson(v));
      });
    }
    currentPage = json['currentPage'];
    totalPages = json['totalPages'];
    totalEvents = json['totalEvents'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (events != null) {
      data['events'] = events!.map((v) => v.toJson()).toList();
    }
    data['currentPage'] = currentPage;
    data['totalPages'] = totalPages;
    data['totalEvents'] = totalEvents;
    return data;
  }
}

class ApprovedEvents {
  Location? location;
  String? sId;
  List<UserId>? secUserId;
  ContactInformationId? contactInformationId;
  List<String>? sessionId;
  List<AssignedCoordinatorId>? assignedCoordinatorId;
  List<Null>? assignedContractorId;
  String? eventName;
  String? eventStart;
  String? eventEnd;
  String? venue;
  String? poNumber;
  String? venueAddressLine1;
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
  num? newEstimateRequestValue; // Changed from int? to num?
  bool? isNewEstimateRequest;
  bool? showContractorInitials;
  bool? markEventComplete;
  String? eventTimezone;
  num? jobNumber; // Changed from int? to num?
  bool? isSessionSkipped;
  List<Estimate>? estimate;
  List<ApprovedEstimateChat>? estimateChat;
  String? createdAt;
  String? updatedAt;
  num? iV; // Changed from int? to num?
  String? venueAddressLine2;
  UserId? userId;
  num? estimatedProfit; // Changed from int? to num?
  num? grandTotalEstimate; // Changed from int? to num?
  ContactInformation? contactInformation;
  ClientDetail? clientDetail;
  bool? eventEditedByClient;

  ApprovedEvents(
      {this.location,
      this.sId,
      this.secUserId,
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
      this.isSessionSkipped,
      this.estimate,
      this.estimateChat,
      this.createdAt,
      this.updatedAt,
      this.iV,
      this.venueAddressLine2,
      this.userId,
      this.estimatedProfit,
      this.grandTotalEstimate,
      this.contactInformation,
      this.eventEditedByClient,
      this.clientDetail});

  ApprovedEvents.fromJson(Map<String, dynamic> json) {
    location =
        json['location'] != null ? Location.fromJson(json['location']) : null;
    sId = json['_id'];
    secUserId = json['secUserId'] != null
        ? (json['secUserId'] as List<dynamic>)
            .map((e) => UserId.fromJson(e))
            .toList()
        : null;
    contactInformationId = json['contactInformationId'] != null
        ? ContactInformationId.fromJson(json['contactInformationId'])
        : null;
    sessionId =
        json['sessionId'] != null ? List<String>.from(json['sessionId']) : null;
    assignedCoordinatorId = json['assignedCoordinatorId'] != null
        ? (json['assignedCoordinatorId'] as List<dynamic>)
            .map((e) => AssignedCoordinatorId.fromJson(e))
            .toList()
        : null;
    assignedContractorId = (json['assignedContractorId'] != null
            ? List<String>.from(json['assignedContractorId'])
            : null)
        ?.cast<Null>();
    eventName = json['eventName'];
    eventStart = json['eventStart'];
    eventEnd = json['eventEnd'];
    venue = json['venue'];
    poNumber = json['poNumber'];
    venueAddressLine1 = json['venueAddressLine1'];
    venueCity = json['venueCity'];
    venueState = json['venueState'];
    venueZipCode = json['venueZipCode'];
    approved = json['approved'];
    isRejected = json['isRejected'];
    clientApproved = json['clientApproved'];
    eventEditedByClient = json['eventEditedByClient'] ?? false;
    submitted = json['submitted'];
    isDeleted = json['isDeleted'];
    isEstimateGenerated = json['isEstimateGenerated'];
    isEventEditedAfterEstimate = json['isEventEditedAfterEstimate'];
    newEstimateRequestValue = json['newEstimateRequestValue'] != null
        ? (json['newEstimateRequestValue'] as num)
        : null;
    isNewEstimateRequest = json['isNewEstimateRequest'];
    showContractorInitials = json['showContractorInitials'];
    markEventComplete = json['markEventComplete'];
    eventTimezone = json['eventTimezone'];
    jobNumber = json['jobNumber'] != null ? (json['jobNumber'] as num) : null;
    isSessionSkipped = json['isSessionSkipped'];
    estimate = json['estimate'] != null
        ? List<Estimate>.from(json['estimate'].map((v) => Estimate.fromJson(v)))
        : null;
    estimateChat = json['estimateChat'] != null
        ? List<ApprovedEstimateChat>.from(
            json['estimateChat'].map((v) => ApprovedEstimateChat.fromJson(v)))
        : null;
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'] != null ? (json['__v'] as num) : null;
    venueAddressLine2 = json['venueAddressLine2'];
    userId = json['userId'] != null ? UserId.fromJson(json['userId']) : null;
    estimatedProfit = json['estimatedProfit'] != null
        ? (json['estimatedProfit'] as num)
        : null;
    grandTotalEstimate = json['grandTotalEstimate'] != null
        ? (json['grandTotalEstimate'] as num)
        : null;
    contactInformation = json['contactInformation'] != null
        ? ContactInformation.fromJson(json['contactInformation'])
        : null;
    clientDetail = json['clientDetail'] != null
        ? ClientDetail.fromJson(json['clientDetail'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (location != null) {
      data['location'] = location!.toJson();
    }
    data['_id'] = sId;
    data['secUserId'] = secUserId;
    data['contactInformationId'] = contactInformationId;
    data['sessionId'] = sessionId;
    data['assignedCoordinatorId'] = assignedCoordinatorId;
    data['assignedContractorId'] = assignedContractorId;
    data['eventName'] = eventName;
    data['eventStart'] = eventStart;
    data['eventEnd'] = eventEnd;
    data['venue'] = venue;
    data['poNumber'] = poNumber;
    data['venueAddressLine1'] = venueAddressLine1;
    data['venueCity'] = venueCity;
    data['venueState'] = venueState;
    data['venueZipCode'] = venueZipCode;
    data['approved'] = approved;
    data['isRejected'] = isRejected;
    data['clientApproved'] = clientApproved;
    data['submitted'] = submitted;
    data['isDeleted'] = isDeleted;
    data['isEstimateGenerated'] = isEstimateGenerated;
    data['isEventEditedAfterEstimate'] = isEventEditedAfterEstimate;
    data['newEstimateRequestValue'] = newEstimateRequestValue;
    data['isNewEstimateRequest'] = isNewEstimateRequest;
    data['showContractorInitials'] = showContractorInitials;
    data['markEventComplete'] = markEventComplete;
    data['eventTimezone'] = eventTimezone;
    data['jobNumber'] = jobNumber;
    data['isSessionSkipped'] = isSessionSkipped;
    data['eventEditedByClient'] = eventEditedByClient;

    if (estimate != null) {
      data['estimate'] = estimate!.map((v) => v.toJson()).toList();
    }

    if (estimateChat != null) {
      data['estimateChat'] = estimateChat!.map((v) => v.toJson()).toList();
    }

    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    data['venueAddressLine2'] = venueAddressLine2;
    data['userId'] = userId;
    data['estimatedProfit'] = estimatedProfit;
    data['grandTotalEstimate'] = grandTotalEstimate;

    if (contactInformation != null) {
      data['contactInformation'] = contactInformation!.toJson();
    }

    if (clientDetail != null) {
      data['clientDetail'] = clientDetail!.toJson();
    }

    return data;
  }
}

class UserId {
  String? id;
  String? firstName;
  String? lastName;
  String? email;
  String? mobile;
  String? companyName;

  UserId({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.mobile,
    this.companyName,
  });

  factory UserId.fromJson(Map<String, dynamic> json) {
    return UserId(
      id: json['_id'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      email: json['email'] as String?,
      mobile: json['mobile'] as String?,
      companyName: json['companyName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'mobile': mobile,
      'companyName': companyName,
    };
  }
}

class ContactInformationId {
  String? id;
  String? firstName;
  String? lastName;
  String? mobile;
  String? email;
  String? company;

  ContactInformationId({
    this.id,
    this.firstName,
    this.lastName,
    this.mobile,
    this.email,
    this.company,
  });

  factory ContactInformationId.fromJson(Map<String, dynamic> json) {
    return ContactInformationId(
      id: json['_id'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      mobile: json['mobile'] as String?,
      email: json['email'] as String?,
      company: json['company'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'mobile': mobile,
      'email': email,
      'company': company,
    };
  }
}

class AssignedCoordinatorId {
  String? id;
  String? fullName;
  String? email;
  String? mobile;

  AssignedCoordinatorId({
    this.id,
    this.fullName,
    this.email,
    this.mobile,
  });

  factory AssignedCoordinatorId.fromJson(Map<String, dynamic> json) {
    return AssignedCoordinatorId(
      id: json['_id'] as String?,
      fullName: json['fullName'] as String?,
      email: json['email'] as String?,
      mobile: json['mobile'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'fullName': fullName,
      'email': email,
      'mobile': mobile,
    };
  }
}

// class Terms {
//   int? halfDayHours;
//   int? fullDayHours;
//   double? overTimeHours;
//
//   Terms({this.halfDayHours, this.fullDayHours, this.overTimeHours});
//
//   Terms.fromJson(Map<String, dynamic> json) {
//     halfDayHours = json['halfDayHours'];
//     fullDayHours = json['fullDayHours'];
//     overTimeHours = json['overTimeHours'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['halfDayHours'] = halfDayHours;
//     data['fullDayHours'] = fullDayHours;
//     data['overTimeHours'] = overTimeHours;
//     return data;
//   }
// }
//
// class Tax {
//   String? taxName;
//   int? taxValue;
//
//   Tax({this.taxName, this.taxValue});
//
//   Tax.fromJson(Map<String, dynamic> json) {
//     taxName = json['taxName'];
//     taxValue = json['taxValue'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['taxName'] = taxName;
//     data['taxValue'] = taxValue;
//     return data;
//   }
// }

class Location {
  String? latitude;
  String? longitude;

  Location({this.latitude, this.longitude});

  Location.fromJson(Map<String, dynamic> json) {
    latitude = json['latitude'];
    longitude = json['longitude'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    return data;
  }
}

class Estimate {
  String? sessionId;
  num? estimateSession;
  String? sId;

  Estimate({this.sessionId, this.estimateSession, this.sId});

  Estimate.fromJson(Map<String, dynamic> json) {
    sessionId = json['sessionId'];
    estimateSession = json['estimateSession'] != null
        ? (json['estimateSession'] is int
            ? json['estimateSession'] as int
            : (json['estimateSession'] as num).toDouble())
        : null;
    sId = json['_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['sessionId'] = sessionId;
    data['estimateSession'] = estimateSession;
    data['_id'] = sId;
    return data;
  }
}

class ApprovedEstimateChat {
  String? comment;
  String? name;
  String? clientId;
  String? sId;
  String? createdAt;
  String? updatedAt;
  String? adminId;

  ApprovedEstimateChat(
      {this.comment,
      this.name,
      this.clientId,
      this.sId,
      this.createdAt,
      this.updatedAt,
      this.adminId});

  ApprovedEstimateChat.fromJson(Map<String, dynamic> json) {
    comment = json['comment'];
    name = json['name'];
    clientId = json['clientId'];
    sId = json['_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    adminId = json['adminId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['comment'] = comment;
    data['name'] = name;
    data['clientId'] = clientId;
    data['_id'] = sId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['adminId'] = adminId;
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['mobile'] = mobile;
    data['email'] = email;
    data['company'] = company;
    data['isDeleted'] = isDeleted;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    data['eventId'] = eventId;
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
  String? otpGenerationTime;
  String? otpSecret;
  String? profileImage;
  String? response;
  List<String>? roleExperience;
  bool? isContractorFormCompleted;
  bool? isCareerGoalsAdded;
  bool? isPersonalInformationAdded;
  bool? isRoleInformationAdded;
  bool? ownCompany;
  bool? workIndividual;
  bool? isNewContractor;
  List<String>? deviceToken;
  String? otp;
  String? otpExpiration;
  String? deletedBy;
  String? recoveredBy;
  String? contractorType;
  List<String>? certifications;
  String? city;
  String? einNumber;
  String? mailingAddress;
  String? state;
  String? zipCode;
  String? fullName;
  List<String>? mediaFiles;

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
      this.city,
      this.einNumber,
      this.mailingAddress,
      this.state,
      this.zipCode,
      this.fullName,
      this.iV});

  ClientDetail.fromJson(Map<String, dynamic> json) {
    emailNotificationPreference = json['emailNotificationPreference'] != null
        ? EmailNotificationPreference.fromJson(
            json['emailNotificationPreference'])
        : null;
    sId = json['_id'];
    eventId =
        json['eventId'] != null ? List<String>.from(json['eventId']) : null;
    firstName = json['firstName'];
    lastName = json['lastName'];
    email = json['email'];
    password = json['password'];
    mobile = json['mobile'];
    citiesAbleToWork = json['citiesAbleToWork'] != null
        ? List<String>.from(json['citiesAbleToWork'])
        : null;
    companyName = json['companyName'];
    userRole = json['userRole'];
    isActive = json['isActive'];
    isDeleted = json['isDeleted'];
    isApproved = json['isApproved'];
    createdBy = json['createdBy'];
    isTwoFactorAuthentication = json['isTwoFactorAuthentication'];
    otpUsed = json['otpUsed'];
    preferredPositions = json['preferredPositions'] != null
        ? List<String>.from(json['preferredPositions'])
        : null;
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    city = json['city'];
    einNumber = json['einNumber'] != null ? json['einNumber'].toString() : "";
    mailingAddress = json['mailingAddress'];
    state = json['state'];
    zipCode = json['zipCode'];
    fullName = json['fullName'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (emailNotificationPreference != null) {
      data['emailNotificationPreference'] =
          emailNotificationPreference!.toJson();
    }
    data['_id'] = sId;
    data['eventId'] = eventId;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['email'] = email;
    data['password'] = password;
    data['mobile'] = mobile;
    data['citiesAbleToWork'] = citiesAbleToWork;
    data['companyName'] = companyName;
    data['userRole'] = userRole;
    data['isActive'] = isActive;
    data['isDeleted'] = isDeleted;
    data['isApproved'] = isApproved;
    data['createdBy'] = createdBy;
    data['isTwoFactorAuthentication'] = isTwoFactorAuthentication;
    data['otpUsed'] = otpUsed;
    data['preferredPositions'] = preferredPositions;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['city'] = city;
    data['einNumber'] = einNumber;
    data['mailingAddress'] = mailingAddress;
    data['state'] = state;
    data['zipCode'] = zipCode;
    data['fullName'] = fullName;
    data['__v'] = iV;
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['isProfileLogin'] = isProfileLogin;
    data['isEventAdd'] = isEventAdd;
    data['isEventUpdate'] = isEventUpdate;
    data['isGenerateEstimate'] = isGenerateEstimate;
    return data;
  }
}
