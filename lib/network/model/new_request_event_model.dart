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
        events!.add(Events.fromJson(v));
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

class Events {
  String? sId;
  String? eventName;
  String? eventStart;
  String? eventEnd;
  String? venue;
  String? venueAddressLine1;
  String? venueAddressLine2;
  String? venueCity;
  String? venueState;
  String? venueZipCode;
  String? poNumber;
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
  bool? isSessionSkipped;
  Location? location;
  List<dynamic>? estimate;
  List<dynamic>? estimateChat;
  String? createdAt;
  String? updatedAt;
  ClientDetail? clientDetail;
  ContactInformation? contactInformation;
  List<String>? sessionId;
  String? userId;
  String? contactInformationId;
  bool? eventEditedByClient;
  List<dynamic>? assignedCoordinatorId;

  Events({
    this.sId,
    this.eventName,
    this.eventStart,
    this.eventEnd,
    this.venue,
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
    this.poNumber,
    this.isEstimateGenerated,
    this.isEventEditedAfterEstimate,
    this.newEstimateRequestValue,
    this.isNewEstimateRequest,
    this.showContractorInitials,
    this.markEventComplete,
    this.eventTimezone,
    this.jobNumber,
    this.isSessionSkipped,
    this.location,
    this.estimate,
    this.estimateChat,
    this.createdAt,
    this.updatedAt,
    this.clientDetail,
    this.contactInformation,
    this.sessionId,
    this.userId,
    this.contactInformationId,
    this.assignedCoordinatorId,
    this.eventEditedByClient,
  });

  factory Events.fromJson(Map<String, dynamic> json) {
    return Events(
      sId: json['_id'],
      eventName: json['eventName'],
      eventStart: json['eventStart'],
      eventEnd: json['eventEnd'],
      venue: json['venue'],
      venueAddressLine1: json['venueAddressLine1'],
      venueAddressLine2: json['venueAddressLine2'],
      venueCity: json['venueCity'],
      venueState: json['venueState'],
      venueZipCode: json['venueZipCode'],
      approved: json['approved'],
      isRejected: json['isRejected'],
      clientApproved: json['clientApproved'],
      submitted: json['submitted'],
      isDeleted: json['isDeleted'],
      poNumber: json['poNumber'],
      isEstimateGenerated: json['isEstimateGenerated'],
      isEventEditedAfterEstimate: json['isEventEditedAfterEstimate'],
      newEstimateRequestValue: json['newEstimateRequestValue'],
      isNewEstimateRequest: json['isNewEstimateRequest'],
      showContractorInitials: json['showContractorInitials'],
      markEventComplete: json['markEventComplete'],
      eventTimezone: json['eventTimezone'],
      jobNumber: json['jobNumber'],
      isSessionSkipped: json['isSessionSkipped'],
      location:
          json['location'] != null ? Location.fromJson(json['location']) : null,
      estimate: json['estimate'],
      estimateChat: json['estimateChat'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      clientDetail: json['clientDetail'] != null
          ? ClientDetail.fromJson(json['clientDetail'])
          : null,
      contactInformation: json['contactInformation'] != null
          ? ContactInformation.fromJson(json['contactInformation'])
          : null,
      userId: json['userId'],
      contactInformationId: json['contactInformationId'],
      sessionId: json['sessionId'] != null
          ? (json['sessionId'] is List
              ? List<String>.from(json['sessionId'])
              : [
                  json['sessionId'] is String ? json['sessionId'] : ''
                ]) // Handle case where it's a string
          : null,
      assignedCoordinatorId: json['assignedCoordinatorId'] != null
          ? (json['assignedCoordinatorId'] is List
              ? List<dynamic>.from(json['assignedCoordinatorId'])
              : [
                  json['assignedCoordinatorId'] is String
                      ? json['assignedCoordinatorId']
                      : ''
                ]) // Handle case where it's a string
          : null,
      eventEditedByClient: json['eventEditedByClient'] ?? false,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      '_id': sId,
      'eventName': eventName,
      'eventStart': eventStart,
      'eventEnd': eventEnd,
      'venue': venue,
      'venueAddressLine1': venueAddressLine1,
      'venueAddressLine2': venueAddressLine2,
      'venueCity': venueCity,
      'venueState': venueState,
      'venueZipCode': venueZipCode,
      'approved': approved,
      'isRejected': isRejected,
      'clientApproved': clientApproved,
      'submitted': submitted,
      'isDeleted': isDeleted,
      'poNumber': poNumber,
      'isEstimateGenerated': isEstimateGenerated,
      'isEventEditedAfterEstimate': isEventEditedAfterEstimate,
      'newEstimateRequestValue': newEstimateRequestValue,
      'isNewEstimateRequest': isNewEstimateRequest,
      'showContractorInitials': showContractorInitials,
      'markEventComplete': markEventComplete,
      'eventTimezone': eventTimezone,
      'jobNumber': jobNumber,
      'isSessionSkipped': isSessionSkipped,
      'location': location?.toJson(),
      'estimate': estimate,
      'estimateChat': estimateChat,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'clientDetail': clientDetail?.toJson(),
      'contactInformation': contactInformation?.toJson(),
      'sessionId': sessionId,
      'userId': userId,
      'contactInformationId': contactInformationId,
      'assignedCoordinatorId': assignedCoordinatorId,
      'eventEditedByClient': eventEditedByClient,
    };
  }
}

class Location {
  String? latitude;
  String? longitude;

  Location({this.latitude, this.longitude});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class ClientDetail {
  String? sId;
  String? firstName;
  String? lastName;
  String? email;
  String? mobile;
  List<dynamic>? citiesAbleToWork;
  String? companyName;
  String? userRole;
  bool? isActive;
  bool? isDeleted;
  bool? isApproved;
  String? createdBy;
  bool? isTwoFactorAuthentication;
  bool? otpUsed;
  EmailNotificationPreference? emailNotificationPreference;
  bool? ownCompany;
  bool? workIndividual;
  bool? isContractorFormCompleted;
  bool? isPersonalInformationAdded;
  bool? isCareerGoalsAdded;
  bool? isRoleInformationAdded;
  bool? isNewContractor;
  String? contractorType;
  List<dynamic>? preferredPositions;
  List<dynamic>? roleExperience;
  List<dynamic>? certifications;
  String? createdAt;
  String? updatedAt;

  ClientDetail({
    this.sId,
    this.firstName,
    this.lastName,
    this.email,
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
    this.emailNotificationPreference,
    this.ownCompany,
    this.workIndividual,
    this.isContractorFormCompleted,
    this.isPersonalInformationAdded,
    this.isCareerGoalsAdded,
    this.isRoleInformationAdded,
    this.isNewContractor,
    this.contractorType,
    this.preferredPositions,
    this.roleExperience,
    this.certifications,
    this.createdAt,
    this.updatedAt,
  });

  factory ClientDetail.fromJson(Map<String, dynamic> json) {
    return ClientDetail(
      sId: json['_id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      mobile: json['mobile'],
      citiesAbleToWork: json['citiesAbleToWork'],
      companyName: json['companyName'],
      userRole: json['userRole'],
      isActive: json['isActive'],
      isDeleted: json['isDeleted'],
      isApproved: json['isApproved'],
      createdBy: json['createdBy'],
      isTwoFactorAuthentication: json['isTwoFactorAuthentication'],
      otpUsed: json['otpUsed'],
      emailNotificationPreference: json['emailNotificationPreference'] != null
          ? EmailNotificationPreference.fromJson(
              json['emailNotificationPreference'])
          : null,
      ownCompany: json['ownCompany'],
      workIndividual: json['workIndividual'],
      isContractorFormCompleted: json['isContractorFormCompleted'],
      isPersonalInformationAdded: json['isPersonalInformationAdded'],
      isCareerGoalsAdded: json['isCareerGoalsAdded'],
      isRoleInformationAdded: json['isRoleInformationAdded'],
      isNewContractor: json['isNewContractor'],
      contractorType: json['contractorType'],
      preferredPositions: json['preferredPositions'],
      roleExperience: json['roleExperience'],
      certifications: json['certifications'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': sId,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'mobile': mobile,
      'citiesAbleToWork': citiesAbleToWork,
      'companyName': companyName,
      'userRole': userRole,
      'isActive': isActive,
      'isDeleted': isDeleted,
      'isApproved': isApproved,
      'createdBy': createdBy,
      'isTwoFactorAuthentication': isTwoFactorAuthentication,
      'otpUsed': otpUsed,
      'emailNotificationPreference': emailNotificationPreference?.toJson(),
      'ownCompany': ownCompany,
      'workIndividual': workIndividual,
      'isContractorFormCompleted': isContractorFormCompleted,
      'isPersonalInformationAdded': isPersonalInformationAdded,
      'isCareerGoalsAdded': isCareerGoalsAdded,
      'isRoleInformationAdded': isRoleInformationAdded,
      'isNewContractor': isNewContractor,
      'contractorType': contractorType,
      'preferredPositions': preferredPositions,
      'roleExperience': roleExperience,
      'certifications': certifications,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

class EmailNotificationPreference {
  bool? isProfileLogin;
  bool? isEventAdd;
  bool? isEventUpdate;
  bool? isGenerateEstimate;
  bool? blockAllEmails;

  EmailNotificationPreference({
    this.isProfileLogin,
    this.isEventAdd,
    this.isEventUpdate,
    this.isGenerateEstimate,
    this.blockAllEmails,
  });

  factory EmailNotificationPreference.fromJson(Map<String, dynamic> json) {
    return EmailNotificationPreference(
      isProfileLogin: json['isProfileLogin'],
      isEventAdd: json['isEventAdd'],
      isEventUpdate: json['isEventUpdate'],
      isGenerateEstimate: json['isGenerateEstimate'],
      blockAllEmails: json['blockAllEmails'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isProfileLogin': isProfileLogin,
      'isEventAdd': isEventAdd,
      'isEventUpdate': isEventUpdate,
      'isGenerateEstimate': isGenerateEstimate,
      'blockAllEmails': blockAllEmails,
    };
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
  List<String>? eventId;

  ContactInformation({
    this.sId,
    this.firstName,
    this.lastName,
    this.mobile,
    this.email,
    this.company,
    this.isDeleted,
    this.createdAt,
    this.updatedAt,
    this.eventId,
  });

  factory ContactInformation.fromJson(Map<String, dynamic> json) {
    return ContactInformation(
      sId: json['_id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      mobile: json['mobile'],
      email: json['email'],
      company: json['company'],
      isDeleted: json['isDeleted'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      eventId: json['eventId'] != null
          ? (json['eventId'] is List
              ? List<String>.from(
                  json['eventId']) // If it's already a list, convert it
              : [
                  json['eventId'].toString()
                ]) // If it's a string, wrap it in a list
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': sId,
      'firstName': firstName,
      'lastName': lastName,
      'mobile': mobile,
      'email': email,
      'company': company,
      'isDeleted': isDeleted,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'eventId': eventId,
    };
  }
}
