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
  String? createdBy;
  String? otp;
  String? otpExpiration;
  String? profileImage;
  String? otpGenerationTime;
  String? otpSecret;
  String? firstName;
  String? lastName;
  int? assignedEvents;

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
    this.assignedEvents, // Added field
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      emailNotificationPreference: json['emailNotificationPreference'] != null
          ? EmailNotificationPreference.fromJson(
              json['emailNotificationPreference'])
          : null,
      sId: json['_id'],
      eventId:
          json['eventId'] != null ? List<String>.from(json['eventId']) : null,
      eventNames: json['eventNames'] != null ? List<String>.from(json['eventNames']) : null,
      fullName: json['fullName'],
      email: json['email'],
      mobile: json['mobile'],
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
      createdBy: json['createdBy'],
      otp: json['otp'],
      otpExpiration: json['otpExpiration'],
      profileImage: json['profileImage'],
      otpGenerationTime: json['otpGenerationTime'],
      otpSecret: json['otpSecret'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      assignedEvents: json['assignedEvents'],
    );
  }

  Map<String, dynamic> toJson() {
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
      'createdBy': createdBy,
      'otp': otp,
      'otpExpiration': otpExpiration,
      'profileImage': profileImage,
      'otpGenerationTime': otpGenerationTime,
      'otpSecret': otpSecret,
      'firstName': firstName,
      'lastName': lastName,
      'assignedEvents': assignedEvents,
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

class Meta {
  int? totalCount;
  int? currentPage;
  int? perPage;
  int? totalPages;

  Meta({
    this.totalCount,
    this.currentPage,
    this.perPage,
    this.totalPages,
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
