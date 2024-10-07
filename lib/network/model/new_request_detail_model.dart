class NewRequestDetailModel {
  EventData? eventData;
  List<CoordinatorData>? coordinatorData;
  ContactInformationData? contactInformationData;
  List<SessionData>? sessionData;

  NewRequestDetailModel(
      {this.eventData,
      this.coordinatorData,
      this.contactInformationData,
      this.sessionData});

  NewRequestDetailModel.fromJson(Map<String, dynamic> json) {
    eventData = json['eventData'] != null
        ? EventData.fromJson(json['eventData'])
        : null;
    coordinatorData = json['coordinatorData'] != null
        ? (json['coordinatorData'] as List)
            .map((i) => CoordinatorData.fromJson(i))
            .toList()
        : <CoordinatorData>[];
    contactInformationData = json['contactInformationData'] != null
        ? ContactInformationData.fromJson(json['contactInformationData'])
        : null;
    if (json['sessionData'] != null) {
      sessionData = <SessionData>[];
      json['sessionData'].forEach((v) {
        sessionData!.add(SessionData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (eventData != null) {
      data['eventData'] = eventData!.toJson();
    }
    if (coordinatorData != null) {
      data['coordinatorData'] =
          coordinatorData!.map((v) => v.toJson()).toList();
    }
    if (contactInformationData != null) {
      data['contactInformationData'] = contactInformationData!.toJson();
    }
    if (sessionData != null) {
      data['sessionData'] = sessionData!.map((v) => v.toJson()).toList();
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
  String? location;
  List<SessionEstimate>? sessionsEstimate;
  Terms? terms;
  Tax? tax;
  dynamic estimatedProfit;
  dynamic estimateGrandTotal;
  bool? approved;
  bool? clientApproved;
  bool? isRejected;
  bool? isEstimateGenerated;
  bool? isEventEditedAfterEstimate;
  int? newEstimateRequestValue;
  bool? isNewEstimateRequest;
  bool? showContractorInitials;

  EventData({
    this.sId,
    this.eventName,
    this.eventStart,
    this.eventEnd,
    this.eventVenue,
    this.location,
    this.sessionsEstimate,
    this.terms,
    this.tax,
    this.estimatedProfit,
    this.estimateGrandTotal,
    this.approved,
    this.clientApproved,
    this.isRejected,
    this.isEstimateGenerated,
    this.isEventEditedAfterEstimate,
    this.newEstimateRequestValue,
    this.isNewEstimateRequest,
    this.showContractorInitials,
  });

  EventData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    eventName = json['eventName'];
    eventStart = json['eventStart'];
    eventEnd = json['eventEnd'];
    location = json['location'];
    eventVenue = json['eventVenue'];
    if (json['sessionsEstimate'] != null) {
      sessionsEstimate = <SessionEstimate>[];
      json['sessionsEstimate'].forEach((v) {
        sessionsEstimate!.add(SessionEstimate.fromJson(v));
      });
    }
    terms = json['terms'] != null ? Terms.fromJson(json['terms']) : null;
    tax = json['tax'] != null ? Tax.fromJson(json['tax']) : null;
    estimatedProfit = json['estimatedProfit'];
    estimateGrandTotal = json['estimateGrandTotal'];
    approved = json['approved'];
    clientApproved = json['clientApproved'];
    isRejected = json['isRejected'];
    isEstimateGenerated = json['isEstimateGenerated'];
    isEventEditedAfterEstimate = json['isEventEditedAfterEstimate'];
    newEstimateRequestValue = json['newEstimateRequestValue'];
    isNewEstimateRequest = json['isNewEstimateRequest'];
    showContractorInitials = json['showContractorInitials'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['eventName'] = eventName;
    data['eventStart'] = eventStart;
    data['eventEnd'] = eventEnd;
    data['eventVenue'] = eventVenue;
    data['location'] = location;
    if (sessionsEstimate != null) {
      data['sessionsEstimate'] =
          sessionsEstimate!.map((v) => v.toJson()).toList();
    }
    if (terms != null) {
      data['terms'] = terms!.toJson();
    }
    if (tax != null) {
      data['tax'] = tax!.toJson();
    }
    data['estimatedProfit'] = estimatedProfit;
    data['estimateGrandTotal'] = estimateGrandTotal;
    data['approved'] = approved;
    data['clientApproved'] = clientApproved;
    data['isRejected'] = isRejected;
    data['isEstimateGenerated'] = isEstimateGenerated;
    data['isEventEditedAfterEstimate'] = isEventEditedAfterEstimate;
    data['newEstimateRequestValue'] = newEstimateRequestValue;
    data['isNewEstimateRequest'] = isNewEstimateRequest;
    data['showContractorInitials'] = showContractorInitials;
    return data;
  }
}

class SessionEstimate {
  String? sessionId;
  String? estimateSession;
  String? sId;

  SessionEstimate({this.sessionId, this.estimateSession, this.sId});

  SessionEstimate.fromJson(Map<String, dynamic> json) {
    sessionId = json['sessionId'];
    estimateSession = json['estimateSession'].toString();
    sId = json['_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['sessionId'] = sessionId;
    data['estimateSession'] = estimateSession;
    data['_id'] = sId;
    return data;
  }
}

class Terms {
  int? halfDayHours;
  int? fullDayHours;
  int? overTimeHours;

  Terms({this.halfDayHours, this.fullDayHours, this.overTimeHours});

  Terms.fromJson(Map<String, dynamic> json) {
    halfDayHours = json['halfDayHours'];
    fullDayHours = json['fullDayHours'];
    overTimeHours = json['overTimeHours'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['halfDayHours'] = halfDayHours;
    data['fullDayHours'] = fullDayHours;
    data['overTimeHours'] = overTimeHours;
    return data;
  }
}

class Tax {
  String? taxName;
  int? taxValue;

  Tax({this.taxName, this.taxValue});

  Tax.fromJson(Map<String, dynamic> json) {
    taxName = json['taxName'];
    taxValue = json['taxValue'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['taxName'] = taxName;
    data['taxValue'] = taxValue;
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['fullName'] = fullName;
    data['email'] = email;
    data['mobile'] = mobile;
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['mobile'] = mobile;
    data['email'] = email;
    data['company'] = company;
    return data;
  }
}

class SessionData {
  String? sId;
  String? sessionName;
  String? sessionStart;
  String? sessionEnd;
  int? positionsCount;
  String? sessionContactPoint;
  String? mobile;
  String? sessionLocation;
  bool? isDeleted;

  SessionData({
    this.sId,
    this.sessionName,
    this.sessionStart,
    this.sessionEnd,
    this.positionsCount,
    this.sessionContactPoint,
    this.mobile,
    this.sessionLocation,
    this.isDeleted,
  });

  SessionData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    sessionName = json['sessionName'];
    sessionStart = json['sessionStart'];
    sessionEnd = json['sessionEnd'];
    positionsCount = json['positionsCount'];
    sessionContactPoint = json['sessionContactPoint'];
    mobile = json['mobile'];
    sessionLocation = json['sessionLocation'];
    isDeleted = json['isDeleted'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['sessionName'] = sessionName;
    data['sessionStart'] = sessionStart;
    data['sessionEnd'] = sessionEnd;
    data['positionsCount'] = positionsCount;
    data['sessionContactPoint'] = sessionContactPoint;
    data['mobile'] = mobile;
    data['sessionLocation'] = sessionLocation;
    data['isDeleted'] = isDeleted;
    return data;
  }
}
