class UserDataModel {
  String? message;
  int? status;
  bool? success;
  List<UserData>? data;
  Meta? meta;

  UserDataModel({
    this.message,
    this.status,
    this.success,
    this.data,
    this.meta,
  });

  UserDataModel copyWith({
    String? message,
    int? status,
    bool? success,
    List<UserData>? data,
    Meta? meta,
  }) =>
      UserDataModel(
        message: message ?? this.message,
        status: status ?? this.status,
        success: success ?? this.success,
        data: data ?? this.data,
        meta: meta ?? this.meta,
      );

  factory UserDataModel.fromJson(Map<String, dynamic> json) => UserDataModel(
        message: json["message"],
        status: json["status"],
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<UserData>.from(
                json["data"]!.map((x) => UserData.fromJson(x))),
        meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "status": status,
        "success": success,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "meta": meta?.toJson(),
      };
}

class UserData {
  EmailNotificationPreference? emailNotificationPreference;
  String? sId;
  List<String>? eventId;
  List<String>? eventNames;
  String? fullName;
  String? email;
  String? mobile;
  List<String>? citiesAbleToWork;
  String? companyName;
  String? userRole;
  bool? isActive;
  bool? isDeleted;
  bool? isApproved;
  bool? isTwoFactorAuthentication;
  bool? otpUsed;
  bool? canPositionEdit;
  bool? canManageGusto;
  bool? canUnflagContractors;
  bool? canUnrestrictContractors;
  bool? addAdpLink;
  bool? allowResendCredentials;
  bool? ownCompany;
  bool? workIndividual;
  bool? isContractorFormCompleted;
  bool? isPersonalInformationAdded;
  bool? isCareerGoalsAdded;
  bool? isRoleInformationAdded;
  bool? isNewContractor;
  List<String>? preferredPositions;
  String? createdAt;
  String? updatedAt;
  dynamic createdBy; // CHANGED TO DYNAMIC - can be String or CreatedBy object
  String? otp;
  String? otpExpiration;
  String? profileImage;
  String? otpGenerationTime;
  String? otpSecret;
  String? firstName;
  String? lastName;
  int? assignedEvents;
  ApprovedBy? approvedBy;

  // === NEW FIELDS ADDED ===
  bool? isContractorFlagged;
  bool? isContractorRestricted;
  bool? isBusinessProfile;
  BusinessProfile? businessProfileId; // Can be null
  bool? isOnBoarding;
  bool? smsConsentStatusBySms;
  bool? smsOptedOut;
  List<dynamic>?
      gustoData; // Usually empty list, keep as dynamic or String if IDs
  List<String>? preferredAirportIds;
  String? smsPermittedOn;
  String? smsStoppedOn;
  String? termsAcceptedAt;

  UserData({
    this.emailNotificationPreference,
    this.sId,
    this.eventId,
    this.eventNames,
    this.fullName,
    this.email,
    this.mobile,
    this.citiesAbleToWork,
    this.companyName,
    this.userRole,
    this.isActive,
    this.isDeleted,
    this.isApproved,
    this.isTwoFactorAuthentication,
    this.otpUsed,
    this.canPositionEdit,
    this.canManageGusto,
    this.canUnflagContractors,
    this.canUnrestrictContractors,
    this.addAdpLink,
    this.allowResendCredentials,
    this.ownCompany,
    this.workIndividual,
    this.isContractorFormCompleted,
    this.isPersonalInformationAdded,
    this.isCareerGoalsAdded,
    this.isRoleInformationAdded,
    this.isNewContractor,
    this.preferredPositions,
    this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.otp,
    this.otpExpiration,
    this.profileImage,
    this.otpGenerationTime,
    this.otpSecret,
    this.firstName,
    this.lastName,
    this.assignedEvents,
    this.approvedBy,
    // New parameters
    this.isContractorFlagged,
    this.isContractorRestricted,
    this.isBusinessProfile,
    this.businessProfileId,
    this.isOnBoarding,
    this.smsConsentStatusBySms,
    this.smsOptedOut,
    this.gustoData,
    this.preferredAirportIds,
    this.smsPermittedOn,
    this.smsStoppedOn,
    this.termsAcceptedAt,
  });

  // Helper method to get createdBy as String (userId)
  String? get createdByUserId {
    if (createdBy is String) {
      return createdBy as String;
    } else if (createdBy is CreatedBy) {
      return (createdBy as CreatedBy).userId;
    }
    return null;
  }

  // Helper method to get createdBy as CreatedBy object
  CreatedBy? get createdByObject {
    if (createdBy is CreatedBy) {
      return createdBy as CreatedBy;
    }
    return null;
  }

  // Helper method to get creator name
  String? get createdByName {
    if (createdBy is CreatedBy) {
      return (createdBy as CreatedBy).name;
    }
    return null;
  }

  factory UserData.fromJson(Map<String, dynamic> json) {
    dynamic parsedCreatedBy;

    // Handle createdBy - can be String or Object
    if (json['createdBy'] != null) {
      if (json['createdBy'] is String) {
        parsedCreatedBy = json['createdBy']; // Keep as String
      } else if (json['createdBy'] is Map<String, dynamic>) {
        parsedCreatedBy =
            CreatedBy.fromJson(json['createdBy']); // Parse as CreatedBy object
      }
    }

    return UserData(
      emailNotificationPreference: json['emailNotificationPreference'] != null
          ? EmailNotificationPreference.fromJson(
              json['emailNotificationPreference'])
          : null,
      sId: json['_id'],
      eventId: json['eventId'] != null
          ? List<String>.from(json['eventId'].map((x) => x.toString()))
          : null,
      eventNames: json['eventNames'] != null
          ? List<String>.from(json['eventNames'])
          : null,
      fullName: json['fullName'],
      email: json['email'],
      mobile: json['mobile']?.toString(),
      citiesAbleToWork: json['citiesAbleToWork'] != null
          ? List<String>.from(json['citiesAbleToWork'])
          : null,
      companyName: json['companyName'],
      userRole: json['userRole'],
      isActive: json['isActive'],
      isDeleted: json['isDeleted'],
      isApproved: json['isApproved'],
      isTwoFactorAuthentication: json['isTwoFactorAuthentication'],
      otpUsed: json['otpUsed'],
      canPositionEdit: json['canPositionEdit'],
      canManageGusto: json['canManageGusto'],
      canUnflagContractors: json['canUnflagContractors'],
      canUnrestrictContractors: json['canUnrestrictContractors'],
      addAdpLink: json['addAdpLink'],
      allowResendCredentials: json['allowResendCredentials'],
      ownCompany: json['ownCompany'],
      workIndividual: json['workIndividual'],
      isContractorFormCompleted: json['isContractorFormCompleted'],
      isPersonalInformationAdded: json['isPersonalInformationAdded'],
      isCareerGoalsAdded: json['isCareerGoalsAdded'],
      isRoleInformationAdded: json['isRoleInformationAdded'],
      isNewContractor: json['isNewContractor'],
      preferredPositions: json['preferredPositions'] != null
          ? List<String>.from(json['preferredPositions'])
          : null,
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      createdBy: parsedCreatedBy, // DYNAMIC - can be String or CreatedBy
      otp: json['otp'],
      otpExpiration: json['otpExpiration'],
      profileImage: json['profileImage'],
      otpGenerationTime: json['otpGenerationTime'],
      otpSecret: json['otpSecret'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      assignedEvents: json['assignedEvents'],
      approvedBy: json['approvedBy'] != null
          ? ApprovedBy.fromJson(json['approvedBy'])
          : null,
      // === NEW FIELDS ===
      isContractorFlagged: json['isContractorFlagged'],
      isContractorRestricted: json['isContractorRestricted'] ?? false,
      isBusinessProfile: json['isBusinessProfile'],
      businessProfileId: json['businessProfileId'] != null
          ? (json['businessProfileId'] is String
              ? BusinessProfile(sId: json['businessProfileId'])
              : BusinessProfile.fromJson(json['businessProfileId']))
          : null,
      isOnBoarding: json['isOnBoarding'],
      smsConsentStatusBySms: json['smsConsentStatusBySms'],
      smsOptedOut: json['smsOptedOut'],
      gustoData: json['gustoData'] ?? [],
      preferredAirportIds: json['preferredAirportIds'] != null
          ? List<String>.from(json['preferredAirportIds'])
          : null,
      smsPermittedOn: json['smsPermittedOn'],
      smsStoppedOn: json['smsStoppedOn'],
      termsAcceptedAt: json['termsAcceptedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    // Handle createdBy serialization
    dynamic serializedCreatedBy;
    if (createdBy is String) {
      serializedCreatedBy = createdBy; // Keep as String
    } else if (createdBy is CreatedBy) {
      serializedCreatedBy =
          (createdBy as CreatedBy).toJson(); // Convert to JSON
    }

    return {
      'emailNotificationPreference': emailNotificationPreference?.toJson(),
      '_id': sId,
      'eventId': eventId,
      'eventNames': eventNames,
      'fullName': fullName,
      'email': email,
      'mobile': mobile,
      'citiesAbleToWork': citiesAbleToWork,
      'companyName': companyName,
      'userRole': userRole,
      'isActive': isActive,
      'isDeleted': isDeleted,
      'canPositionEdit': canPositionEdit,
      'canManageGusto': canManageGusto,
      'canUnflagContractors': canUnflagContractors,
      'canUnrestrictContractors': canUnrestrictContractors,
      'addAdpLink': addAdpLink,
      'allowResendCredentials': allowResendCredentials,
      'isApproved': isApproved,
      'isTwoFactorAuthentication': isTwoFactorAuthentication,
      'otpUsed': otpUsed,
      'ownCompany': ownCompany,
      'workIndividual': workIndividual,
      'isContractorFormCompleted': isContractorFormCompleted,
      'isPersonalInformationAdded': isPersonalInformationAdded,
      'isCareerGoalsAdded': isCareerGoalsAdded,
      'isRoleInformationAdded': isRoleInformationAdded,
      'isNewContractor': isNewContractor,
      'preferredPositions': preferredPositions,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'createdBy': serializedCreatedBy, // DYNAMIC serialization
      'otp': otp,
      'otpExpiration': otpExpiration,
      'profileImage': profileImage,
      'otpGenerationTime': otpGenerationTime,
      'otpSecret': otpSecret,
      'firstName': firstName,
      'lastName': lastName,
      'assignedEvents': assignedEvents,
      'approvedBy': approvedBy?.toJson(),
      // New fields in toJson
      'isContractorFlagged': isContractorFlagged,
      'isContractorRestricted': isContractorRestricted,
      'isBusinessProfile': isBusinessProfile,
      'businessProfileId': businessProfileId?.toJson(),
      'isOnBoarding': isOnBoarding,
      'smsConsentStatusBySms': smsConsentStatusBySms,
      'smsOptedOut': smsOptedOut,
      'gustoData': gustoData,
      'preferredAirportIds': preferredAirportIds,
      'smsPermittedOn': smsPermittedOn,
      'smsStoppedOn': smsStoppedOn,
      'termsAcceptedAt': termsAcceptedAt,
    };
  }
}

// === NEW CLASS: BusinessProfile ===
class BusinessProfile {
  String? sId;
  String? companyName;
  bool? isSameAddress;
  ClientDetails? clientDetails;
  bool? isDeleted;
  String? companyAddress;
  String? cOIAddress; // Note: key is "COIAddress" in JSON
  int? iV; // __v in MongoDB
  String? createdAt;
  String? updatedAt;

  BusinessProfile({
    this.sId,
    this.companyName,
    this.isSameAddress,
    this.clientDetails,
    this.isDeleted,
    this.companyAddress,
    this.cOIAddress,
    this.iV,
    this.createdAt,
    this.updatedAt,
  });

  factory BusinessProfile.fromJson(Map<String, dynamic> json) {
    return BusinessProfile(
      sId: json['_id'],
      companyName: json['companyName'],
      isSameAddress: json['isSameAddress'],
      clientDetails: json['clientDetails'] != null
          ? ClientDetails.fromJson(json['clientDetails'])
          : null,
      isDeleted: json['isDeleted'],
      companyAddress: json['companyAddress'],
      cOIAddress: json['COIAddress'],
      iV: json['__v'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': sId,
      'companyName': companyName,
      'isSameAddress': isSameAddress,
      'clientDetails': clientDetails?.toJson(),
      'isDeleted': isDeleted,
      'companyAddress': companyAddress,
      'COIAddress': cOIAddress,
      '__v': iV,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

// === NEW CLASS: ClientDetails ===
class ClientDetails {
  Emails? emails;
  String? companyAddress;
  String? cOIAddress;

  ClientDetails({
    this.emails,
    this.companyAddress,
    this.cOIAddress,
  });

  factory ClientDetails.fromJson(Map<String, dynamic> json) {
    return ClientDetails(
      emails: json['emails'] != null ? Emails.fromJson(json['emails']) : null,
      companyAddress: json['companyAddress'],
      cOIAddress: json['COIAddress'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'emails': emails?.toJson(),
      'companyAddress': companyAddress,
      'COIAddress': cOIAddress,
    };
  }
}

// === NEW CLASS: Emails ===
class Emails {
  List<EmailContact>? estimateEmails;
  List<EmailContact>? invoiceEmails;
  List<EmailContact>? depositInvoiceEmails;

  Emails({
    this.estimateEmails,
    this.invoiceEmails,
    this.depositInvoiceEmails,
  });

  factory Emails.fromJson(Map<String, dynamic> json) {
    return Emails(
      estimateEmails: json['estimateEmails'] != null
          ? (json['estimateEmails'] as List)
              .map((e) => EmailContact.fromJson(e))
              .toList()
          : null,
      invoiceEmails: json['invoiceEmails'] != null
          ? (json['invoiceEmails'] as List)
              .map((e) => EmailContact.fromJson(e))
              .toList()
          : null,
      depositInvoiceEmails: json['depositInvoiceEmails'] != null
          ? (json['depositInvoiceEmails'] as List)
              .map((e) => EmailContact.fromJson(e))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'estimateEmails': estimateEmails?.map((e) => e.toJson()).toList(),
      'invoiceEmails': invoiceEmails?.map((e) => e.toJson()).toList(),
      'depositInvoiceEmails':
          depositInvoiceEmails?.map((e) => e.toJson()).toList(),
    };
  }
}

// === NEW CLASS: EmailContact ===
class EmailContact {
  String? name;
  String? estimateEmail;
  String? invoiceEmail;
  String? depositInvoiceEmail;
  String? estimateMobile;
  String? invoiceMobile;
  String? depositInvoiceMobile;
  String? sId;

  EmailContact({
    this.name,
    this.estimateEmail,
    this.invoiceEmail,
    this.depositInvoiceEmail,
    this.estimateMobile,
    this.invoiceMobile,
    this.depositInvoiceMobile,
    this.sId,
  });

  factory EmailContact.fromJson(Map<String, dynamic> json) {
    return EmailContact(
      name: json['name'],
      estimateEmail: json['estimateEmail'],
      invoiceEmail: json['invoiceEmail'],
      depositInvoiceEmail: json['depositInvoiceEmail'],
      estimateMobile: json['estimateMobile']?.toString(),
      invoiceMobile: json['invoiceMobile']?.toString(),
      depositInvoiceMobile: json['depositInvoiceMobile']?.toString(),
      sId: json['_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'estimateEmail': estimateEmail,
      'invoiceEmail': invoiceEmail,
      'depositInvoiceEmail': depositInvoiceEmail,
      'estimateMobile': estimateMobile,
      'invoiceMobile': invoiceMobile,
      'depositInvoiceMobile': depositInvoiceMobile,
      '_id': sId,
    };
  }
}

class EmailNotificationPreference {
  bool? isProfileLogin;
  bool? isEventAdd;
  bool? isEventUpdate;
  bool? isGenerateEstimate;

  EmailNotificationPreference({
    this.isProfileLogin,
    this.isEventAdd,
    this.isEventUpdate,
    this.isGenerateEstimate,
  });

  // Constructor from JSON map
  EmailNotificationPreference.fromJson(Map<String, dynamic> json) {
    isProfileLogin = json['isProfileLogin'];
    isEventAdd = json['isEventAdd'];
    isEventUpdate = json['isEventUpdate'];
    isGenerateEstimate = json['isGenerateEstimate'];
  }

  // Convert object to JSON map
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['isProfileLogin'] = isProfileLogin;
    data['isEventAdd'] = isEventAdd;
    data['isEventUpdate'] = isEventUpdate;
    data['isGenerateEstimate'] = isGenerateEstimate;
    return data;
  }
}

class ApprovedBy {
  String? name;
  String? userId;

  ApprovedBy({
    this.name,
    this.userId,
  });

  ApprovedBy.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    userId = json['userId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['userId'] = userId;
    return data;
  }
}

class CreatedBy {
  String? name;
  String? userId;
  String? userRole;

  CreatedBy({
    this.name,
    this.userId,
    this.userRole,
  });

  CreatedBy.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    userId = json['userId'];
    userRole = json['userRole'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['userId'] = userId;
    data['userRole'] = userRole;
    return data;
  }
}

class Meta {
  int? totalCount;
  int? currentPage;
  int? perPage;
  int? totalPages;

  Meta({
    this.perPage,
  });

  // Constructor from JSON map
  Meta.fromJson(Map<String, dynamic> json) {
    totalCount = json['totalCount'];
    currentPage = json['currentPage'];
    perPage = json['perPage'];
    totalPages = json['totalPages'];
  }

  // Convert object to JSON map
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['totalCount'] = totalCount;
    data['currentPage'] = currentPage;
    data['perPage'] = perPage;
    data['totalPages'] = totalPages;
    return data;
  }
}
