class UserModel {
  String? id;
  String? name;
  String? firstName;
  String? lastName;
  String? mobile;
  String? profileImageUrl;
  String? email;
  bool? isTwoFactorAuthentication;
  String? userRole;
  String? companyName;
  bool? isApproved;
  bool? isActive;
  EmailNotificationPreference? emailNotificationPreference;
  String? mailingAddress;
  String? state;
  String? city;
  String? zipCode;
  int? einNumber;
  String? rolesWorked;
  String? preferredPiecesOfGear;
  String? certificatesAccreditations;
  String? careerHighlights;
  String? professionalGoals;
  List<RoleExperience>? roleExperience;
  bool? ownCompany;
  bool? workIndividual;
  bool? isPersonalInformationAdded;
  bool? isRoleInformationAdded;
  bool? isCareerGoalsAdded;
  bool? isContractorFormCompleted;
  bool? isDeleted;
  String? createdAt;

  UserModel(
      {this.id,
      this.name,
      this.firstName,
      this.lastName,
      this.mobile,
      this.profileImageUrl,
      this.email,
      this.isTwoFactorAuthentication,
      this.userRole,
      this.companyName,
      this.isApproved,
      this.isActive,
      this.emailNotificationPreference,
      this.mailingAddress,
      this.state,
      this.city,
      this.zipCode,
      this.einNumber,
      this.rolesWorked,
      this.preferredPiecesOfGear,
      this.certificatesAccreditations,
      this.careerHighlights,
      this.professionalGoals,
      this.roleExperience,
      this.ownCompany,
      this.workIndividual,
      this.isPersonalInformationAdded,
      this.isRoleInformationAdded,
      this.isCareerGoalsAdded,
      this.isContractorFormCompleted,
      this.isDeleted,
      this.createdAt});

  UserModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? json["_id"];
    name = json['name'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    mobile = json['mobile'];
    profileImageUrl = json['profileImageUrl'] ?? json["profileImage"];
    email = json['email'];
    isTwoFactorAuthentication = json['isTwoFactorAuthentication'];
    userRole = json['userRole'];
    companyName = json['companyName'];
    isApproved = json['isApproved'];
    isActive = json['isActive'];
    emailNotificationPreference = json['emailNotificationPreference'] != null
        ? EmailNotificationPreference.fromJson(
            json['emailNotificationPreference'])
        : null;
    mailingAddress = json['mailingAddress'];
    state = json['state'];
    city = json['city'];
    zipCode = json['zipCode'];
    einNumber = json['einNumber'];
    rolesWorked = json['rolesWorked'];
    preferredPiecesOfGear = json['preferredPiecesOfGear'];
    certificatesAccreditations = json['certificatesAccreditations'];
    careerHighlights = json['careerHighlights'];
    professionalGoals = json['professionalGoals'];
    if (json['roleExperience'] != null) {
      roleExperience = <RoleExperience>[];
      json['roleExperience'].forEach((v) {
        roleExperience!.add(RoleExperience.fromJson(v));
      });
    }
    ownCompany = json['ownCompany'];
    workIndividual = json['workIndividual'];
    isPersonalInformationAdded = json['isPersonalInformationAdded'];
    isRoleInformationAdded = json['isRoleInformationAdded'];
    isCareerGoalsAdded = json['isCareerGoalsAdded'];
    isContractorFormCompleted = json['isContractorFormCompleted'];
    isDeleted = json['isDeleted'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['mobile'] = mobile;
    data['profileImageUrl'] = profileImageUrl;
    data['email'] = email;
    data['isTwoFactorAuthentication'] = isTwoFactorAuthentication;
    data['userRole'] = userRole;
    data['companyName'] = companyName;
    data['isApproved'] = isApproved;
    data['isActive'] = isActive;
    if (emailNotificationPreference != null) {
      data['emailNotificationPreference'] =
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
