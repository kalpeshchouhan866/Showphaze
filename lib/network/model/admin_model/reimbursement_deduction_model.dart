// Models

class CategoryModel {
  final String id;
  final String name;

  CategoryModel({required this.id, required this.name});
}

class ReimbursementDeductionResponse {
  final bool success;
  final String message;
  final EventDetails? eventDetails;
  final List<ContractorDetails> allContractorsDetails;
  final List<ReimbursementModel> reimbursements;
  final List<DeductionModel> deductions;
  final List<dynamic> nonTaxableCharges;
  final TotalCounts totalCounts;

  ReimbursementDeductionResponse({
    required this.success,
    required this.message,
    this.eventDetails,
    required this.allContractorsDetails,
    required this.reimbursements,
    required this.deductions,
    required this.nonTaxableCharges,
    required this.totalCounts,
  });

  factory ReimbursementDeductionResponse.fromJson(Map<String, dynamic> json) {
    return ReimbursementDeductionResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      eventDetails: json['eventDetails'] != null
          ? EventDetails.fromJson(json['eventDetails'])
          : null,
      allContractorsDetails: (json['allContractorsDetails'] as List?)
              ?.map((e) => ContractorDetails.fromJson(e))
              .toList() ??
          [],
      reimbursements: (json['reimbursements'] as List?)
              ?.map((e) => ReimbursementModel.fromJson(e))
              .toList() ??
          [],
      deductions: (json['deductions'] as List?)
              ?.map((e) => DeductionModel.fromJson(e))
              .toList() ??
          [],
      nonTaxableCharges: json['nonTaxableCharges'] ?? [],
      totalCounts: TotalCounts.fromJson(json['totalCounts'] ?? {}),
    );
  }
}

class EventDetails {
  final String id;
  final String eventName;

  EventDetails({required this.id, required this.eventName});

  factory EventDetails.fromJson(Map<String, dynamic> json) {
    return EventDetails(
      id: json['_id'] ?? '',
      eventName: json['eventName'] ?? '',
    );
  }
}

class ContractorDetails {
  final String id;
  final String name;
  final String email;
  final String? profileId;
  final bool? isPersonalInformationAdded;
  final String? workBookId;
  final bool? smsPermissionStatus;
  final bool? smsConsentStatusBySms;
  final bool? isAgreementAccepted;
  final bool? isRoleInformationAdded;
  final String? contractorType;

  ContractorDetails({
    required this.id,
    required this.name,
    required this.email,
    this.profileId,
    this.isPersonalInformationAdded,
    this.workBookId,
    this.smsPermissionStatus,
    this.smsConsentStatusBySms,
    this.isAgreementAccepted,
    this.isRoleInformationAdded,
    this.contractorType,
  });

  factory ContractorDetails.fromJson(Map<String, dynamic> json) {
    return ContractorDetails(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      profileId: json['profileId'],
      isPersonalInformationAdded: json['isPersonalInformationAdded'],
      workBookId: json['workBookId'],
      smsPermissionStatus: json['smsPermissionStatus'],
      smsConsentStatusBySms: json['smsConsentStatusBySms'],
      isAgreementAccepted: json['isAgreementAccepted'],
      isRoleInformationAdded: json['isRoleInformationAdded'],
      contractorType: json['contractorType'],
    );
  }
}

class ReimbursementModel {
  final String id;
  final String reImbursementStatus;
  final String reImbursementType;
  final String expanseDate;
  final double claimAmount;
  final double approvedAmount;
  final String notes;
  final List<ParkingImage> parkingImage;
  final String gearDescription;
  final String explanation;
  final String reImbursementCategoryType;
  final bool reImburseAddInClientInvoice;
  final ReimbursementApprovedBy? reImbursementApprovedBy;
  final String? reImbursementApprovedOn;
  final bool deductionFromClientInvoice;
  final String type;
  final bool isReimbursementAttachedToPosition;
  final String contractorId;
  final String? positionId;
  final String? positionName;
  final String? positionStartDate;
  final num? positionOrder;

  ReimbursementModel({
    required this.id,
    required this.reImbursementStatus,
    required this.reImbursementType,
    required this.expanseDate,
    required this.claimAmount,
    required this.approvedAmount,
    required this.notes,
    required this.parkingImage,
    required this.gearDescription,
    required this.explanation,
    required this.reImbursementCategoryType,
    required this.reImburseAddInClientInvoice,
    this.reImbursementApprovedBy,
    this.reImbursementApprovedOn,
    required this.deductionFromClientInvoice,
    required this.type,
    required this.isReimbursementAttachedToPosition,
    required this.contractorId,
    this.positionId,
    this.positionName,
    this.positionStartDate,
    this.positionOrder,
  });

  factory ReimbursementModel.fromJson(Map<String, dynamic> json) {
    return ReimbursementModel(
      id: json['_id'] ?? '',
      reImbursementStatus: json['reImbursementStatus'] ?? '',
      reImbursementType: json['reImbursementType'] ?? '',
      expanseDate: json['expanseDate'] ?? '',
      claimAmount: (json['claimAmount'] ?? 0).toDouble(),
      approvedAmount: (json['approvedAmount'] ?? 0).toDouble(),
      notes: json['notes'] ?? '',
      parkingImage: (json['parkingImage'] as List?)
              ?.map((e) => ParkingImage.fromJson(e))
              .toList() ??
          [],
      gearDescription: json['gearDescription'] ?? '',
      explanation: json['explanation'] ?? '',
      reImbursementCategoryType: json['reImbursementCategoryType'] ?? '',
      reImburseAddInClientInvoice: json['reImburseAddInClientInvoice'] ?? false,
      reImbursementApprovedBy: json['reImbursementApprovedBy'] != null
          ? ReimbursementApprovedBy.fromJson(json['reImbursementApprovedBy'])
          : null,
      reImbursementApprovedOn: json['reImbursementApprovedOn'],
      deductionFromClientInvoice: json['deductionFromClientInvoice'] ?? false,
      type: json['type'] ?? '',
      isReimbursementAttachedToPosition:
          json['isReimbursementAttachedToPosition'] ?? false,
      contractorId: json['contractorId'] ?? '',
      positionId: json['positionId'],
      positionName: json['positionName'],
      positionStartDate: json['positionStartDate'],
      positionOrder: json['positionOrder'],
    );
  }
}

class ParkingImage {
  final String url;
  final String key;
  final String fileName;
  final String id;

  ParkingImage({
    required this.url,
    required this.key,
    required this.fileName,
    required this.id,
  });

  factory ParkingImage.fromJson(Map<String, dynamic> json) {
    return ParkingImage(
      url: json['url'] ?? '',
      key: json['key'] ?? '',
      fileName: json['fileName'] ?? '',
      id: json['_id'] ?? '',
    );
  }
}

class ReimbursementApprovedBy {
  final String userId;

  ReimbursementApprovedBy({required this.userId});

  factory ReimbursementApprovedBy.fromJson(Map<String, dynamic> json) {
    return ReimbursementApprovedBy(
      userId: json['userId'] ?? '',
    );
  }
}

class DeductionModel {
  final String id;
  final String reImbursementStatus;
  final String reImbursementType;
  final List<dynamic> parkingImage;
  final bool reImburseAddInClientInvoice;
  final double deductionAmount;
  final String deductionCategoryType;
  final String deductionNotes;
  final bool deductionFromClientInvoice;
  final String type;
  final bool isReimbursementAttachedToPosition;
  final String contractorId;
  final String? positionId;
  final String positionName;
  final String deductionDate;
  final num? positionOrder;

  DeductionModel({
    required this.id,
    required this.reImbursementStatus,
    required this.reImbursementType,
    required this.parkingImage,
    required this.reImburseAddInClientInvoice,
    required this.deductionAmount,
    required this.deductionCategoryType,
    required this.deductionNotes,
    required this.deductionFromClientInvoice,
    required this.type,
    required this.isReimbursementAttachedToPosition,
    required this.contractorId,
    required this.positionId,
    required this.positionName,
    required this.deductionDate,
    required this.positionOrder,
  });

  factory DeductionModel.fromJson(Map<String, dynamic> json) {
    return DeductionModel(
      id: json['_id'] ?? '',
      reImbursementStatus: json['reImbursementStatus'] ?? 'none',
      reImbursementType: json['reImbursementType'] ?? 'none',
      parkingImage: json['parkingImage'] ?? [],
      reImburseAddInClientInvoice: json['reImburseAddInClientInvoice'] ?? false,
      deductionAmount: (json['deductionAmount'] ?? 0).toDouble(),
      deductionCategoryType: json['deductionCategoryType'] ?? '',
      deductionNotes: json['deductionNotes'] ?? '',
      deductionFromClientInvoice: json['deductionFromClientInvoice'] ?? false,
      type: json['type'] ?? '',
      isReimbursementAttachedToPosition:
          json['isReimbursementAttachedToPosition'] ?? false,
      contractorId: json['contractorId'] ?? '',
      positionId: json['positionId'],
      positionName: json['positionName'] ?? '',
      deductionDate: json['deductionDate'] ?? '',
      positionOrder: json['positionOrder'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'reImbursementStatus': reImbursementStatus,
      'reImbursementType': reImbursementType,
      'parkingImage': parkingImage,
      'reImburseAddInClientInvoice': reImburseAddInClientInvoice,
      'deductionAmount': deductionAmount,
      'deductionCategoryType': deductionCategoryType,
      'deductionNotes': deductionNotes,
      'deductionFromClientInvoice': deductionFromClientInvoice,
      'type': type,
      'isReimbursementAttachedToPosition': isReimbursementAttachedToPosition,
      'contractorId': contractorId,
      'positionId': positionId,
      'positionName': positionName,
      'deductionDate': deductionDate,
      'positionOrder': positionOrder
    };
  }
}

class TotalCounts {
  final int totalReimbursements;
  final int totalDeductions;
  final int totalNonTaxableCharges;
  final int overallTotal;

  TotalCounts({
    required this.totalReimbursements,
    required this.totalDeductions,
    required this.totalNonTaxableCharges,
    required this.overallTotal,
  });

  factory TotalCounts.fromJson(Map<String, dynamic> json) {
    return TotalCounts(
      totalReimbursements: json['totalReimbursements'] ?? 0,
      totalDeductions: json['totalDeductions'] ?? 0,
      totalNonTaxableCharges: json['totalNonTaxableCharges'] ?? 0,
      overallTotal: json['overallTotal'] ?? 0,
    );
  }
}
