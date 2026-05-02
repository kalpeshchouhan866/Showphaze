import 'package:showphaze/network/model/admin_model/admin_user.dart';

class AdminSavedDraftModel {
  List<SavedDraftModel>? savedDraft;
  int? currentPage;
  int? totalPages;
  int? totalEvents;

  AdminSavedDraftModel(
      {this.savedDraft, this.currentPage, this.totalPages, this.totalEvents});

  AdminSavedDraftModel.fromJson(Map<String, dynamic> json) {
    if (json['events'] != null) {
      savedDraft = <SavedDraftModel>[];
      json['events'].forEach((v) {
        savedDraft!.add(SavedDraftModel.fromJson(v));
      });
    }
    currentPage = json['currentPage'];
    totalPages = json['totalPages'];
    totalEvents = json['totalEvents'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (savedDraft != null) {
      data['events'] = savedDraft!.map((v) => v.toJson()).toList();
    }
    data['currentPage'] = currentPage;
    data['totalPages'] = totalPages;
    data['totalEvents'] = totalEvents;
    return data;
  }
}

class SavedDraftModel {
  String? id;
  UserId? userId;
  ContactInformationId? contactInformationId;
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
  Location? location;
  EventCreatedBy? eventCreatedBy;
  String? createdAt;
  String? updatedAt;
  int? v;

  SavedDraftModel({
    this.id,
    this.userId,
    this.contactInformationId,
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
    this.location,
    this.eventCreatedBy,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory SavedDraftModel.fromJson(Map<String, dynamic> json) {
    return SavedDraftModel(
      id: json['_id'] as String?,
      userId: json['userId'] is String
          ? UserId.fromString(
              json['userId']) // Assuming UserId has a fromString constructor
          : (json['userId'] is Map<String, dynamic>
              ? UserId.fromJson(json['userId'])
              : null),
      contactInformationId: json['contactInformationId'] is String
          ? ContactInformationId.fromString(
              json['contactInformationId']) // Assuming a fromString constructor
          : (json['contactInformationId'] is Map<String, dynamic>
              ? ContactInformationId.fromJson(json['contactInformationId'])
              : null),
      eventName: json['eventName'] as String?,
      eventStart: json['eventStart'] as String?,
      eventEnd: json['eventEnd'] as String?,
      venue: json['venue'] as String?,
      poNumber: json['poNumber'] as String?,
      venueAddressLine1: json['venueAddressLine1'] as String?,
      venueAddressLine2: json['venueAddressLine2'] as String?,
      venueCity: json['venueCity'] as String?,
      venueState: json['venueState'] as String?,
      venueZipCode: json['venueZipCode'] as String?,
      approved: json['approved'] as bool?,
      isRejected: json['isRejected'] as bool?,
      clientApproved: json['clientApproved'] as bool?,
      submitted: json['submitted'] as bool?,
      isDeleted: json['isDeleted'] as bool?,
      isEstimateGenerated: json['isEstimateGenerated'] as bool?,
      isEventEditedAfterEstimate: json['isEventEditedAfterEstimate'] as bool?,
      newEstimateRequestValue: json['newEstimateRequestValue'] as int?,
      isNewEstimateRequest: json['isNewEstimateRequest'] as bool?,
      showContractorInitials: json['showContractorInitials'] as bool?,
      markEventComplete: json['markEventComplete'] as bool?,
      eventTimezone: json['eventTimezone'] as String?,
      jobNumber: json['jobNumber'] as int?,
      location:
          json['location'] != null ? Location.fromJson(json['location']) : null,
      eventCreatedBy: json['eventCreatedBy'] is String
          ? EventCreatedBy.fromString(
              json['eventCreatedBy']) // Assuming a fromString constructor
          : (json['eventCreatedBy'] is Map<String, dynamic>
              ? EventCreatedBy.fromJson(json['eventCreatedBy'])
              : null),
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      v: json['__v'] as int?,
    );
  }

  // Define the toJson method
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    if (userId != null) {
      data['userId'] = userId!.toJson();
    }
    if (contactInformationId != null) {
      data['contactInformationId'] = contactInformationId!.toJson();
    }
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
    if (location != null) {
      data['location'] = location!.toJson();
    }
    if (eventCreatedBy != null) {
      data['eventCreatedBy'] = eventCreatedBy!.toJson();
    }
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = v;
    return data;
  }
}

class UserId {
  String? id;
  String? firstName;
  String? lastName;
  String? email;
  String? mobile;
  List<String>? citiesAbleToWork;
  String? companyName;
  String? userRole;
  bool? isActive;
  bool? isDeleted;
  String? createdBy;
  bool? isTwoFactorAuthentication;
  String? createdAt;
  String? updatedAt;

  UserId({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.mobile,
    this.citiesAbleToWork,
    this.companyName,
    this.userRole,
    this.isActive,
    this.isDeleted,
    this.createdBy,
    this.isTwoFactorAuthentication,
    this.createdAt,
    this.updatedAt,
  });

  factory UserId.fromJson(Map<String, dynamic> json) {
    return UserId(
      id: json['_id'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      email: json['email'] as String?,
      mobile: json['mobile'] as String?,
      citiesAbleToWork: json['citiesAbleToWork'] != null
          ? List<String>.from(json['citiesAbleToWork'])
          : null,
      companyName: json['companyName'] as String?,
      userRole: json['userRole'] as String?,
      isActive: json['isActive'] as bool?,
      isDeleted: json['isDeleted'] as bool?,
      createdBy: json['createdBy'] as String?,
      isTwoFactorAuthentication: json['isTwoFactorAuthentication'] as bool?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }
  factory UserId.fromString(String id) {
    return UserId(id: id);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['email'] = email;
    data['mobile'] = mobile;
    if (citiesAbleToWork != null) {
      data['citiesAbleToWork'] = citiesAbleToWork;
    }
    data['companyName'] = companyName;
    data['userRole'] = userRole;
    data['isActive'] = isActive;
    data['isDeleted'] = isDeleted;
    data['createdBy'] = createdBy;
    data['isTwoFactorAuthentication'] = isTwoFactorAuthentication;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}

class ContactInformationId {
  String? id;
  String? firstName;
  String? lastName;
  String? mobile;
  String? email;
  String? company;
  bool? isDeleted;
  bool? isClientSelectedFromDropdown;
  bool? isSameAddress;
  ClientDetails? clientDetails;
  String? createdAt;
  String? updatedAt;
  int? v;
  String? eventId;

  ContactInformationId({
    this.id,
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
    this.v,
    this.eventId,
  });

  factory ContactInformationId.fromJson(Map<String, dynamic> json) {
    return ContactInformationId(
      id: json['_id'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      mobile: json['mobile'] as String?,
      email: json['email'] as String?,
      company: json['company'] as String?,
      isDeleted: json['isDeleted'] as bool?,
      isClientSelectedFromDropdown:
          json['isClientSelectedFromDropdown'] as bool?,
      isSameAddress: json['isSameAddress'] as bool?,
      clientDetails: json['clientDetails'] != null
          ? ClientDetails.fromJson(json['clientDetails'])
          : null,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      v: json['__v'] as int?,
      eventId: json['eventId'] as String?,
    );
  }
  factory ContactInformationId.fromString(String id) {
    return ContactInformationId(id: id);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['mobile'] = mobile;
    data['email'] = email;
    data['company'] = company;
    data['isDeleted'] = isDeleted;
    data['isClientSelectedFromDropdown'] = isClientSelectedFromDropdown;
    data['isSameAddress'] = isSameAddress;
    if (clientDetails != null) {
      data['clientDetails'] = clientDetails!.toJson();
    }
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = v;
    data['eventId'] = eventId;
    return data;
  }
}

class Location {
  String? latitude;
  String? longitude;

  Location({this.latitude, this.longitude});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      latitude: json['latitude'] as String?,
      longitude: json['longitude'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    return data;
  }
}

class EventCreatedBy {
  String? id;
  String? fullName;
  String? companyName;

  EventCreatedBy({this.id, this.fullName, this.companyName});

  factory EventCreatedBy.fromJson(Map<String, dynamic> json) {
    String? fullName;

    // Check if fullName exists, otherwise concatenate firstName and lastName
    if (json['fullName'] != null) {
      fullName = json['fullName'] as String?;
    } else {
      String? firstName = json['firstName'] as String?;
      String? lastName = json['lastName'] as String?;
      fullName = [firstName, lastName].where((name) => name != null).join(' ');
    }

    return EventCreatedBy(
        id: json['_id'] as String?,
        fullName: fullName,
        companyName: json['companyName']);
  }
  factory EventCreatedBy.fromString(String id) {
    return EventCreatedBy(id: id);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    data['fullName'] = fullName;
    data['companyName'] = companyName;
    return data;
  }
}
