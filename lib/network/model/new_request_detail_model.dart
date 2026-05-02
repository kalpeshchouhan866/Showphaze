import 'package:showphaze/network/model/admin_model/admin_user.dart';

class NewRequestDetailModel {
  EventData? eventData;
  List<CoordinatorData>? coordinatorData;
  ContactInformationData? contactInformationData;
  List<SessionData>? sessionData;
  Client? client;
  List<Client>? secClientData;
  List<ReimbursementsDeductions>? reimbursementsDeductions;

  NewRequestDetailModel(
      {this.eventData,
      this.coordinatorData,
      this.contactInformationData,
      this.sessionData,
      this.client,
      this.secClientData,
      this.reimbursementsDeductions});

  NewRequestDetailModel.fromJson(Map<String, dynamic> json) {
    eventData = json['eventData'] != null
        ? EventData.fromJson(json['eventData'])
        : null;
    coordinatorData = json['coordinatorData'] != null
        ? (json['coordinatorData'] as List)
            .map((i) => CoordinatorData.fromJson(i ?? {}))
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
    client = json['Client'] != null ? Client.fromJson(json['Client']) : null;
    secClientData = json["secClientData"] == null
        ? []
        : List<Client>.from(
            json["secClientData"]!.map((x) => Client.fromJson(x)));
    reimbursementsDeductions = json['reimbursementsDeductions'] != null
        ? (json['reimbursementsDeductions'] as List)
            .map((i) => ReimbursementsDeductions.fromJson(i))
            .toList()
        : null;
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
    if (client != null) {
      data['Client'] = client!.toJson();
    }
    data["secClientData"] = secClientData == null
        ? []
        : List<dynamic>.from(secClientData!.map((x) => x.toJson()));
    if (reimbursementsDeductions != null) {
      data['reimbursementsDeductions'] =
          reimbursementsDeductions!.map((v) => v.toJson()).toList();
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
  EventRateList? eventRateList;
  Terms? terms;
  Tax? tax;
  List<String>? secUserId;
  dynamic estimatedProfit;
  dynamic estimateGrandTotal;
  bool? approved;
  bool? clientApproved;
  bool? isRejected;
  bool? isEstimateGenerated;
  String? invoiceGeneratedAt;
  String? estimateGeneratedAt;

  bool? markEventComplete;
  bool? isEventEditedAfterEstimate;
  int? newEstimateRequestValue;
  bool? isNewEstimateRequest;
  bool? showContractorInitials;
  String? eventTimeZone;
  String? venue;
  String? poNumber;
  String? venueAddressLine1;
  String? venueAddressLine2;
  String? venueCity;
  String? venueState;
  String? venueZipCode;
  bool? eventEditedByClient;
  List<ExtraContactEmail>? extraContactEmails;
  String? chatId;

  EventData({
    this.sId,
    this.secUserId,
    this.eventName,
    this.eventStart,
    this.eventEnd,
    this.eventVenue,
    this.venue,
    this.poNumber,
    this.venueAddressLine1,
    this.venueAddressLine2,
    this.venueCity,
    this.markEventComplete,
    this.venueState,
    this.venueZipCode,
    this.location,
    this.sessionsEstimate,
    this.eventRateList,
    this.estimateGeneratedAt,
    this.terms,
    this.tax,
    this.invoiceGeneratedAt,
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
    this.eventEditedByClient,
    this.eventTimeZone,
    this.extraContactEmails,
    this.chatId,
  });

  EventData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    eventName = json['eventName'];
    eventStart = json['eventStart'];
    eventEnd = json['eventEnd'];
    location = json['location'];
    eventVenue = json['eventVenue'];
    markEventComplete = json['markEventComplete'];
    venue = json["venue"];
    poNumber = json["poNumber"];
    venueAddressLine1 = json["venueAddressLine1"];
    venueAddressLine2 = json["venueAddressLine2"];
    estimateGeneratedAt = json["estimateGeneratedAt"];
    eventEditedByClient = json["eventEditedByClient"];

    venueCity = json["venueCity"];
    venueState = json["venueState"];
    venueZipCode = json["venueZipCode"];
    if (json['sessionsEstimate'] != null) {
      sessionsEstimate = <SessionEstimate>[];
      json['sessionsEstimate'].forEach((v) {
        sessionsEstimate!.add(SessionEstimate.fromJson(v));
      });
    }

    eventRateList = json['eventRateList'] != null
        ? EventRateList.fromJson(json['eventRateList'])
        : null;

    invoiceGeneratedAt = json["invoiceGeneratedAt"];
    secUserId = json["secUserId"] == null
        ? []
        : List<String>.from(json["secUserId"]!.map((x) => x));

    terms = json['terms'] != null
        ? Terms.fromJson(json['terms'],
            venueState.toString().toLowerCase().contains("california"))
        : null;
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
    eventTimeZone = json['eventTimeZone'];
    extraContactEmails = (json['extraContactEmails'] as List<dynamic>?)
        ?.map((e) => ExtraContactEmail.fromJson(e as Map<String, dynamic>))
        .toList();
    chatId = json['chatId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data["secUserId"] =
        secUserId == null ? [] : List<dynamic>.from(secUserId!.map((x) => x));

    data['eventName'] = eventName;
    data['eventStart'] = eventStart;
    data['eventEnd'] = eventEnd;
    data['eventVenue'] = eventVenue;
    data["venue"] = venue;
    data["markEventComplete"] = markEventComplete;
    data["poNumber"] = poNumber;
    data["venueAddressLine1"] = venueAddressLine1;
    data["venueAddressLine2"] = venueAddressLine2;
    data["venueCity"] = venueCity;
    data["venueState"] = venueState;
    data["estimateGeneratedAt"] = estimateGeneratedAt;
    data["invoiceGeneratedAt"] = invoiceGeneratedAt;
    data["venueZipCode"] = venueZipCode;
    data['location'] = location;
    data['eventEditedByClient'] = eventEditedByClient;
    if (sessionsEstimate != null) {
      data['sessionsEstimate'] =
          sessionsEstimate!.map((v) => v.toJson()).toList();
    }
    if (eventRateList != null) {
      data['eventRateList'] = eventRateList!.toJson();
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
    data['eventTimeZone'] = eventTimeZone;
    data['extraContactEmails'] =
        extraContactEmails?.map((e) => e.toJson()).toList();
    data['chatId'] = chatId;

    return data;
  }
}

class EventRateList {
  RateListClientId? rateListClientId;
  RateListId? rateListId;
  String? tierRate;

  EventRateList({
    this.rateListClientId,
    this.rateListId,
    this.tierRate,
  });

  EventRateList.fromJson(Map<String, dynamic> json) {
    rateListClientId = json['rateListClientId'] != null
        ? RateListClientId.fromJson(json['rateListClientId'])
        : null;
    rateListId = json['rateListId'] != null
        ? RateListId.fromJson(json['rateListId'])
        : null;
    tierRate = json['tierRate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (rateListClientId != null) {
      data['rateListClientId'] = rateListClientId!.toJson();
    }
    if (rateListId != null) {
      data['rateListId'] = rateListId!.toJson();
    }
    data['tierRate'] = tierRate;
    return data;
  }
}

class RateListClientId {
  String? id;
  String? firstName;
  String? lastName;
  String? companyName;

  RateListClientId({
    this.id,
    this.firstName,
    this.lastName,
    this.companyName,
  });

  RateListClientId.fromJson(Map<String, dynamic> json) {
    id = json['_id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    companyName = json['companyName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['companyName'] = companyName;
    return data;
  }
}

class RateListId {
  String? id;
  String? cityId;

  RateListId({
    this.id,
    this.cityId,
  });

  RateListId.fromJson(Map<String, dynamic> json) {
    id = json['_id'];
    cityId = json['cityId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    data['cityId'] = cityId;
    return data;
  }
}

class ExtraContactEmail {
  String? name;
  String? email;
  String? id;

  ExtraContactEmail({this.name, this.email, this.id});

  factory ExtraContactEmail.fromJson(Map<String, dynamic> json) {
    return ExtraContactEmail(
      name: json['name'] as String?,
      email: json['email'] as String?,
      id: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      '_id': id,
    };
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

  TermsUpdatedBy? termsUpdatedBy;
  bool? clientHalfDayInc;
  bool? clientHourlyRate;
  bool? contractorHalfDayInc;
  bool? contractorHourlyRate;
  String? termsUpdatedOn;
  bool? californiaContractorPO_SOW;

  // Terms({this.halfDayHours, this.fullDayHours, this.overTimeHours, this.termsUpdatedBy, this.clientHalfDayInc, this.clientHourlyRate, this.contractorHalfDayInc, this.contractorHourlyRate, this.termsUpdatedOn, this.californiaContractorPO_SOW});

  bool? termsForClient;
  bool? termsForContractor;

  Terms({
    this.halfDayHours,
    this.fullDayHours,
    this.overTimeHours,
    this.contractorHourlyRate,
    this.clientHourlyRate,
    this.clientHalfDayInc,
    this.contractorHalfDayInc,
    this.termsForClient,
    this.termsForContractor,
    this.californiaContractorPO_SOW,
  });

  Terms.fromJson(Map<String, dynamic> json, bool isFromCalifornia) {
    halfDayHours = json['halfDayHours'] ?? (isFromCalifornia ? 5 : 5);
    fullDayHours = json['fullDayHours'] ?? (isFromCalifornia ? 8 : 10);
    overTimeHours = json['overTimeHours'] ?? (isFromCalifornia ? 4 : 2);

    termsUpdatedBy = json['termsUpdatedBy'] != null
        ? TermsUpdatedBy.fromJson(json['termsUpdatedBy'])
        : null;
    clientHalfDayInc = json['clientHalfDayInc'] ?? false;
    clientHourlyRate = json['clientHourlyRate'] ?? false;
    contractorHalfDayInc = json['contractorHalfDayInc'] ?? false;
    contractorHourlyRate = json['contractorHourlyRate'] ?? false;
    termsUpdatedOn = json['termsUpdatedOn'] ?? '';
    termsForClient = json['termsForClient'] ?? false;
    termsForContractor = json['termsForContractor'] ?? false;

    californiaContractorPO_SOW = json['californiaContractorPO_SOW'] ?? false;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['halfDayHours'] = halfDayHours;
    data['fullDayHours'] = fullDayHours;
    data['overTimeHours'] = overTimeHours;
    data['termsUpdatedBy'] = termsUpdatedBy?.toJson();
    data['clientHalfDayInc'] = clientHalfDayInc;
    data['clientHourlyRate'] = clientHourlyRate;
    data['contractorHalfDayInc'] = contractorHalfDayInc;
    data['contractorHourlyRate'] = contractorHourlyRate;
    data['termsUpdatedOn'] = termsUpdatedOn;
    data['termsForClient'] = termsForClient;
    data['termsForContractor'] = termsForContractor;
    data['californiaContractorPO_SOW'] = californiaContractorPO_SOW;
    return data;
  }
}

class TermsUpdatedBy {
  String? userId;
  String? name;
  String? userRole;

  TermsUpdatedBy({
    this.userId,
    this.name,
    this.userRole,
  });

  factory TermsUpdatedBy.fromJson(Map<String, dynamic> json) {
    return TermsUpdatedBy(
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      userRole: json['userRole'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'userRole': userRole,
    };
  }
}

class Tax {
  String? taxName;
  int? taxValue;

  Tax({this.taxName, this.taxValue});

  Tax.fromJson(Map<String, dynamic> json) {
    taxName = json['taxName'];
    taxValue = json['taxValue'] ?? 0;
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
  String? userRole;

  CoordinatorData(
      {this.sId, this.fullName, this.email, this.mobile, this.userRole});

  CoordinatorData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    fullName = json['fullName'];
    email = json['email'];
    mobile = json['mobile'];
    userRole = json['userRole'];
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
  ClientDetails? clientDetails;
  bool? isClientSelectedFromDropdown;
  bool? isSameAddress;

  ContactInformationData({
    this.sId,
    this.firstName,
    this.lastName,
    this.mobile,
    this.email,
    this.company,
    this.clientDetails,
    this.isClientSelectedFromDropdown,
    this.isSameAddress,
  });

  ContactInformationData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    mobile = json['mobile'];
    email = json['email'];
    company = json['company'];
    clientDetails = json['clientDetails'] != null
        ? ClientDetails.fromJson(json['clientDetails'])
        : null;
    isClientSelectedFromDropdown = json['isClientSelectedFromDropdown'];
    isSameAddress = json['isSameAddress'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['mobile'] = mobile;
    data['email'] = email;
    data['company'] = company;
    if (clientDetails != null) {
      data['clientDetails'] = clientDetails!.toJson();
    }
    data['isClientSelectedFromDropdown'] = isClientSelectedFromDropdown;
    data['isSameAddress'] = isSameAddress;
    return data;
  }
}

class SessionData {
  String? sId;
  String? sessionName;
  String? sessionStart;
  String? sessionEnd;
  String? sessionContactPoint;
  String? mobile;
  String? meetingLocation;
  bool? isDeleted;
  int? positionsCount;
  int? shiftCount;
  bool? sameLocAsEvent;
  String? venue;
  String? venueAddressLine1;
  String? venueAddressLine2;
  String? venueCity;
  String? poNumber;

  String? venueState;
  String? venueZipCode;

  SessionData({
    this.sId,
    this.sessionName,
    this.sessionStart,
    this.sessionEnd,
    this.sessionContactPoint,
    this.mobile,
    this.meetingLocation,
    this.isDeleted,
    this.positionsCount,
    this.shiftCount,
    this.venue,
    this.venueAddressLine1,
    this.venueAddressLine2,
    this.poNumber,
    this.venueCity,
    this.venueState,
    this.venueZipCode,
    this.sameLocAsEvent,
  });

  SessionData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    sessionName = json['sessionName'];
    sessionStart = json['sessionStart'];
    sessionEnd = json['sessionEnd'];
    sessionContactPoint = json['sessionContactPoint'];
    mobile = json['mobile'];
    venue = json["sessionVenue"];
    meetingLocation = json['meetingLocation'] ?? '';
    venueAddressLine1 = json["sessionVenueAddressLine1"];
    venueAddressLine2 = json["sessionVenueAddressLine2"];
    venueCity = json["sessionVenueCity"];
    venueState = json["sessionVenueState"];
    poNumber = json["poNumber"];
    venueZipCode = json["sessionVenueZipCode"];
    sameLocAsEvent = json["sameLocAsEvent"];
    isDeleted = json['isDeleted'];
    positionsCount = json['positionsCount'] ?? json['positionCount'] ?? 0;
    shiftCount = json['shiftCount'] ?? 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['sessionName'] = sessionName;
    data['sessionStart'] = sessionStart;
    data['sessionEnd'] = sessionEnd;
    data['sessionContactPoint'] = sessionContactPoint;
    data['mobile'] = mobile;
    data['meetingLocation'] = meetingLocation;
    data['isDeleted'] = isDeleted;
    data['positionsCount'] = positionsCount;
    data["venue"] = venue;
    data["venueAddressLine1"] = venueAddressLine1;
    data["venueAddressLine2"] = venueAddressLine2;
    data["poNumber"] = poNumber;
    data["venueCity"] = venueCity;
    data["venueState"] = venueState;
    data["venueZipCode"] = venueZipCode;
    data["sameLocAsEvent"] = sameLocAsEvent;
    data['shiftCount'] = shiftCount;

    return data;
  }
}

class Client {
  String? id;
  String? firstName;
  String? lastName;
  String? email;
  String? mobile;
  String? companyName;
  bool? isApproved;
  BusinessProfile? businessProfileId;

  Client({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.mobile,
    this.isApproved,
    this.companyName,
    this.businessProfileId,
  });

  Client.fromJson(Map<String, dynamic> json) {
    id = json['_id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    email = json['email'];
    mobile = json['mobile'];
    isApproved = json['isApproved'];
    companyName = json['companyName'];
    businessProfileId = json['businessProfileId'] != null
        ? BusinessProfile.fromJson(json['businessProfileId'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['email'] = email;
    data['mobile'] = mobile;
    data['isApproved'] = isApproved;
    data['companyName'] = companyName;
    if (businessProfileId != null) {
      data['businessProfileId'] = businessProfileId!.toJson();
    }
    return data;
  }
}

class ReimbursementsDeductions {
  String? id;
  List<ReimbursementDeductionItem>? reimbursementsDeductions;

  ReimbursementsDeductions({this.id, this.reimbursementsDeductions});

  ReimbursementsDeductions.fromJson(Map<String, dynamic> json) {
    id = json['_id'];
    reimbursementsDeductions = json['reimbursementsDeductions'] != null
        ? (json['reimbursementsDeductions'] as List)
            .map((i) => ReimbursementDeductionItem.fromJson(i))
            .toList()
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    if (reimbursementsDeductions != null) {
      data['reimbursementsDeductions'] =
          reimbursementsDeductions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ReimbursementDeductionItem {
  String? reImbursementStatus;
  String? reImbursementType;
  String? expanseDate;
  int? claimAmount;
  int? approvedAmount;
  String? notes;
  List<ParkingImage>? parkingImage;
  String? gearDescription;
  String? explanation;
  String? reImbursementCategoryType;
  bool? reImburseAddInClientInvoice;
  ReimbursementApprovedBy? reImbursementApprovedBy;
  String? positionId;
  String? reImbursementApprovedOn;
  String? type;
  bool? deductionFromClientInvoice;
  bool? isReimbursementAttachedToPosition;
  bool? isClientsReimbursement;
  bool? isDeleted;
  String? id;
  String? nonTaxableCategoryType;
  String? nonTaxableDate;
  int? nonTaxableAmount;
  String? nonTaxableNotes;

  ReimbursementDeductionItem({
    this.reImbursementStatus,
    this.reImbursementType,
    this.expanseDate,
    this.claimAmount,
    this.approvedAmount,
    this.notes,
    this.parkingImage,
    this.gearDescription,
    this.explanation,
    this.reImbursementCategoryType,
    this.reImburseAddInClientInvoice,
    this.reImbursementApprovedBy,
    this.positionId,
    this.reImbursementApprovedOn,
    this.type,
    this.deductionFromClientInvoice,
    this.isReimbursementAttachedToPosition,
    this.isClientsReimbursement,
    this.isDeleted,
    this.id,
    this.nonTaxableCategoryType,
    this.nonTaxableDate,
    this.nonTaxableAmount,
    this.nonTaxableNotes,
  });

  ReimbursementDeductionItem.fromJson(Map<String, dynamic> json) {
    reImbursementStatus = json['reImbursementStatus'];
    reImbursementType = json['reImbursementType'];
    expanseDate = json['expanseDate'];
    claimAmount = json['claimAmount'];
    approvedAmount = json['approvedAmount'];
    notes = json['notes'];
    parkingImage = json['parkingImage'] != null
        ? (json['parkingImage'] as List)
            .map((i) => ParkingImage.fromJson(i))
            .toList()
        : null;
    gearDescription = json['gearDescription'];
    explanation = json['explanation'];
    reImbursementCategoryType = json['reImbursementCategoryType'];
    reImburseAddInClientInvoice = json['reImburseAddInClientInvoice'];
    reImbursementApprovedBy = json['reImbursementApprovedBy'] != null
        ? ReimbursementApprovedBy.fromJson(json['reImbursementApprovedBy'])
        : null;
    positionId = json['positionId'];
    reImbursementApprovedOn = json['reImbursementApprovedOn'];
    type = json['type'];
    deductionFromClientInvoice = json['deductionFromClientInvoice'];
    isReimbursementAttachedToPosition =
        json['isReimbursementAttachedToPosition'];
    isClientsReimbursement = json['isClientsReimbursement'];
    isDeleted = json['isDeleted'];
    id = json['_id'];
    nonTaxableCategoryType = json['nonTaxableCategoryType'];
    nonTaxableDate = json['nonTaxableDate'];
    nonTaxableAmount = json['nonTaxableAmount'];
    nonTaxableNotes = json['nonTaxableNotes'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['reImbursementStatus'] = reImbursementStatus;
    data['reImbursementType'] = reImbursementType;
    data['expanseDate'] = expanseDate;
    data['claimAmount'] = claimAmount;
    data['approvedAmount'] = approvedAmount;
    data['notes'] = notes;
    data['parkingImage'] = parkingImage?.map((v) => v.toJson()).toList();
    data['gearDescription'] = gearDescription;
    data['explanation'] = explanation;
    data['reImbursementCategoryType'] = reImbursementCategoryType;
    data['reImburseAddInClientInvoice'] = reImburseAddInClientInvoice;
    if (reImbursementApprovedBy != null) {
      data['reImbursementApprovedBy'] = reImbursementApprovedBy!.toJson();
    }
    data['positionId'] = positionId;
    data['reImbursementApprovedOn'] = reImbursementApprovedOn;
    data['type'] = type;
    data['deductionFromClientInvoice'] = deductionFromClientInvoice;
    data['isReimbursementAttachedToPosition'] =
        isReimbursementAttachedToPosition;
    data['isClientsReimbursement'] = isClientsReimbursement;
    data['isDeleted'] = isDeleted;
    data['_id'] = id;
    data['nonTaxableCategoryType'] = nonTaxableCategoryType;
    data['nonTaxableDate'] = nonTaxableDate;
    data['nonTaxableAmount'] = nonTaxableAmount;
    data['nonTaxableNotes'] = nonTaxableNotes;
    return data;
  }
}

class ReimbursementApprovedBy {
  String? userId;

  ReimbursementApprovedBy({this.userId});

  ReimbursementApprovedBy.fromJson(Map<String, dynamic> json) {
    userId = json['userId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['userId'] = userId;
    return data;
  }
}

class ParkingImage {
  String? url;
  String? key;
  String? fileName;
  String? id;

  ParkingImage({this.url, this.key, this.fileName, this.id});

  ParkingImage.fromJson(Map<String, dynamic> json) {
    url = json['url'];
    key = json['key'];
    fileName = json['fileName'];
    id = json['_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['url'] = url;
    data['key'] = key;
    data['fileName'] = fileName;
    data['_id'] = id;
    return data;
  }
}
