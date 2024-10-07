class EventInfoModel {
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
  String? sId;
  List<String>? estimate;
  List<String>? estimateChat;
  String? createdAt;
  String? updatedAt;
  int? iV;

  EventInfoModel({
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
    this.sId,
    this.estimate,
    this.estimateChat,
    this.createdAt,
    this.updatedAt,
    this.iV,
  });

  EventInfoModel.fromJson(Map<String, dynamic> json) {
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
    sId = json['_id'];
    estimate = json['estimate'] != null ? List<String>.from(json['estimate']) : null;
    estimateChat = json['estimateChat'] != null ? List<String>.from(json['estimateChat']) : null;
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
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
    data['jobNumber'] = jobNumber;
    data['_id'] = sId;
    data['estimate'] = estimate;
    data['estimateChat'] = estimateChat;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }
}

