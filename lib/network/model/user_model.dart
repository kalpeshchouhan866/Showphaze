class UserModel {
  String? id;
  String? name;
  String? mobile;
  String? profileImageUrl;
  String? email;
  bool? isTwoFactorAuthentication;
  String? userRole;
  String? companyName;
  bool? isApproved;
  bool? isActive;
  bool? isDeleted;
  String? createdAt;
  EmailNotificationPreference? emailNotificationPreference;

  UserModel(
      {this.id,
        this.name,
        this.mobile,
        this.profileImageUrl,
        this.email,
        this.isTwoFactorAuthentication,
        this.userRole,
        this.companyName,
        this.isApproved,
        this.isActive,
        this.isDeleted,
        this.createdAt,
        this.emailNotificationPreference});

  UserModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    mobile = json['mobile'];
    profileImageUrl = json['profileImageUrl'];
    email = json['email'];
    isTwoFactorAuthentication = json['isTwoFactorAuthentication'];
    userRole = json['userRole'];
    companyName = json['companyName'];
    isApproved = json['isApproved'];
    isActive = json['isActive'];
    isDeleted = json['isDeleted'];
    createdAt = json['createdAt'];
    emailNotificationPreference = json['emailNotificationPreference'] != null
        ? EmailNotificationPreference.fromJson(
        json['emailNotificationPreference'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = id;
    data['name'] = name;
    data['mobile'] = mobile;
    data['profileImageUrl'] = profileImageUrl;
    data['email'] = email;
    data['isTwoFactorAuthentication'] = isTwoFactorAuthentication;
    data['userRole'] = userRole;
    data['companyName'] = companyName;
    data['isApproved'] = isApproved;
    data['isActive'] = isActive;
    data['isDeleted'] = isDeleted;
    data['createdAt'] = createdAt;
    if (emailNotificationPreference != null) {
      data['emailNotificationPreference'] =
          emailNotificationPreference!.toJson();
    }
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
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['isProfileLogin'] = isProfileLogin;
    data['isEventAdd'] = isEventAdd;
    data['isEventUpdate'] = isEventUpdate;
    data['isGenerateEstimate'] = isGenerateEstimate;
    return data;
  }
}
