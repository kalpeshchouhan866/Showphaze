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
        events!.add(EventsEstimate.fromJson(v));
      });
    }
    currentPage = json['currentPage'];
    totalPages = json['totalPages'];
    totalEvents = json['totalEvents'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (events != null) {
      data['events'] = events!.map((v) => v.toJson()).toList();
    }
    data['currentPage'] = currentPage;
    data['totalPages'] = totalPages;
    data['totalEvents'] = totalEvents;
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
  num? estimatedProfit;
  num? grandTotalEstimate;
  ContactInformation? contactInformation;
  dynamic clientDetail;
    String? eventTimeZone;
  bool? eventEditedByClient;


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
      this.eventEditedByClient,
      this.clientDetail});

  EventsEstimate.fromJson(Map<String, dynamic> json) {
    terms = json['terms'] != null ? Terms.fromJson(json['terms']) : null;
    tax = json['tax'] != null ? Tax.fromJson(json['tax']) : null;
    sId = json['_id'];
    contactInformationId = json['contactInformationId'];
    sessionId =
        json['sessionId'] != null ? List<String>.from(json['sessionId']) : null;
    assignedCoordinatorId = json['assignedCoordinatorId'] != null
        ? List<String>.from(json['assignedCoordinatorId'])
        : null;
    assignedContractorId = json['assignedContractorId'] != null
        ? List<String>.from(json['assignedContractorId'])
        : null;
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
    eventEditedByClient = json['eventEditedByClient'] ?? false;
    if (json['estimate'] != null) {
      estimate = <Estimate>[];
      json['estimate'].forEach((v) {
        estimate!.add(Estimate.fromJson(v));
      });
    }
    if (json['estimateChat'] != null) {
      estimateChat = <EstimateChats>[];
      json['estimateChat'].forEach((v) {
        estimateChat!.add(EstimateChats.fromJson(v));
      });
    }
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
    userId = json['userId'];
    estimatedProfit = json['estimatedProfit'];
    grandTotalEstimate = json['grandTotalEstimate'];
    contactInformation = json['contactInformation'] != null
        ? ContactInformation.fromJson(json['contactInformation'])
        : null;
    clientDetail = json['clientDetail'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (terms != null) {
      data['terms'] = terms!.toJson();
    }
    if (tax != null) {
      data['tax'] = tax!.toJson();
    }
    data['_id'] = sId;
    data['contactInformationId'] = contactInformationId;
    data['sessionId'] = sessionId;
    data['assignedCoordinatorId'] = assignedCoordinatorId;
    data['assignedContractorId'] = assignedContractorId;
    data['eventName'] = eventName;
    data['eventStart'] = eventStart;
    data['eventEnd'] = eventEnd;
    data['venue'] = venue;
    data['poNumber'] = poNumber;
    data['venueAddressLine1'] = venueAddressLine1;
    data['venueAddressLine2'] = venueAddressLine2;
    data['venueCity'] = venueCity;
    data['venueState'] = venueState;
    data['venueZipCode'] = venueZipCode;
    data['approved'] = approved;
    data['isRejected'] = isRejected;
    data['clientApproved'] = clientApproved;
    data['submitted'] = submitted;
    data['isDeleted'] = isDeleted;
    data['isEstimateGenerated'] = isEstimateGenerated;
    data['isEventEditedAfterEstimate'] = isEventEditedAfterEstimate;
    data['newEstimateRequestValue'] = newEstimateRequestValue;
    data['isNewEstimateRequest'] = isNewEstimateRequest;
    data['showContractorInitials'] = showContractorInitials;
    data['markEventComplete'] = markEventComplete;
    data['eventTimezone'] = eventTimezone;
    data['eventEditedByClient'] = eventEditedByClient;
    data['jobNumber'] = jobNumber;
    if (estimate != null) {
      data['estimate'] = estimate!.map((v) => v.toJson()).toList();
    }
    if (estimateChat != null) {
      data['estimateChat'] = estimateChat!.map((v) => v.toJson()).toList();
    }
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    data['userId'] = userId;
    data['estimatedProfit'] = estimatedProfit;
    data['grandTotalEstimate'] = grandTotalEstimate;
    if (contactInformation != null) {
      data['contactInformation'] = contactInformation!.toJson();
    }
    data['clientDetail'] = clientDetail;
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['comment'] = comment;
    data['name'] = name;
    data['clientId'] = clientId;
    data['_id'] = sId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}

class Terms {
  num? halfDayHours;
  num? fullDayHours;
  num? overTimeHours;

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

class Estimate {
  String? sessionId;
  String? estimateSession;
  String? sId;

  Estimate({this.sessionId, this.estimateSession, this.sId});

  Estimate.fromJson(Map<String, dynamic> json) {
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
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['mobile'] = mobile;
    data['email'] = email;
    data['company'] = company;
    data['isDeleted'] = isDeleted;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    data['eventId'] = eventId;
    return data;
  }
}
