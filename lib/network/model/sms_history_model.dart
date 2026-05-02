class SmsHistoryModel {
  final String? message;
  final String? smsSentOn;
  final List<SmsUserModel>? users;
  final String? parentId;
  final SenderModel? sender;

  SmsHistoryModel({
    this.message,
    this.smsSentOn,
    this.users,
    this.parentId,
    this.sender,
  });

  factory SmsHistoryModel.fromJson(Map<String, dynamic> json) {
    return SmsHistoryModel(
      message: json['message'],
      smsSentOn: json['smsSentOn'],
      users: json['users'] != null
          ? (json['users'] as List)
              .map((user) => SmsUserModel.fromJson(user))
              .toList()
          : null,
      parentId: json['parentId'],
      sender:
          json['sender'] != null ? SenderModel.fromJson(json['sender']) : null,
    );
  }
}

class SenderModel {
  final String? id;
  final String? name;
  final String? email;
  final String? mobile;
  final String? userRole;

  SenderModel({
    this.id,
    this.name,
    this.email,
    this.mobile,
    this.userRole,
  });

  factory SenderModel.fromJson(Map<String, dynamic> json) {
    return SenderModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      mobile: json['mobile'],
      userRole: json['userRole'],
    );
  }
}

class SmsUserModel {
  final String? id;
  final String? name;
  final String? mobile;

  SmsUserModel({
    this.id,
    this.name,
    this.mobile,
  });

  factory SmsUserModel.fromJson(Map<String, dynamic> json) {
    return SmsUserModel(
      id: json['id'] ?? json['_id'],
      name: json['name'],
      mobile: json['mobile'],
    );
  }
}