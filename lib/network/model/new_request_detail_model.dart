class NewRequestDetailModel {
  EventData? eventData;
  CoordinatorData? coordinatorData;
  ContactInformationData? contactInformationData;
  List<SessionData>? sessionData;

  NewRequestDetailModel(
      {this.eventData,
        this.coordinatorData,
        this.contactInformationData,
        this.sessionData});

  NewRequestDetailModel.fromJson(Map<String, dynamic> json) {
    eventData = json['eventData'] != null
        ? new EventData.fromJson(json['eventData'])
        : null;
    coordinatorData = json['coordinatorData'] != null
        ? new CoordinatorData.fromJson(json['coordinatorData'])
        : null;
    contactInformationData = json['contactInformationData'] != null
        ? new ContactInformationData.fromJson(json['contactInformationData'])
        : null;
    if (json['sessionData'] != null) {
      sessionData = <SessionData>[];
      json['sessionData'].forEach((v) {
        sessionData!.add(new SessionData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.eventData != null) {
      data['eventData'] = this.eventData!.toJson();
    }
    if (this.coordinatorData != null) {
      data['coordinatorData'] = this.coordinatorData!.toJson();
    }
    if (this.contactInformationData != null) {
      data['contactInformationData'] = this.contactInformationData!.toJson();
    }
    if (this.sessionData != null) {
      data['sessionData'] = this.sessionData!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class EventData {
  String? sId;
  String? eventName;
  String? eventStart;
  String? eventEnd;
  String? eventVenue;

  EventData(
      {this.sId,
        this.eventName,
        this.eventStart,
        this.eventEnd,
        this.eventVenue});

  EventData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    eventName = json['eventName'];
    eventStart = json['eventStart'];
    eventEnd = json['eventEnd'];
    eventVenue = json['eventVenue'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['eventName'] = this.eventName;
    data['eventStart'] = this.eventStart;
    data['eventEnd'] = this.eventEnd;
    data['eventVenue'] = this.eventVenue;
    return data;
  }
}

class CoordinatorData {
  String? sId;
  String? fullName;
  String? email;
  String? mobile;

  CoordinatorData({this.sId, this.fullName, this.email, this.mobile});

  CoordinatorData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    fullName = json['fullName'];
    email = json['email'];
    mobile = json['mobile'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['fullName'] = this.fullName;
    data['email'] = this.email;
    data['mobile'] = this.mobile;
    return data;
  }
}

class ContactInformationData {
  String? sId;
  String? firstName;
  String? lastName;
  String? mobile;
  String? email;
  String? company;

  ContactInformationData(
      {this.sId,
        this.firstName,
        this.lastName,
        this.mobile,
        this.email,
        this.company});

  ContactInformationData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    mobile = json['mobile'];
    email = json['email'];
    company = json['company'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['mobile'] = this.mobile;
    data['email'] = this.email;
    data['company'] = this.company;
    return data;
  }
}

class SessionData {
  String? sId;
  String? sessionName;
  String? sessionStart;
  String? sessionEnd;
  int? positionsCount;

  SessionData(
      {this.sId,
        this.sessionName,
        this.sessionStart,
        this.sessionEnd,
        this.positionsCount});

  SessionData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    sessionName = json['sessionName'];
    sessionStart = json['sessionStart'];
    sessionEnd = json['sessionEnd'];
    positionsCount = json['positionsCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['sessionName'] = this.sessionName;
    data['sessionStart'] = this.sessionStart;
    data['sessionEnd'] = this.sessionEnd;
    data['positionsCount'] = this.positionsCount;
    return data;
  }
}
