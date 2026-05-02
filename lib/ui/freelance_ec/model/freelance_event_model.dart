import 'package:showphaze/network/model/event_estimate_model.dart';

/// Freelance-specific event model with additional fields
/// Use this for getAllApprovedEventsOfFreelance API
class FreelanceEventModel {
  Terms? terms;
  Tax? tax;
  String? sId;
  // String? contactInformationId;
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
  String? eventVenue;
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
  num? estimatedProfit;
  num? grandTotalEstimate;
  ContactInformation? contactInformation;

  // Freelance-specific fields
  Location? location;
  bool? isSessionSkipped;
  bool? areAllContractorGustoApproved;
  FreelanceUserDetail? userId;
  // FreelanceContactInformationDetail? contactInformationIdDetail;
  FreelanceClientDetail? clientDetail;

  FreelanceEventModel({
    this.terms,
    this.tax,
    this.sId,
    // this.contactInformationId,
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
    this.eventVenue,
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
    this.estimatedProfit,
    this.grandTotalEstimate,
    this.contactInformation,
    this.location,
    this.isSessionSkipped,
    this.areAllContractorGustoApproved,
    this.userId,
    // this.contactInformationIdDetail,
    this.clientDetail,
  });

  FreelanceEventModel.fromJson(Map<String, dynamic> json) {
    terms = json['terms'] != null ? Terms.fromJson(json['terms']) : null;
    tax = json['tax'] != null ? Tax.fromJson(json['tax']) : null;
    sId = json['_id'];
    // contactInformationId = json['contactInformationId'] is String
    //     ? json['contactInformationId']
    //     : null;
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
    eventVenue = json['eventVenue'];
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
    estimatedProfit = json['estimatedProfit'];
    grandTotalEstimate = json['grandTotalEstimate'];

    contactInformation = json['contactInformation'] != null
        ? ContactInformation.fromJson(json['contactInformation'])
        : null;

    // Freelance-specific fields
    location =
        json['location'] != null ? Location.fromJson(json['location']) : null;
    isSessionSkipped = json['isSessionSkipped'];
    areAllContractorGustoApproved = json['areAllContractorGustoApproved'];

    userId = json['userId'] != null && json['userId'] is Map<String, dynamic>
        ? FreelanceUserDetail.fromJson(json['userId'])
        : null;

    // contactInformationIdDetail = json['contactInformationId'] != null &&
    //     json['contactInformationId'] is Map<String, dynamic>
    //     ? FreelanceContactInformationDetail.fromJson(json['contactInformationId'])
    //     : null;

    clientDetail = json['clientDetail'] != null
        ? FreelanceClientDetail.fromJson(json['clientDetail'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (terms != null) data['terms'] = terms!.toJson();
    if (tax != null) data['tax'] = tax!.toJson();
    data['_id'] = sId;
    // data['contactInformationId'] = contactInformationId;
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
    data['eventVenue'] = eventVenue;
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
    if (estimate != null) {
      data['estimate'] = estimate!.map((v) => v.toJson()).toList();
    }
    if (estimateChat != null) {
      data['estimateChat'] = estimateChat!.map((v) => v.toJson()).toList();
    }
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    data['estimatedProfit'] = estimatedProfit;
    data['grandTotalEstimate'] = grandTotalEstimate;
    if (contactInformation != null) {
      data['contactInformation'] = contactInformation!.toJson();
    }
    if (location != null) data['location'] = location!.toJson();
    data['isSessionSkipped'] = isSessionSkipped;
    data['areAllContractorGustoApproved'] = areAllContractorGustoApproved;
    if (userId != null) data['userId'] = userId!.toJson();
    // if (contactInformationIdDetail != null) {
    //   data['contactInformationId'] = contactInformationIdDetail!.toJson();
    // }
    if (clientDetail != null) data['clientDetail'] = clientDetail!.toJson();
    return data;
  }
}

class Location {
  String? latitude;
  String? longitude;

  Location({this.latitude, this.longitude});

  Location.fromJson(Map<String, dynamic> json) {
    latitude = json['latitude'];
    longitude = json['longitude'];
  }

  Map<String, dynamic> toJson() {
    return {'latitude': latitude, 'longitude': longitude};
  }
}

class FreelanceUserDetail {
  String? sId;
  String? firstName;
  String? lastName;
  String? email;
  String? mobile;
  String? companyName;

  FreelanceUserDetail({
    this.sId,
    this.firstName,
    this.lastName,
    this.email,
    this.mobile,
    this.companyName,
  });

  FreelanceUserDetail.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    email = json['email'];
    mobile = json['mobile'];
    companyName = json['companyName'];
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': sId,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'mobile': mobile,
      'companyName': companyName,
    };
  }
}

class FreelanceClientDetail {
  String? sId;
  String? firstName;
  String? lastName;
  String? email;
  String? mobile;
  String? companyName;

  FreelanceClientDetail({
    this.sId,
    this.firstName,
    this.lastName,
    this.email,
    this.mobile,
    this.companyName,
  });

  FreelanceClientDetail.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    email = json['email'];
    mobile = json['mobile'];
    companyName = json['companyName'];
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': sId,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'mobile': mobile,
      'companyName': companyName,
    };
  }
}

class FreelanceContactInformationDetail {
  String? sId;
  String? firstName;
  String? lastName;
  String? mobile;
  String? email;
  String? company;
  bool? isDeleted;
  bool? isClientSelectedFromDropdown;
  bool? isSameAddress;
  FreelanceClientDetails? clientDetails;
  String? createdAt;
  String? updatedAt;
  int? iV;
  String? eventId;

  FreelanceContactInformationDetail({
    this.sId,
    this.firstName,
    this.lastName,
    this.mobile,
    this.email,
    this.company,
    this.isDeleted,
    this.isClientSelectedFromDropdown,
    this.isSameAddress,
    this.clientDetails,
    this.createdAt,
    this.updatedAt,
    this.iV,
    this.eventId,
  });

  FreelanceContactInformationDetail.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    mobile = json['mobile'];
    email = json['email'];
    company = json['company'];
    isDeleted = json['isDeleted'];
    isClientSelectedFromDropdown = json['isClientSelectedFromDropdown'];
    isSameAddress = json['isSameAddress'];
    clientDetails = json['clientDetails'] != null
        ? FreelanceClientDetails.fromJson(json['clientDetails'])
        : null;
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
    eventId = json['eventId'];
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': sId,
      'firstName': firstName,
      'lastName': lastName,
      'mobile': mobile,
      'email': email,
      'company': company,
      'isDeleted': isDeleted,
      'isClientSelectedFromDropdown': isClientSelectedFromDropdown,
      'isSameAddress': isSameAddress,
      'clientDetails': clientDetails?.toJson(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': iV,
      'eventId': eventId,
    };
  }
}

class FreelanceClientDetails {
  String? companyAddress;
  String? cOIAddress;
  FreelanceEmails? emails;

  FreelanceClientDetails({
    this.companyAddress,
    this.cOIAddress,
    this.emails,
  });

  FreelanceClientDetails.fromJson(Map<String, dynamic> json) {
    companyAddress = json['companyAddress'];
    cOIAddress = json['COIAddress'];
    emails = json['emails'] != null
        ? FreelanceEmails.fromJson(json['emails'])
        : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'companyAddress': companyAddress,
      'COIAddress': cOIAddress,
      'emails': emails?.toJson(),
    };
  }
}

class FreelanceEmails {
  List<String>? estimateEmails;
  List<String>? invoiceEmails;
  List<String>? depositInvoiceEmails;

  FreelanceEmails({
    this.estimateEmails,
    this.invoiceEmails,
    this.depositInvoiceEmails,
  });

  FreelanceEmails.fromJson(Map<String, dynamic> json) {
    estimateEmails = json['estimateEmails'] != null
        ? List<String>.from(json['estimateEmails'])
        : null;
    invoiceEmails = json['invoiceEmails'] != null
        ? List<String>.from(json['invoiceEmails'])
        : null;
    depositInvoiceEmails = json['depositInvoiceEmails'] != null
        ? List<String>.from(json['depositInvoiceEmails'])
        : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'estimateEmails': estimateEmails,
      'invoiceEmails': invoiceEmails,
      'depositInvoiceEmails': depositInvoiceEmails,
    };
  }
}
