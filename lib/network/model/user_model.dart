// Enum for email types
import 'package:showphaze/network/model/admin_model/admin_user.dart';

enum EmailType {
  necessary,
  optional,
  mandatory,
}

class UserModel {
  String? id;
  String? userId;
  String? name;
  String? firstName;
  String? lastName;
  String? middleName;
  String? mobile;
  String? profileImageUrl;
  String? email;
  bool? isTwoFactorAuthentication;
  EmailNotificationPreferenceClass? userModelEmailNotificationPreference;
  String? userRole;
  String? companyName;
  String? profileId;
  num? age;
  String? dateOfBirth;
  String? emergencyContactName;
  String? emergencyContactNumber;
  bool? isADPCompleted;
  bool? canPositionEdit;
  bool? canManageGusto;
  bool? canUnflagContractors;
  bool? canUnrestrictContractors;
  bool? addAdpLink;
  bool? allowResendCredentials;
  bool? isApproved;
  bool? isGustoApproved;
  bool? isActive;
  EmailNotificationPreference? emailNotificationPreference;
  String? mailingAddress;
  String? preferredName;
  String? state;
  String? city;
  String? zipCode;
  String? einNumber;
  String? rolesWorked;
  String? preferredPiecesOfGear;
  String? certificatesAccreditations;
  String? careerHighlights;
  String? professionalGoals;
  List<RoleExperience>? roleExperience;
  bool? ownCompany;
  bool? workIndividual;
  bool? smsPermissionStatus;
  bool? smsConsentStatusBySms;
  String? termsAcceptedAt;
  bool? isPersonalInformationAdded;
  bool? isRoleInformationAdded;
  bool? isCareerGoalsAdded;
  bool? isContractorFormCompleted;
  bool? isDeleted;
  String? createdAt;
  String? token;
  String? refreshToken;
  String? contractorType;
  bool? isAgreementAccepted;
  BusinessProfile? businessProfileId;
  bool? isBusinessProfile;
  bool? isContractorFlagged;
  bool? isContractorRestricted;
  String? workBookId;

  UserModel({
    this.id,
    this.userId,
    this.name,
    this.firstName,
    this.lastName,
    this.middleName,
    this.mobile,
    this.profileImageUrl,
    this.email,
    this.isTwoFactorAuthentication,
    this.userRole,
    this.userModelEmailNotificationPreference,
    this.companyName,
    this.isGustoApproved,
    this.isApproved,
    this.isActive,
    this.emailNotificationPreference,
    this.mailingAddress,
    this.preferredName,
    this.state,
    this.city,
    this.zipCode,
    this.termsAcceptedAt,
    this.einNumber,
    this.rolesWorked,
    this.preferredPiecesOfGear,
    this.certificatesAccreditations,
    this.careerHighlights,
    this.professionalGoals,
    this.roleExperience,
    this.ownCompany,
    this.isADPCompleted,
    this.canPositionEdit,
    this.canManageGusto,
    this.canUnflagContractors,
    this.canUnrestrictContractors,
    this.addAdpLink,
    this.allowResendCredentials,
    this.workIndividual,
    this.isPersonalInformationAdded,
    this.isRoleInformationAdded,
    this.isCareerGoalsAdded,
    this.isContractorFormCompleted,
    this.token,
    this.refreshToken,
    this.smsPermissionStatus,
    this.smsConsentStatusBySms,
    this.contractorType,
    this.isAgreementAccepted,
    this.isDeleted,
    this.createdAt,
    this.businessProfileId,
    this.isBusinessProfile,
    this.isContractorFlagged,
    this.isContractorRestricted,
    this.profileId,
    this.age,
    this.dateOfBirth,
    this.emergencyContactName,
    this.emergencyContactNumber,
    this.workBookId,
  });

  UserModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? json["_id"];
    userId = json['userId'] ?? json["userId"];
    name = json['fullName'] ?? json['name'];
    middleName = json['middleName'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    mobile = json['mobile'];
    isGustoApproved = json['isGustoApproved'];
    profileImageUrl = json['profileImageUrl'] ?? json["profileImage"];
    email = json['email'];
    isTwoFactorAuthentication = json['isTwoFactorAuthentication'];
    userRole = json['userRole'];
    preferredName = json['preferredName'];
    userModelEmailNotificationPreference =
        json["EmailNotificationPreference"] == null
            ? null
            : EmailNotificationPreferenceClass.fromJson(
                json["EmailNotificationPreference"]);
    companyName = json['companyName'];
    isApproved = json['isApproved'];
    smsPermissionStatus = json['smsPermissionStatus'];
    smsConsentStatusBySms = json['smsConsentStatusBySms'];
    termsAcceptedAt = json['termsAcceptedAt'];
    isActive = json['isActive'];
    emailNotificationPreference = json['emailNotificationPreference'] != null
        ? EmailNotificationPreference.fromJson(
            json['emailNotificationPreference'])
        : null;
    mailingAddress = json['mailingAddress'];
    state = json['state'];
    isADPCompleted = json['isADPCompleted'];
    canPositionEdit = json['canPositionEdit'];
    canManageGusto = json['canManageGusto'];
    canUnflagContractors = json['canUnflagContractors'];
    canUnrestrictContractors = json['canUnrestrictContractors'];
    addAdpLink = json['addAdpLink'];
    allowResendCredentials = json['allowResendCredentials'];
    city = json['city'];
    zipCode = json['zipCode'];
    einNumber = json['einNumber'] != null ? json['einNumber'].toString() : "";
    rolesWorked = json['rolesWorked'];
    preferredPiecesOfGear = json['preferredPiecesOfGear'];
    certificatesAccreditations = json['certificatesAccreditations'];
    careerHighlights = json['careerHighlights'];
    professionalGoals = json['professionalGoals'];
    token = json['token'];
    contractorType = json['contractorType'];
    refreshToken = json['refreshToken'];
    if (json['roleExperience'] != null) {
      roleExperience = <RoleExperience>[];
      json['roleExperience'].forEach((v) {
        roleExperience!.add(RoleExperience.fromJson(v));
      });
    }
    businessProfileId = json['businessProfileId'] != null
        ? (json['businessProfileId'] is String
            ? BusinessProfile(sId: json['businessProfileId'])
            : BusinessProfile.fromJson(json['businessProfileId']))
        : null;
    ownCompany = json['ownCompany'];
    workIndividual = json['workIndividual'];
    isPersonalInformationAdded = json['isPersonalInformationAdded'];
    isRoleInformationAdded = json['isRoleInformationAdded'];
    isCareerGoalsAdded = json['isCareerGoalsAdded'];
    isContractorFormCompleted = json['isContractorFormCompleted'];
    isDeleted = json['isDeleted'];
    createdAt = json['createdAt'];
    isBusinessProfile = json['isBusinessProfile'];
    isContractorFlagged = json['isContractorFlagged'];
    isContractorRestricted = json['isContractorRestricted'] ?? false;
    profileId = json['profileId'];
    age = json['age'];
    dateOfBirth = json['dateOfBirth'];
    emergencyContactName = json['emergencyContactName'];
    isAgreementAccepted = json['isAgreementAccepted'];
    emergencyContactNumber = json['emergencyContactNumber'];
    workBookId = json['workBookId'];
  }

  UserModel copyWithNonNull(UserModel other) {
    return UserModel(
      id: other.id ?? id,
      userId: other.userId ?? userId,
      middleName: other.middleName ?? middleName,
      name: other.name ?? name,
      firstName: other.firstName ?? firstName,
      lastName: other.lastName ?? lastName,
      mobile: other.mobile ?? mobile,
      profileImageUrl: other.profileImageUrl ?? profileImageUrl,
      email: other.email ?? email,
      isTwoFactorAuthentication:
          other.isTwoFactorAuthentication ?? isTwoFactorAuthentication,
      preferredName: other.preferredName ?? preferredName,
      userRole: other.userRole ?? userRole,
      userModelEmailNotificationPreference:
          other.userModelEmailNotificationPreference ??
              userModelEmailNotificationPreference,
      companyName: other.companyName ?? companyName,
      isApproved: other.isApproved ?? isApproved,
      isActive: other.isActive ?? isActive,
      emailNotificationPreference:
          other.emailNotificationPreference ?? emailNotificationPreference,
      mailingAddress: other.mailingAddress ?? mailingAddress,
      state: other.state ?? state,
      city: other.city ?? city,
      zipCode: other.zipCode ?? zipCode,
      einNumber: other.einNumber ?? einNumber,
      rolesWorked: other.rolesWorked ?? rolesWorked,
      isGustoApproved: other.isGustoApproved ?? isGustoApproved,
      preferredPiecesOfGear:
          other.preferredPiecesOfGear ?? preferredPiecesOfGear,
      certificatesAccreditations:
          other.certificatesAccreditations ?? certificatesAccreditations,
      careerHighlights: other.careerHighlights ?? careerHighlights,
      professionalGoals: other.professionalGoals ?? professionalGoals,
      roleExperience: other.roleExperience ?? roleExperience,
      ownCompany: other.ownCompany ?? ownCompany,
      isADPCompleted: other.isADPCompleted ?? isADPCompleted,
      canPositionEdit: other.canPositionEdit ?? canPositionEdit,
      canManageGusto: other.canManageGusto ?? canManageGusto,
      canUnflagContractors: other.canUnflagContractors ?? canUnflagContractors,
      canUnrestrictContractors:
          other.canUnrestrictContractors ?? canUnrestrictContractors,
      addAdpLink: other.addAdpLink ?? addAdpLink,
      allowResendCredentials:
          other.allowResendCredentials ?? allowResendCredentials,
      workIndividual: other.workIndividual ?? workIndividual,
      smsPermissionStatus: other.smsPermissionStatus ?? smsPermissionStatus,
      smsConsentStatusBySms:
          other.smsConsentStatusBySms ?? smsConsentStatusBySms,
      termsAcceptedAt: other.termsAcceptedAt ?? termsAcceptedAt,
      isPersonalInformationAdded:
          other.isPersonalInformationAdded ?? isPersonalInformationAdded,
      isRoleInformationAdded:
          other.isRoleInformationAdded ?? isRoleInformationAdded,
      isCareerGoalsAdded: other.isCareerGoalsAdded ?? isCareerGoalsAdded,
      isContractorFormCompleted:
          other.isContractorFormCompleted ?? isContractorFormCompleted,
      isDeleted: other.isDeleted ?? isDeleted,
      createdAt: other.createdAt ?? createdAt,
      token: other.token ?? token,
      refreshToken: other.refreshToken ?? refreshToken,
      contractorType: other.contractorType ?? contractorType,
      isAgreementAccepted: other.isAgreementAccepted ?? isAgreementAccepted,
      businessProfileId: other.businessProfileId ?? businessProfileId,
      isBusinessProfile: other.isBusinessProfile ?? isBusinessProfile,
      isContractorFlagged: other.isContractorFlagged ?? isContractorFlagged,
      isContractorRestricted:
          other.isContractorRestricted ?? isContractorRestricted,
      profileId: other.profileId ?? profileId,
      age: other.age ?? age,
      dateOfBirth: other.dateOfBirth ?? dateOfBirth,
      emergencyContactName: other.emergencyContactName ?? emergencyContactName,
      emergencyContactNumber:
          other.emergencyContactNumber ?? emergencyContactNumber,
      workBookId: other.workBookId ?? workBookId,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['userId'] = userId;
    data['name'] = name;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['middleName'] = middleName;
    data['mobile'] = mobile;

    data['isGustoApproved'] = isGustoApproved;
    data['profileImageUrl'] = profileImageUrl;
    data['email'] = email;
    data['isTwoFactorAuthentication'] = isTwoFactorAuthentication;
    data['userRole'] = userRole;
    data["EmailNotificationPreference"] =
        userModelEmailNotificationPreference?.toJson();
    data['companyName'] = companyName;
    data['isApproved'] = isApproved;
    data['termsAcceptedAt'] = termsAcceptedAt;
    data['smsPermissionStatus'] = smsPermissionStatus;
    data['smsConsentStatusBySms'] = smsConsentStatusBySms;
    data['isADPCompleted'] = isADPCompleted;
    data['canPositionEdit'] = canPositionEdit;
    data['canManageGusto'] = canManageGusto;
    data['canUnflagContractors'] = canUnflagContractors;
    data['canUnrestrictContractors'] = canUnrestrictContractors;
    data['addAdpLink'] = addAdpLink;
    data['allowResendCredentials'] = allowResendCredentials;
    data['isActive'] = isActive;
    data['preferredName'] = preferredName;
    data['token'] = token;
    data['refreshToken'] = refreshToken;
    if (emailNotificationPreference != null) {
      data['emailNotificationPreference'] = // Changed key to match fromJson
          emailNotificationPreference!.toJson();
    }
    data['mailingAddress'] = mailingAddress;
    data['state'] = state;
    data['city'] = city;
    data['zipCode'] = zipCode;
    data['einNumber'] = einNumber;
    data['rolesWorked'] = rolesWorked;
    data['preferredPiecesOfGear'] = preferredPiecesOfGear;
    data['certificatesAccreditations'] = certificatesAccreditations;
    data['careerHighlights'] = careerHighlights;
    data['professionalGoals'] = professionalGoals;
    if (roleExperience != null) {
      data['roleExperience'] = roleExperience!.map((v) => v.toJson()).toList();
    }
    data['ownCompany'] = ownCompany;
    data['workIndividual'] = workIndividual;
    data['isPersonalInformationAdded'] = isPersonalInformationAdded;
    data['isRoleInformationAdded'] = isRoleInformationAdded;
    data['isCareerGoalsAdded'] = isCareerGoalsAdded;
    data['isContractorFormCompleted'] = isContractorFormCompleted;
    data['isDeleted'] = isDeleted;
    data['createdAt'] = createdAt;
    data['contractorType'] = contractorType;
    data['isAgreementAccepted'] = isAgreementAccepted;
    data['isBusinessProfile'] = isBusinessProfile;
    data['isContractorFlagged'] = isContractorFlagged;
    data['isContractorRestricted'] = isContractorRestricted;
    data['businessProfileId'] = businessProfileId?.toJson();
    data['profileId'] = profileId;
    data['age'] = age;
    data['dateOfBirth'] = dateOfBirth;
    data['emergencyContactName'] = emergencyContactName;
    data['emergencyContactNumber'] = emergencyContactNumber;
    data['workBookId'] = workBookId;
    return data;
  }
}

class EmailNotificationPreference {
  bool? isProfileLogin;
  bool? isEventAdd;
  bool? isEventUpdate;
  bool? isGenerateEstimate;
  bool? isBlockAllEmails;

  EmailNotificationPreference(
      {this.isProfileLogin,
      this.isEventAdd,
      this.isEventUpdate,
      this.isGenerateEstimate,
      this.isBlockAllEmails});

  EmailNotificationPreference.fromJson(Map<String, dynamic> json) {
    isProfileLogin = json['isProfileLogin'];
    isEventAdd = json['isEventAdd'];
    isEventUpdate = json['isEventUpdate'];
    isGenerateEstimate = json['isGenerateEstimate'];
    isBlockAllEmails = json['blockAllEmails'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['isProfileLogin'] = isProfileLogin;
    data['isEventAdd'] = isEventAdd;
    data['isEventUpdate'] = isEventUpdate;
    data['isGenerateEstimate'] = isGenerateEstimate;
    data['blockAllEmails'] = isBlockAllEmails;
    return data;
  }
}

class RoleExperience {
  String? role;
  int? experience;
  String? sId;

  RoleExperience({this.role, this.experience, this.sId});

  RoleExperience.fromJson(Map<String, dynamic> json) {
    role = json['role'];
    experience = json['experience'];
    sId = json['_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['role'] = role;
    data['experience'] = experience;
    data['_id'] = sId;
    return data;
  }
}

class EmailNotificationPreferenceClass {
  String? id;
  String? userId;
  String? userRole;
  bool? blockAllEmails;
  EmailNotificationMandatoryPreference?
      clientEmailNotificationMandatoryPreference;
  EmailNotificationNecessaryPreference?
      clientEmailNotificationNecessaryPreference;
  EmailNotificationOptionalPreference?
      clientEmailNotificationOptionalPreference;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  AdminEmailNotificationNecessaryPreference?
      adminEmailNotificationNecessaryPreference;
  AdminEmailNotificationOptionalPreference?
      adminEmailNotificationOptionalPreference;
  EmailNotificationMandatoryPreference?
      contractorEmailNotificationMandatoryPreference;
  ContractorEmailNotificationNecessaryPreference?
      contractorEmailNotificationNecessaryPreference;
  ContractorEmailNotificationOptionalPreference?
      contractorEmailNotificationOptionalPreference;
  EmailNotificationMandatoryPreference?
      coordinatorEmailNotificationMandatoryPreference;
  EmailNotificationNecessaryPreference?
      coordinatorEmailNotificationNecessaryPreference;
  EmailNotificationOptionalPreference?
      coordinatorEmailNotificationOptionalPreference;

  EmailNotificationPreferenceClass({
    this.id,
    this.userId,
    this.userRole,
    this.blockAllEmails,
    this.clientEmailNotificationMandatoryPreference,
    this.clientEmailNotificationNecessaryPreference,
    this.clientEmailNotificationOptionalPreference,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.contractorEmailNotificationMandatoryPreference,
    this.contractorEmailNotificationNecessaryPreference,
    this.contractorEmailNotificationOptionalPreference,
    this.coordinatorEmailNotificationMandatoryPreference,
    this.coordinatorEmailNotificationNecessaryPreference,
    this.coordinatorEmailNotificationOptionalPreference,
    this.adminEmailNotificationNecessaryPreference,
    this.adminEmailNotificationOptionalPreference,
  });

  factory EmailNotificationPreferenceClass.fromJson(
          Map<String, dynamic> json) =>
      EmailNotificationPreferenceClass(
        id: json["_id"],
        userId: json["userId"],
        userRole: json["userRole"],
        blockAllEmails: json["blockAllEmails"],
        clientEmailNotificationMandatoryPreference:
            json["clientEmailNotificationMandatoryPreference"] == null
                ? null
                : EmailNotificationMandatoryPreference.fromJson(
                    json["clientEmailNotificationMandatoryPreference"]),
        clientEmailNotificationNecessaryPreference:
            json["clientEmailNotificationNecessaryPreference"] == null
                ? null
                : EmailNotificationNecessaryPreference.fromJson(
                    json["clientEmailNotificationNecessaryPreference"]),
        clientEmailNotificationOptionalPreference:
            json["clientEmailNotificationOptionalPreference"] == null
                ? null
                : EmailNotificationOptionalPreference.fromJson(
                    json["clientEmailNotificationOptionalPreference"]),
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        contractorEmailNotificationMandatoryPreference:
            json["contractorEmailNotificationMandatoryPreference"] == null
                ? null
                : EmailNotificationMandatoryPreference.fromJson(
                    json["contractorEmailNotificationMandatoryPreference"]),
        contractorEmailNotificationNecessaryPreference:
            json["contractorEmailNotificationNecessaryPreference"] == null
                ? null
                : ContractorEmailNotificationNecessaryPreference.fromJson(
                    json["contractorEmailNotificationNecessaryPreference"]),
        contractorEmailNotificationOptionalPreference:
            json["contractorEmailNotificationOptionalPreference"] == null
                ? null
                : ContractorEmailNotificationOptionalPreference.fromJson(
                    json["contractorEmailNotificationOptionalPreference"]),
        coordinatorEmailNotificationMandatoryPreference:
            json["coordinatorEmailNotificationMandatoryPreference"] == null
                ? null
                : EmailNotificationMandatoryPreference.fromJson(
                    json["coordinatorEmailNotificationMandatoryPreference"]),
        coordinatorEmailNotificationNecessaryPreference:
            json["coordinatorEmailNotificationNecessaryPreference"] == null
                ? null
                : EmailNotificationNecessaryPreference.fromJson(
                    json["coordinatorEmailNotificationNecessaryPreference"]),
        coordinatorEmailNotificationOptionalPreference:
            json["coordinatorEmailNotificationOptionalPreference"] == null
                ? null
                : EmailNotificationOptionalPreference.fromJson(
                    json["coordinatorEmailNotificationOptionalPreference"]),
        adminEmailNotificationNecessaryPreference:
            json["adminEmailNotificationNecessaryPreference"] == null
                ? null
                : AdminEmailNotificationNecessaryPreference.fromJson(
                    json["adminEmailNotificationNecessaryPreference"]),
        adminEmailNotificationOptionalPreference:
            json["adminEmailNotificationOptionalPreference"] == null
                ? null
                : AdminEmailNotificationOptionalPreference.fromJson(
                    json["adminEmailNotificationOptionalPreference"]),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "userId": userId,
        "userRole": userRole,
        "blockAllEmails": blockAllEmails,
        "clientEmailNotificationMandatoryPreference":
            clientEmailNotificationMandatoryPreference?.toJson(),
        "clientEmailNotificationNecessaryPreference":
            clientEmailNotificationNecessaryPreference?.toJson(),
        "clientEmailNotificationOptionalPreference":
            clientEmailNotificationOptionalPreference?.toJson(),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "contractorEmailNotificationMandatoryPreference":
            contractorEmailNotificationMandatoryPreference?.toJson(),
        "contractorEmailNotificationNecessaryPreference":
            contractorEmailNotificationNecessaryPreference?.toJson(),
        "contractorEmailNotificationOptionalPreference":
            contractorEmailNotificationOptionalPreference?.toJson(),
        "coordinatorEmailNotificationMandatoryPreference":
            coordinatorEmailNotificationMandatoryPreference?.toJson(),
        "coordinatorEmailNotificationNecessaryPreference":
            coordinatorEmailNotificationNecessaryPreference?.toJson(),
        "coordinatorEmailNotificationOptionalPreference":
            coordinatorEmailNotificationOptionalPreference?.toJson(),
        "adminEmailNotificationNecessaryPreference":
            adminEmailNotificationNecessaryPreference?.toJson(),
        "adminEmailNotificationOptionalPreference":
            adminEmailNotificationOptionalPreference?.toJson(),
      };
}

class EmailNotificationMandatoryPreference {
  bool? profileCreation;

  EmailNotificationMandatoryPreference({
    this.profileCreation,
  });

  factory EmailNotificationMandatoryPreference.fromJson(
          Map<String, dynamic> json) =>
      EmailNotificationMandatoryPreference(
        profileCreation: json["profileCreation"],
      );

  Map<String, dynamic> toJson() => {
        "profileCreation": profileCreation,
      };
}

class EmailNotificationNecessaryPreference {
  bool? isEventSubmission;
  bool? isNewEventAdded;
  bool? isEstimateReceived;
  bool? isEstimateApproved;
  bool? isInvoiceReceived;
  bool? poAutoAccept;
  bool? poGenerated;

  EmailNotificationNecessaryPreference(
      {this.isEventSubmission,
      this.isNewEventAdded,
      this.isEstimateReceived,
      this.isEstimateApproved,
      this.isInvoiceReceived,
      this.poAutoAccept,
      this.poGenerated});

  factory EmailNotificationNecessaryPreference.fromJson(
          Map<String, dynamic> json) =>
      EmailNotificationNecessaryPreference(
        isEventSubmission: json["isEventSubmission"],
        isNewEventAdded: json["isNewEventAdded"],
        isEstimateReceived: json["isEstimateReceived"],
        isEstimateApproved: json["isEstimateApproved"],
        isInvoiceReceived: json["isInvoiceReceived"],
        poAutoAccept: json["poAutoAccept"],
        poGenerated: json["poGenerated"],
      );

  Map<String, dynamic> toJson() => {
        "isEventSubmission": isEventSubmission,
        "isNewEventAdded": isNewEventAdded,
        "isEstimateReceived": isEstimateReceived,
        "isEstimateApproved": isEstimateApproved,
        "isInvoiceReceived": isInvoiceReceived,
        "poAutoAccept": poAutoAccept,
        "poGenerated": poGenerated,
      };
}

class EmailNotificationOptionalPreference {
  bool? isEventDetailsUpdated;
  bool? isWorkHoursUpdated;
  bool? isPositionChanges;
  bool? isSessionChanges;
  bool? isNewNoteAdded;
  bool? passwordUpdated;
  bool? gustoApprovalRemainders;
  bool? poApproval;
  bool? issueReported;
  bool? isPasswordUpdated;

  EmailNotificationOptionalPreference({
    this.isEventDetailsUpdated,
    this.isWorkHoursUpdated,
    this.isPositionChanges,
    this.isSessionChanges,
    this.isNewNoteAdded,
    this.passwordUpdated,
    this.gustoApprovalRemainders,
    this.poApproval,
    this.issueReported,
    this.isPasswordUpdated,
  });

  factory EmailNotificationOptionalPreference.fromJson(
          Map<String, dynamic> json) =>
      EmailNotificationOptionalPreference(
        isEventDetailsUpdated: json["isEventDetailsUpdated"],
        isWorkHoursUpdated: json["isWorkHoursUpdated"],
        isPositionChanges: json["isPositionChanges"],
        isSessionChanges: json["isSessionChanges"],
        isNewNoteAdded: json["isNewNoteAdded"],
        passwordUpdated: json["passwordUpdated"],
        gustoApprovalRemainders: json["gustoApprovalRemainders"],
        poApproval: json["poApproval"],
        issueReported: json["issueReported"],
        isPasswordUpdated: json["passwordUpdated"],
      );

  Map<String, dynamic> toJson() => {
        "isEventDetailsUpdated": isEventDetailsUpdated,
        "isWorkHoursUpdated": isWorkHoursUpdated,
        "isPositionChanges": isPositionChanges,
        "isSessionChanges": isSessionChanges,
        "isNewNoteAdded": isNewNoteAdded,
        "passwordUpdated": passwordUpdated,
        "gustoApprovalRemainders": gustoApprovalRemainders,
        "poApproval": poApproval,
        "issueReported": issueReported,
      };
}

class AdminEmailNotificationNecessaryPreference {
  final bool? isEventSubmission;
  final bool? isNewEventAdded;
  final bool? isEstimateReceived;
  final bool? isEstimateApproved;
  final bool? isInvoiceReceived;
  final bool? poAutoAccept;
  final bool? reimbursements;
  final bool? poGenerated;

  AdminEmailNotificationNecessaryPreference(
      {this.isEventSubmission,
      this.isNewEventAdded,
      this.isEstimateReceived,
      this.isEstimateApproved,
      this.isInvoiceReceived,
      this.poAutoAccept,
      this.reimbursements,
      this.poGenerated});

  factory AdminEmailNotificationNecessaryPreference.fromJson(
          Map<String, dynamic> json) =>
      AdminEmailNotificationNecessaryPreference(
        isEventSubmission: json['isEventSubmission'] as bool?,
        isNewEventAdded: json['isNewEventAdded'] as bool?,
        isEstimateReceived: json['isEstimateReceived'] as bool?,
        isEstimateApproved: json['isEstimateApproved'] as bool?,
        isInvoiceReceived: json['isInvoiceReceived'] as bool?,
        poAutoAccept: json['poAutoAccept'] as bool?,
        reimbursements: json['reimbursements'] as bool?,
        poGenerated: json['poGenerated'] as bool?,
      );

  Map<String, dynamic> toJson() => {
        'isEventSubmission': isEventSubmission,
        'isNewEventAdded': isNewEventAdded,
        'isEstimateReceived': isEstimateReceived,
        'isEstimateApproved': isEstimateApproved,
        'isInvoiceReceived': isInvoiceReceived,
        'poAutoAccept': poAutoAccept,
        'reimbursements': reimbursements,
        'poGenerated': poGenerated,
      };
}

class AdminEmailNotificationOptionalPreference {
  final bool? isEventDetailsUpdated;
  final bool? isWorkHoursUpdated;
  final bool? isPositionChanges;
  final bool? isNewNoteAdded;
  final bool? passwordUpdated;
  final bool? contractorSignUp;
  final bool? isSessionChanges;
  final bool? gustoApprovalRemainders;
  final bool? issueReported;
  final bool? poApproval;

  AdminEmailNotificationOptionalPreference({
    this.isEventDetailsUpdated,
    this.isWorkHoursUpdated,
    this.isPositionChanges,
    this.isNewNoteAdded,
    this.passwordUpdated,
    this.isSessionChanges,
    this.gustoApprovalRemainders,
    this.contractorSignUp,
    this.issueReported,
    this.poApproval,
  });

  factory AdminEmailNotificationOptionalPreference.fromJson(
          Map<String, dynamic> json) =>
      AdminEmailNotificationOptionalPreference(
        isEventDetailsUpdated: json['isEventDetailsUpdated'] as bool?,
        isWorkHoursUpdated: json['isWorkHoursUpdated'] as bool?,
        isPositionChanges: json['isPositionChanges'] as bool?,
        isNewNoteAdded: json['isNewNoteAdded'] as bool?,
        passwordUpdated: json['passwordUpdated'] as bool?,
        isSessionChanges: json['isSessionChanges'] as bool?,
        gustoApprovalRemainders: json['gustoApprovalRemainders'] as bool?,
        issueReported: json['issueReported'] as bool?,
        poApproval: json['poApproval'] as bool?,
        contractorSignUp: json['contractorSignUp'] as bool?,
      );

  Map<String, dynamic> toJson() => {
        'isEventDetailsUpdated': isEventDetailsUpdated,
        'isWorkHoursUpdated': isWorkHoursUpdated,
        'isPositionChanges': isPositionChanges,
        'isNewNoteAdded': isNewNoteAdded,
        'passwordUpdated': passwordUpdated,
        'isSessionChanges': isSessionChanges,
        'gustoApprovalRemainders': gustoApprovalRemainders,
        'issueReported': issueReported,
        'poApproval': poApproval,
        'contractorSignUp': contractorSignUp,
      };
}

class ContractorEmailNotificationNecessaryPreference {
  bool? gustoApproved;
  bool? opportunities;
  bool? sowGenerated;
  bool? poGenerated;
  bool? poAutoAccept;

  bool? poApproval;

  ContractorEmailNotificationNecessaryPreference({
    this.gustoApproved,
    this.opportunities,
    this.sowGenerated,
    this.poGenerated,
    this.poAutoAccept,
    this.poApproval,
  });

  factory ContractorEmailNotificationNecessaryPreference.fromJson(
          Map<String, dynamic> json) =>
      ContractorEmailNotificationNecessaryPreference(
        gustoApproved: json["gustoApproved"],
        opportunities: json["opportunities"],
        sowGenerated: json["sowGenerated"],
        poGenerated: json["poGenerated"],
        poAutoAccept: json["poAutoAccept"],
        poApproval: json["poApproval"] ?? false, // Default to false if null
      );

  Map<String, dynamic> toJson() => {
        "gustoApproved": gustoApproved,
        "opportunities": opportunities,
        "sowGenerated": sowGenerated,
        "poGenerated": poGenerated,
        "poAutoAccept": poAutoAccept,
        "poApproval": poApproval ?? false, // Default to false if null
      };
}

class ContractorEmailNotificationOptionalPreference {
  bool? isWorkHoursUpdated;
  bool? isPositionChanges;
  bool? isNewNoteAdded;
  bool? profileApproval;
  bool? issueReported;
  bool? preBooking;
  bool? gustoApprovalRemainders;
  bool? passwordUpdated;
  bool? newPositionAssigned;
  bool? reimbursements;

  ContractorEmailNotificationOptionalPreference({
    this.isWorkHoursUpdated,
    this.isPositionChanges,
    this.isNewNoteAdded,
    this.newPositionAssigned,
    this.reimbursements,
    this.profileApproval,
    this.issueReported,
    this.preBooking,
    this.gustoApprovalRemainders,
    this.passwordUpdated,
  });

  factory ContractorEmailNotificationOptionalPreference.fromJson(
          Map<String, dynamic> json) =>
      ContractorEmailNotificationOptionalPreference(
        isWorkHoursUpdated: json["isWorkHoursUpdated"],
        newPositionAssigned: json["newPositionAssigned"],
        reimbursements: json["reimbursements"],
        isPositionChanges: json["isPositionChanges"],
        isNewNoteAdded: json["isNewNoteAdded"],
        profileApproval: json["profileApproval"],
        issueReported: json["issueReported"],
        preBooking: json["preBooking"],
        gustoApprovalRemainders: json["gustoApprovalRemainders"],
        passwordUpdated: json["passwordUpdated"],
      );

  Map<String, dynamic> toJson() => {
        "isWorkHoursUpdated": isWorkHoursUpdated,
        "isPositionChanges": isPositionChanges,
        "isNewNoteAdded": isNewNoteAdded,
        "newPositionAssigned": newPositionAssigned,
        "reimbursements": reimbursements,
        "profileApproval": profileApproval,
        "issueReported": issueReported,
        "preBooking": preBooking,
        "gustoApprovalRemainders": gustoApprovalRemainders,
        "passwordUpdated": passwordUpdated,
      };
}
