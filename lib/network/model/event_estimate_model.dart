class EventEstimateModel {
  List<EventsEstimate>? events;
  int? currentPage;
  int? totalPages;
  int? totalEvents;

  EventEstimateModel(
      {this.events, this.currentPage, this.totalPages, this.totalEvents});

  EventEstimateModel.fromJson(Map<String, dynamic> json) {
    if (json['events'] != null) {
      events = <EventsEstimate>[];
      json['events'].forEach((v) {
        events!.add(new EventsEstimate.fromJson(v));
      });
    }
    currentPage = json['currentPage'];
    totalPages = json['totalPages'];
    totalEvents = json['totalEvents'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.events != null) {
      data['events'] = this.events!.map((v) => v.toJson()).toList();
    }
    data['currentPage'] = this.currentPage;
    data['totalPages'] = this.totalPages;
    data['totalEvents'] = this.totalEvents;
    return data;
  }
}

class EventsEstimate {
  Terms? terms;
  Tax? tax;
  String? sId;
  String? contactInformationId;
  List<String>? sessionId;
  List<String>? assignedCoordinatorId;
  List<String>? assignedContractorId;
  String? eventName;
  String? eventStart;
  String? eventEnd;
  String? venue;
  String? poNumber;
  String? venueAddressLine1;
  String? venueAddressLine2;
  String? venueCity;
  String? venueState;
  String? venueZipCode;
  bool? approved;
  bool? isRejected;
  bool? clientApproved;
  bool? submitted;
  bool? isDeleted;
  bool? isEstimateGenerated;
  bool? isEventEditedAfterEstimate;
  int? newEstimateRequestValue;
  bool? isNewEstimateRequest;
  bool? showContractorInitials;
  bool? markEventComplete;
  String? eventTimezone;
  int? jobNumber;
  List<Estimate>? estimate;
  List<EstimateChats>? estimateChat;
  String? createdAt;
  String? updatedAt;
  int? iV;
  String? userId;
  dynamic estimatedProfit;
  dynamic grandTotalEstimate;
  ContactInformation? contactInformation;
  dynamic clientDetail;

  EventsEstimate(
      {this.terms,
        this.tax,
        this.sId,
        this.contactInformationId,
        this.sessionId,
        this.assignedCoordinatorId,
        this.assignedContractorId,
        this.eventName,
        this.eventStart,
        this.eventEnd,
        this.venue,
        this.poNumber,
        this.venueAddressLine1,
        this.venueAddressLine2,
        this.venueCity,
        this.venueState,
        this.venueZipCode,
        this.approved,
        this.isRejected,
        this.clientApproved,
        this.submitted,
        this.isDeleted,
        this.isEstimateGenerated,
        this.isEventEditedAfterEstimate,
        this.newEstimateRequestValue,
        this.isNewEstimateRequest,
        this.showContractorInitials,
        this.markEventComplete,
        this.eventTimezone,
        this.jobNumber,
        this.estimate,
        this.estimateChat,
        this.createdAt,
        this.updatedAt,
        this.iV,
        this.userId,
        this.estimatedProfit,
        this.grandTotalEstimate,
        this.contactInformation,
        this.clientDetail});

  EventsEstimate.fromJson(Map<String, dynamic> json) {
    terms = json['terms'] != null ? new Terms.fromJson(json['terms']) : null;
    tax = json['tax'] != null ? new Tax.fromJson(json['tax']) : null;
    sId = json['_id'];
    contactInformationId = json['contactInformationId'];
    sessionId = json['sessionId'] != null ? List<String>.from(json['sessionId']) : null;
    assignedCoordinatorId = json['assignedCoordinatorId'] != null ? List<String>.from(json['assignedCoordinatorId']) : null;
    assignedContractorId = json['assignedContractorId'] != null ? List<String>.from(json['assignedContractorId']) : null;
    eventName = json['eventName'];
    eventStart = json['eventStart'];
    eventEnd = json['eventEnd'];
    venue = json['venue'];
    poNumber = json['poNumber'];
    venueAddressLine1 = json['venueAddressLine1'];
    venueAddressLine2 = json['venueAddressLine2'];
    venueCity = json['venueCity'];
    venueState = json['venueState'];
    venueZipCode = json['venueZipCode'];
    approved = json['approved'];
    isRejected = json['isRejected'];
    clientApproved = json['clientApproved'];
    submitted = json['submitted'];
    isDeleted = json['isDeleted'];
    isEstimateGenerated = json['isEstimateGenerated'];
    isEventEditedAfterEstimate = json['isEventEditedAfterEstimate'];
    newEstimateRequestValue = json['newEstimateRequestValue'];
    isNewEstimateRequest = json['isNewEstimateRequest'];
    showContractorInitials = json['showContractorInitials'];
    markEventComplete = json['markEventComplete'];
    eventTimezone = json['eventTimezone'];
    jobNumber = json['jobNumber'];
    if (json['estimate'] != null) {
      estimate = <Estimate>[];
      json['estimate'].forEach((v) {
        estimate!.add(new Estimate.fromJson(v));
      });
    }
    if (json['estimateChat'] != null) {
      estimateChat = <EstimateChats>[];
      json['estimateChat'].forEach((v) {
        estimateChat!.add(new EstimateChats.fromJson(v));
      });
    }
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
    userId = json['userId'];
    estimatedProfit = json['estimatedProfit'];
    grandTotalEstimate = json['grandTotalEstimate'];
    contactInformation = json['contactInformation'] != null
        ? new ContactInformation.fromJson(json['contactInformation'])
        : null;
    clientDetail = json['clientDetail'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.terms != null) {
      data['terms'] = this.terms!.toJson();
    }
    if (this.tax != null) {
      data['tax'] = this.tax!.toJson();
    }
    data['_id'] = this.sId;
    data['contactInformationId'] = this.contactInformationId;
    data['sessionId'] = this.sessionId;
    data['assignedCoordinatorId'] = this.assignedCoordinatorId;
    data['assignedContractorId'] = this.assignedContractorId;
    data['eventName'] = this.eventName;
    data['eventStart'] = this.eventStart;
    data['eventEnd'] = this.eventEnd;
    data['venue'] = this.venue;
    data['poNumber'] = this.poNumber;
    data['venueAddressLine1'] = this.venueAddressLine1;
    data['venueAddressLine2'] = this.venueAddressLine2;
    data['venueCity'] = this.venueCity;
    data['venueState'] = this.venueState;
    data['venueZipCode'] = this.venueZipCode;
    data['approved'] = this.approved;
    data['isRejected'] = this.isRejected;
    data['clientApproved'] = this.clientApproved;
    data['submitted'] = this.submitted;
    data['isDeleted'] = this.isDeleted;
    data['isEstimateGenerated'] = this.isEstimateGenerated;
    data['isEventEditedAfterEstimate'] = this.isEventEditedAfterEstimate;
    data['newEstimateRequestValue'] = this.newEstimateRequestValue;
    data['isNewEstimateRequest'] = this.isNewEstimateRequest;
    data['showContractorInitials'] = this.showContractorInitials;
    data['markEventComplete'] = this.markEventComplete;
    data['eventTimezone'] = this.eventTimezone;
    data['jobNumber'] = this.jobNumber;
    if (this.estimate != null) {
      data['estimate'] = this.estimate!.map((v) => v.toJson()).toList();
    }
    if (this.estimateChat != null) {
      data['estimateChat'] = this.estimateChat!.map((v) => v.toJson()).toList();
    }
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    data['userId'] = this.userId;
    data['estimatedProfit'] = this.estimatedProfit;
    data['grandTotalEstimate'] = this.grandTotalEstimate;
    if (this.contactInformation != null) {
      data['contactInformation'] = this.contactInformation!.toJson();
    }
    data['clientDetail'] = this.clientDetail;
    return data;
  }
}

class EstimateChats {
  String? comment;
  String? name;
  String? clientId;
  String? sId;
  String? createdAt;
  String? updatedAt;

  EstimateChats(
      {this.comment,
        this.name,
        this.clientId,
        this.sId,
        this.createdAt,
        this.updatedAt});

  EstimateChats.fromJson(Map<String, dynamic> json) {
    comment = json['comment'];
    name = json['name'];
    clientId = json['clientId'];
    sId = json['_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['comment'] = this.comment;
    data['name'] = this.name;
    data['clientId'] = this.clientId;
    data['_id'] = this.sId;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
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

class Estimate {
  String? sessionId;
  int? estimateSession;
  String? sId;

  Estimate({this.sessionId, this.estimateSession, this.sId});

  Estimate.fromJson(Map<String, dynamic> json) {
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

class ContactInformation {
  String? sId;
  String? firstName;
  String? lastName;
  String? mobile;
  String? email;
  String? company;
  bool? isDeleted;
  String? createdAt;
  String? updatedAt;
  int? iV;
  String? eventId;

  ContactInformation(
      {this.sId,
        this.firstName,
        this.lastName,
        this.mobile,
        this.email,
        this.company,
        this.isDeleted,
        this.createdAt,
        this.updatedAt,
        this.iV,
        this.eventId});

  ContactInformation.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    mobile = json['mobile'];
    email = json['email'];
    company = json['company'];
    isDeleted = json['isDeleted'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
    eventId = json['eventId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['mobile'] = this.mobile;
    data['email'] = this.email;
    data['company'] = this.company;
    data['isDeleted'] = this.isDeleted;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    data['eventId'] = this.eventId;
    return data;
  }
}
