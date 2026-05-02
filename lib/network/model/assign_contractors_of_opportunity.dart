class AssignContractorsOfOpportunity {
  final ContractorDetails? contractorDetails;
  final String? updatedDate;
  final bool? contAssignedForSameDate;
  final String? status;

  AssignContractorsOfOpportunity({
    this.contractorDetails,
    this.updatedDate,
    this.contAssignedForSameDate,
    this.status,
  });

  factory AssignContractorsOfOpportunity.fromJson(Map<String, dynamic> json) {
    return AssignContractorsOfOpportunity(
      contractorDetails: json['contractorDetails'] != null
          ? ContractorDetails.fromJson(json['contractorDetails'])
          : null,
      updatedDate: json['updatedDate'] as String?,
      contAssignedForSameDate: json['contAssignedForSameDate'] as bool?,
      status: json['status'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'contractorDetails': contractorDetails?.toJson(),
      'updatedDate': updatedDate,
      'contAssignedForSameDate': contAssignedForSameDate,
      'status': status,
    };
  }
}

class ContractorDetails {
  final String? id;
  final String? name;
  final String? middleName;
  final String? lastName;

  final String? preferredName;
  final String? preferredname;
  final String? email;
  final String? mobile;
  final bool? isActive;
  final bool? isApproved;
  final bool? isContractorFlagged;
  final bool? isContractorRestricted;
  final bool? isGustoApproved;
  final String? contractorType;
  final String? flaggedRemark;
  final String? restrictedRemark;
  final String? profileId;
  final String? workBookId;
  final bool? isADPCompleted;
  final bool? isPersonalInformationAdded;
  final bool? isRoleInformationAdded;
  final bool? isAgreementAccepted;
  final bool? smsPermissionStatus;
  final bool? smsConsentStatusBySms;

  ContractorDetails({
    this.id,
    this.name,
    this.middleName,
    this.preferredName,
    this.preferredname,
    this.lastName,
    this.email,
    this.mobile,
    this.isActive,
    this.isApproved,
    this.isContractorFlagged,
    this.isContractorRestricted,
    this.isGustoApproved,
    this.contractorType,
    this.flaggedRemark,
    this.restrictedRemark,
    this.profileId,
    this.workBookId,
    this.isADPCompleted,
    this.isPersonalInformationAdded,
    this.isRoleInformationAdded,
    this.isAgreementAccepted,
    this.smsPermissionStatus,
    this.smsConsentStatusBySms,
  });

  factory ContractorDetails.fromJson(Map<String, dynamic> json) {
    return ContractorDetails(
      id: json['_id'] as String?,
      name: json['name'] as String?,
      middleName: json['middleName'],
      preferredName: json['preferredName'],
      preferredname: json['preferredname'],
      lastName: (json['lastName'] ?? '') as String,
      email: json['email'] as String?,
      mobile: json['mobile'] as String?,
      isActive: json['isActive'] as bool?,
      isApproved: json['isApproved'] as bool?,
      isContractorFlagged: json['isContractorFlagged'] as bool?,
      isContractorRestricted: json['isContractorRestricted'] as bool? ?? false,
      isGustoApproved: json['isGustoApproved'] as bool?,
      contractorType: json['contractorType'] as String?,
      flaggedRemark: json['flaggedRemark'] as String?,
      restrictedRemark: json['restrictedRemark'] as String?,
      profileId: json['profileId'] as String?,
      workBookId: json['workBookId'] as String?,
      isADPCompleted: json['isADPCompleted'] as bool?,
      isPersonalInformationAdded: json['isPersonalInformationAdded'] as bool?,
      isRoleInformationAdded: json['isRoleInformationAdded'] as bool?,
      isAgreementAccepted: json['isAgreementAccepted'] as bool?,
      smsPermissionStatus: json['smsPermissionStatus'] as bool?,
      smsConsentStatusBySms: json['smsConsentStatusBySms'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'preferredName': preferredName,
      'preferredname': preferredname,
      'middleName': middleName,
      'lastName': lastName,
      'email': email,
      'mobile': mobile,
      'isActive': isActive,
      'isApproved': isApproved,
      'isContractorFlagged': isContractorFlagged,
      'isContractorRestricted': isContractorRestricted,
      'isGustoApproved': isGustoApproved,
      'contractorType': contractorType,
      'flaggedRemark': flaggedRemark,
      'restrictedRemark': restrictedRemark,
      'profileId': profileId,
      'workBookId': workBookId,
      'isADPCompleted': isADPCompleted,
      'isPersonalInformationAdded': isPersonalInformationAdded,
      'isRoleInformationAdded': isRoleInformationAdded,
      'isAgreementAccepted': isAgreementAccepted,
      'smsPermissionStatus': smsPermissionStatus,
      'smsConsentStatusBySms': smsConsentStatusBySms,
    };
  }
}
