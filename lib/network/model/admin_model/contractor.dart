class Contractor {
  final ApprovedBy? approvedBy;
  final EmailNotificationPreference? emailNotificationPreference;
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? mailingAddress;
  final String? mobile;
  final String? state;
  final String? city;
  final String? zipCode;
  final int? einNumber;
  final List<String>? citiesAbleToWork;
  final String? companyName;
  final String? userRole;
  final bool? isActive;
  final bool? isDeleted;
  final bool? isApproved;
  final bool? isTwoFactorAuthentication;
  final bool? otpUsed;
  final bool? ownCompany;
  final bool? workIndividual;
  final bool? isContractorFormCompleted;
  final bool? isPersonalInformationAdded;
  final bool? isCareerGoalsAdded;
  final bool? isRoleInformationAdded;
  final bool? isNewContractor;
  final List<String>? deviceToken;
  final List<String>? preferredPositions;
  final List<RoleExperience>? roleExperience;
  final String? profileImage;
  final String? createdAt;
  final String? updatedAt;
  final int? v;
  final String? certificatesAccreditations;
  final String? preferredPiecesOfGear;
  final String? rolesWorked;
  final String? careerHighlights;
  final String? professionalGoals;
  final String? approvedOn;

  Contractor({
    this.approvedBy,
    this.emailNotificationPreference,
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.mailingAddress,
    this.mobile,
    this.state,
    this.city,
    this.zipCode,
    this.einNumber,
    this.citiesAbleToWork,
    this.companyName,
    this.userRole,
    this.isActive,
    this.isDeleted,
    this.isApproved,
    this.isTwoFactorAuthentication,
    this.otpUsed,
    this.ownCompany,
    this.workIndividual,
    this.isContractorFormCompleted,
    this.isPersonalInformationAdded,
    this.isCareerGoalsAdded,
    this.isRoleInformationAdded,
    this.isNewContractor,
    this.deviceToken,
    this.preferredPositions,
    this.roleExperience,
    this.profileImage,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.certificatesAccreditations,
    this.preferredPiecesOfGear,
    this.rolesWorked,
    this.careerHighlights,
    this.professionalGoals,
    this.approvedOn,
  });

  factory Contractor.fromJson(Map<String, dynamic> json) {
    return Contractor(
      approvedBy: json['approvedBy'] != null
          ? ApprovedBy.fromJson(json['approvedBy'])
          : null,
      emailNotificationPreference: json['emailNotificationPreference'] != null
          ? EmailNotificationPreference.fromJson(json['emailNotificationPreference'])
          : null,
      id: json['_id'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      email: json['email'] as String?,
      mailingAddress: json['mailingAddress'] as String?,
      mobile: json['mobile'] as String?,
      state: json['state'] as String?,
      city: json['city'] as String?,
      zipCode: json['zipCode'] as String?,
      einNumber: json['einNumber'] as int?,
      citiesAbleToWork: (json['citiesAbleToWork'] as List?)?.map((e) => e as String).toList(),
      companyName: json['companyName'] as String?,
      userRole: json['userRole'] as String?,
      isActive: json['isActive'] as bool?,
      isDeleted: json['isDeleted'] as bool?,
      isApproved: json['isApproved'] as bool?,
      isTwoFactorAuthentication: json['isTwoFactorAuthentication'] as bool?,
      otpUsed: json['otpUsed'] as bool?,
      ownCompany: json['ownCompany'] as bool?,
      workIndividual: json['workIndividual'] as bool?,
      isContractorFormCompleted: json['isContractorFormCompleted'] as bool?,
      isPersonalInformationAdded: json['isPersonalInformationAdded'] as bool?,
      isCareerGoalsAdded: json['isCareerGoalsAdded'] as bool?,
      isRoleInformationAdded: json['isRoleInformationAdded'] as bool?,
      isNewContractor: json['isNewContractor'] as bool?,
      deviceToken: (json['deviceToken'] as List?)?.map((e) => e as String).toList(),
      preferredPositions: (json['preferredPositions'] as List<dynamic>?)
          ?.map((e) {
        if (e is Map<String, dynamic>) {
          return e['position'] as String? ?? '';
        }
        return '';
      }).toList() ?? [],
      roleExperience: (json['roleExperience'] as List?)?.map((e) => RoleExperience.fromJson(e as Map<String, dynamic>)).toList(),
      profileImage: json['profileImage'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      v: json['__v'],
      certificatesAccreditations: json['certificatesAccreditations'] as String?,
      preferredPiecesOfGear: json['preferredPiecesOfGear'] as String?,
      rolesWorked: json['rolesWorked'] as String?,
      careerHighlights: json['careerHighlights'] as String?,
      professionalGoals: json['professionalGoals'] as String?,
      approvedOn: json['approvedOn'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'approvedBy': approvedBy?.toJson(),
      'emailNotificationPreference': emailNotificationPreference?.toJson(),
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'mailingAddress': mailingAddress,
      'mobile': mobile,
      'state': state,
      'city': city,
      'zipCode': zipCode,
      'einNumber': einNumber,
      'citiesAbleToWork': citiesAbleToWork,
      'companyName': companyName,
      'userRole': userRole,
      'isActive': isActive,
      'isDeleted': isDeleted,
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
      'deviceToken': deviceToken,
      'preferredPositions': preferredPositions,
      'roleExperience': roleExperience?.map((e) => e.toJson()).toList(),
      'profileImage': profileImage,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': v,
      'certificatesAccreditations': certificatesAccreditations,
      'preferredPiecesOfGear': preferredPiecesOfGear,
      'rolesWorked': rolesWorked,
      'careerHighlights': careerHighlights,
      'professionalGoals': professionalGoals,
      'approvedOn': approvedOn,
    };
  }
}

class EmailNotificationPreference {
  final bool? isProfileLogin;
  final bool? isEventAdd;
  final bool? isEventUpdate;
  final bool? isGenerateEstimate;

  EmailNotificationPreference({
    this.isProfileLogin,
    this.isEventAdd,
    this.isEventUpdate,
    this.isGenerateEstimate,
  });

  factory EmailNotificationPreference.fromJson(Map<String, dynamic> json) {
    return EmailNotificationPreference(
      isProfileLogin: json['isProfileLogin'] as bool?,
      isEventAdd: json['isEventAdd'] as bool?,
      isEventUpdate: json['isEventUpdate'] as bool?,
      isGenerateEstimate: json['isGenerateEstimate'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isProfileLogin': isProfileLogin,
      'isEventAdd': isEventAdd,
      'isEventUpdate': isEventUpdate,
      'isGenerateEstimate': isGenerateEstimate,
    };
  }
}

class ApprovedBy {
  final String? name;
  final String? userId;

  ApprovedBy({
    this.name,
    this.userId,
  });

  factory ApprovedBy.fromJson(Map<String, dynamic> json) {
    return ApprovedBy(
      name: json['name'] as String?,
      userId: json['userId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'userId': userId,
    };
  }
}

class RoleExperience {
  final String? role;
  final int? experience;
  final String? id;

  RoleExperience({this.role, this.experience, this.id});

  factory RoleExperience.fromJson(Map<String, dynamic> json) {
    return RoleExperience(
      role: json['role'] as String?,
      experience: json['experience'] as int?,
      id: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'role': role,
      'experience': experience,
      '_id': id,
    };
  }
}
