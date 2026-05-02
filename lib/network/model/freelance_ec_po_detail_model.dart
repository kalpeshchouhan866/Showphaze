// freelance_ec_po_detail_model.dart

class FreelanceEcPoDetailModel {
  int? status;
  String? message;
  bool? success;
  EventData? eventData;
  List<FreelanceEcPosition>? freelancers;
  int? currentPage;
  int? limit;
  int? total;
  int? totalPages;

  FreelanceEcPoDetailModel({
    this.status,
    this.message,
    this.success,
    this.eventData,
    this.freelancers,
    this.currentPage,
    this.limit,
    this.total,
    this.totalPages,
  });

  factory FreelanceEcPoDetailModel.fromJson(Map<String, dynamic> json) {
    return FreelanceEcPoDetailModel(
      status: json['status'],
      message: json['message'],
      success: json['success'],
      eventData: json['eventData'] != null
          ? EventData.fromJson(json['eventData'])
          : null,
      freelancers: json['freelancers'] != null
          ? (json['freelancers'] as List)
              .map((e) => FreelanceEcPosition.fromJson(e))
              .toList()
          : null,
      currentPage: json['currentPage'],
      limit: json['limit'],
      total: json['total'],
      totalPages: json['totalPages'],
    );
  }
}

class EventData {
  String? eventName;
  String? eventStart;
  String? eventEnd;
  String? venue;
  String? venueAddressLine1;
  String? venueAddressLine2;
  String? venueCity;
  String? venueState;
  String? venueZipCode;
  String? companyName;
  List<dynamic>? assignedCoordinatorNames;
  List<FreelanceECData>? freelanceECData;
  FreelanceEcUser? freelanceEcUser;

  EventData({
    this.eventName,
    this.eventStart,
    this.eventEnd,
    this.venue,
    this.venueAddressLine1,
    this.venueAddressLine2,
    this.venueCity,
    this.venueState,
    this.venueZipCode,
    this.companyName,
    this.assignedCoordinatorNames,
    this.freelanceECData,
    this.freelanceEcUser,
  });

  factory EventData.fromJson(Map<String, dynamic> json) {
    return EventData(
      eventName: json['eventName'],
      eventStart: json['eventStart'],
      eventEnd: json['eventEnd'],
      venue: json['venue'],
      venueAddressLine1: json['venueAddressLine1'],
      venueAddressLine2: json['venueAddressLine2'],
      venueCity: json['venueCity'],
      venueState: json['venueState'],
      venueZipCode: json['venueZipCode'],
      companyName: json['companyName'],
      assignedCoordinatorNames: json['assignedCoordinatorNames'],
      freelanceECData: json['freelanceECData'] != null
          ? (json['freelanceECData'] as List)
              .map((e) => FreelanceECData.fromJson(e))
              .toList()
          : null,
      freelanceEcUser: json['freelanceEcUser'] != null
          ? FreelanceEcUser.fromJson(json['freelanceEcUser'])
          : null,
    );
  }
}

class FreelanceECData {
  String? userId;
  num? extraCompensation;
  num? totalAmount;
  String? id;

  FreelanceECData({
    this.userId,
    this.extraCompensation,
    this.totalAmount,
    this.id,
  });

  factory FreelanceECData.fromJson(Map<String, dynamic> json) {
    return FreelanceECData(
      userId: json['userId'],
      extraCompensation: json['extraCompensation'],
      totalAmount: json['totalAmount'],
      id: json['_id'],
    );
  }
}

class FreelanceEcUser {
  String? id;
  String? fullName;
  String? email;
  String? mobile;

  FreelanceEcUser({
    this.id,
    this.fullName,
    this.email,
    this.mobile,
  });

  factory FreelanceEcUser.fromJson(Map<String, dynamic> json) {
    return FreelanceEcUser(
      id: json['_id'],
      fullName: json['fullName'],
      email: json['email'],
      mobile: json['mobile'],
    );
  }
}

class FreelanceEcPosition {
  String? id;
  String? sessionId;
  String? sessionName;
  String? positionName;
  num? positionOrder;
  String? startDate;
  String? timeIn;
  String? timeOut;
  num? freelanceEcRate;
  String? freelanceEcPOStatus;
  ContractorDetails? contractorDetails;
  String? venue;
  String? venueCity;
  String? venueState;
  num? numberOfHours;
  bool? isFreelanceEcPOGenerated;
  bool? isFreelanceEcPoRejected;
  bool? isFreelanceEcPoAccepted;
  bool? isFreelanceEcPORegenerated;
  bool? isFreelanceEcPoAutoAccepted;

  FreelanceEcPosition({
    this.id,
    this.sessionId,
    this.sessionName,
    this.positionName,
    this.positionOrder,
    this.startDate,
    this.timeIn,
    this.timeOut,
    this.freelanceEcRate,
    this.freelanceEcPOStatus,
    this.contractorDetails,
    this.venue,
    this.venueCity,
    this.venueState,
    this.numberOfHours,
    this.isFreelanceEcPOGenerated,
    this.isFreelanceEcPoRejected,
    this.isFreelanceEcPoAccepted,
    this.isFreelanceEcPORegenerated,
    this.isFreelanceEcPoAutoAccepted,
  });

  factory FreelanceEcPosition.fromJson(Map<String, dynamic> json) {
    return FreelanceEcPosition(
      id: json['_id'],
      sessionId: json['sessionId'],
      sessionName: json['sessionName'],
      positionName: json['positionName'],
      positionOrder: json['positionOrder'],
      startDate: json['startDate'],
      timeIn: json['timeIn'],
      timeOut: json['timeOut'],
      freelanceEcRate: json['freelanceEcRate'],
      freelanceEcPOStatus: json['freelanceEcPOStatus'],
      contractorDetails: json['contractorDetails'] != null
          ? ContractorDetails.fromJson(json['contractorDetails'])
          : null,
      venue: json['venue'],
      venueCity: json['venueCity'],
      venueState: json['venueState'],
      numberOfHours: json['numberOfHours'],
      isFreelanceEcPOGenerated: json['isFreelanceEcPOGenerated'],
      isFreelanceEcPoRejected: json['isFreelanceEcPoRejected'],
      isFreelanceEcPoAccepted: json['isFreelanceEcPoAccepted'],
      isFreelanceEcPORegenerated: json['isFreelanceEcPORegenerated'],
      isFreelanceEcPoAutoAccepted: json['isFreelanceEcPoAutoAccepted'],
    );
  }
}

class ContractorDetails {
  String? id;
  String? contractorName;
  String? email;
  String? mobile;
  bool? isApproved;
  String? preferredName;
  bool? isGustoApproved;
  String? gustoApprovedOn;
  String? contractorType;
  String? workBookId;
  bool? isPersonalInformationAdded;
  bool? isRoleInformationAdded;
  bool? isAgreementAccepted;
  bool? smsPermissionStatus;
  bool? smsConsentStatusBySms;

  ContractorDetails({
    this.id,
    this.contractorName,
    this.email,
    this.mobile,
    this.isApproved,
    this.preferredName,
    this.isGustoApproved,
    this.gustoApprovedOn,
    this.contractorType,
    this.workBookId,
    this.isPersonalInformationAdded,
    this.isRoleInformationAdded,
    this.isAgreementAccepted,
    this.smsPermissionStatus,
    this.smsConsentStatusBySms,
  });

  factory ContractorDetails.fromJson(Map<String, dynamic> json) {
    return ContractorDetails(
      id: json['id'],
      contractorName: json['contractorName'],
      email: json['email'],
      mobile: json['mobile'],
      isApproved: json['isApproved'],
      preferredName: json['preferredName'],
      isGustoApproved: json['isGustoApproved'],
      gustoApprovedOn: json['gustoApprovedOn'],
      contractorType: json['contractorType'],
      workBookId: json['workBookId'],
      isPersonalInformationAdded: json['isPersonalInformationAdded'],
      isRoleInformationAdded: json['isRoleInformationAdded'],
      isAgreementAccepted: json['isAgreementAccepted'],
      smsPermissionStatus: json['smsPermissionStatus'],
      smsConsentStatusBySms: json['smsConsentStatusBySms'],
    );
  }
}
