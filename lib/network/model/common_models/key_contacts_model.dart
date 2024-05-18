class KeyContactsModel {
  List<KeyContacts>? keyContacts;
  List<HeadOfficeContacts>? headOfficeContacts;

  KeyContactsModel({this.keyContacts, this.headOfficeContacts});

  KeyContactsModel.fromJson(Map<String, dynamic> json) {
    if (json['keyContacts'] != null) {
      keyContacts = <KeyContacts>[];
      json['keyContacts'].forEach((v) {
        keyContacts!.add(KeyContacts.fromJson(v));
      });
    }
    if (json['headOfficeContacts'] != null) {
      headOfficeContacts = <HeadOfficeContacts>[];
      json['headOfficeContacts'].forEach((v) {
        headOfficeContacts!.add(HeadOfficeContacts.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (keyContacts != null) {
      data['keyContacts'] = keyContacts!.map((v) => v.toJson()).toList();
    }
    if (headOfficeContacts != null) {
      data['headOfficeContacts'] =
          headOfficeContacts!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class KeyContacts {
  String? sId;
  String? contactName;
  String? contactTitle;
  String? contactEmail;
  String? contactPhoneNumber;
  String? createdAt;
  String? updatedAt;
  int? iV;

  KeyContacts(
      {this.sId,
        this.contactName,
        this.contactTitle,
        this.contactEmail,
        this.contactPhoneNumber,
        this.createdAt,
        this.updatedAt,
        this.iV});

  KeyContacts.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    contactName = json['contactName'];
    contactTitle = json['contactTitle'];
    contactEmail = json['contactEmail'];
    contactPhoneNumber = json['contactPhoneNumber'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['contactName'] = contactName;
    data['contactTitle'] = contactTitle;
    data['contactEmail'] = contactEmail;
    data['contactPhoneNumber'] = contactPhoneNumber;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }
}

class HeadOfficeContacts {
  String? sId;
  String? name;
  String? title;
  String? location;
  String? phone;
  String? email;
  String? userId;
  String? createdAt;
  String? updatedAt;
  int? iV;

  HeadOfficeContacts(
      {this.sId,
        this.name,
        this.title,
        this.location,
        this.phone,
        this.email,
        this.userId,
        this.createdAt,
        this.updatedAt,
        this.iV});

  HeadOfficeContacts.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    title = json['title'];
    location = json['location'];
    phone = json['phone'];
    email = json['email'];
    userId = json['userId'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['name'] = name;
    data['title'] = title;
    data['location'] = location;
    data['phone'] = phone;
    data['email'] = email;
    data['userId'] = userId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }
}
