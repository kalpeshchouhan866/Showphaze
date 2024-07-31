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
        ?  EventData.fromJson(json['eventData'])
        : null;
    coordinatorData = json['coordinatorData'] != null
        ?  CoordinatorData.fromJson(json['coordinatorData'])
        : null;
    contactInformationData = json['contactInformationData'] != null
        ?  ContactInformationData.fromJson(json['contactInformationData'])
        : null;
    if (json['sessionData'] != null) {
      sessionData = <SessionData>[];
      json['sessionData'].forEach((v) {
        sessionData!.add( SessionData.fromJson(v));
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
  int? estimateSession;
  String? sId;

  SessionEstimate({this.sessionId, this.estimateSession, this.sId});

  SessionEstimate.fromJson(Map<String, dynamic> json) {
    sessionId = json['sessionId'];
    estimateSession = json['estimateSession'];
    sId = json['_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['sessionId'] = this.sessionId;
    data['estimateSession'] = this.estimateSession;
    data['_id'] = this.sId;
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
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['halfDayHours'] = this.halfDayHours;
    data['fullDayHours'] = this.fullDayHours;
    data['overTimeHours'] = this.overTimeHours;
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
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['taxName'] = this.taxName;
    data['taxValue'] = this.taxValue;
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
  String? sessionContactPoint;
  String? mobile;
  String? sessionLocation;
  bool? isDeleted;


  SessionData(
      {this.sId,
        this.sessionName,
        this.sessionStart,
        this.sessionEnd,
        this.positionsCount,
        this.sessionContactPoint,
        this.mobile,
        this.sessionLocation,
        this.isDeleted,});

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
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['sessionName'] = this.sessionName;
    data['sessionStart'] = this.sessionStart;
    data['sessionEnd'] = this.sessionEnd;
    data['positionsCount'] = this.positionsCount;
    data['sessionContactPoint'] = sessionContactPoint;
    data['mobile'] = mobile;
    data['sessionLocation'] = sessionLocation;
    data['isDeleted'] = isDeleted;
    return data;
  }
}
