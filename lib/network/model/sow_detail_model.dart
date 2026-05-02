import 'package:get/get.dart';
import 'package:showphaze/network/model/admin_model/reimbursement_deduction_model.dart';

import 'new_request_details_position_list.dart';

class SowDetailModel {
  ContractorDetails? contractorDetails;
  EventDetails? eventDetails;
  List<PositionDataModel>? positionData;
  String? clientName;
  List<ReimbursementModel>? reimbursements;
  List<GroupedReimbursement>? groupedReimbursements;
  List<DeductionModel>? deductions;
  List<GroupedDeduction>? groupedDeductions;
  String? poStatus;
  List<PoStatusTimestamp>? poStatusTimestamps;
  String? pONumber;

  SowDetailModel({
    this.contractorDetails,
    this.eventDetails,
    this.positionData,
    this.clientName,
    this.reimbursements,
    this.groupedReimbursements,
    this.deductions,
    this.groupedDeductions,
    this.poStatus,
    this.poStatusTimestamps,
    this.pONumber,
  });

  SowDetailModel.fromJson(Map<String, dynamic> json) {
    contractorDetails = json['contractorDetails'] != null
        ? ContractorDetails.fromJson(json['contractorDetails'])
        : null;
    eventDetails = json['eventDetails'] != null
        ? EventDetails.fromJson(json['eventDetails'])
        : null;
    clientName = json['clientName'];

    if (json['positions'] != null) {
      positionData = <PositionDataModel>[];
      json['positions'].forEach((v) {
        positionData!.add(PositionDataModel.fromJson(v));
      });
    }

    if (json['reimbursements'] != null) {
      reimbursements = (json['reimbursements'] as List)
          .map((e) => ReimbursementModel.fromJson(e))
          .toList();
    }

    if (json['groupedReimbursements'] != null) {
      groupedReimbursements = (json['groupedReimbursements'] as List)
          .map((e) => GroupedReimbursement.fromJson(e))
          .toList();
    }

    if (json['deductions'] != null) {
      deductions = (json['deductions'] as List)
          .map((e) => DeductionModel.fromJson(e))
          .toList();
    }

    if (json['groupedDeductions'] != null) {
      groupedDeductions = (json['groupedDeductions'] as List)
          .map((e) => GroupedDeduction.fromJson(e))
          .toList();
    }

    poStatus = json['poStatus'];
    if (json['poStatusTimestamps'] != null) {
      poStatusTimestamps = (json['poStatusTimestamps'] as List)
          .map((e) => PoStatusTimestamp.fromJson(e))
          .toList();
    }
    pONumber = json['PONumber'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (contractorDetails != null) {
      data['contractorDetails'] = contractorDetails!.toJson();
    }
    if (eventDetails != null) {
      data['eventDetails'] = eventDetails!.toJson();
    }
    if (positionData != null) {
      data['positions'] = positionData!.map((v) => v.toJson()).toList();
    }
    if (reimbursements != null) {
      data['reimbursements'] = reimbursements!.map((v) => v.toJson()).toList();
    }
    if (groupedReimbursements != null) {
      data['groupedReimbursements'] =
          groupedReimbursements!.map((v) => v.toJson()).toList();
    }
    if (deductions != null) {
      data['deductions'] = deductions!.map((v) => v.toJson()).toList();
    }
    if (groupedDeductions != null) {
      data['groupedDeductions'] =
          groupedDeductions!.map((v) => v.toJson()).toList();
    }
    data['clientName'] = clientName;
    data['poStatus'] = poStatus;
    if (poStatusTimestamps != null) {
      data['poStatusTimestamps'] =
          poStatusTimestamps!.map((v) => v.toJson()).toList();
    }
    data['PONumber'] = pONumber;
    return data;
  }
}

// class DeductionModel {
//   String? id;
//   num? deductionAmount;
//   String? deductionCategoryType;
//   String? deductionNotes;
//   bool? deductionFromClientInvoice;
//   bool? isReimbursementAttachedToPosition;
//   String? contractorId;
//   String? positionId;

//   DeductionModel({
//     this.id,
//     this.deductionAmount,
//     this.deductionCategoryType,
//     this.deductionNotes,
//     this.deductionFromClientInvoice,
//     this.isReimbursementAttachedToPosition,
//     this.contractorId,
//     this.positionId,
//   });

//   DeductionModel.fromJson(Map<String, dynamic> json) {
//     id = json['_id'];
//     deductionAmount = json['deductionAmount'];
//     deductionCategoryType = json['deductionCategoryType'];
//     deductionNotes = json['deductionNotes'];
//     deductionFromClientInvoice = json['deductionFromClientInvoice'];
//     isReimbursementAttachedToPosition =
//         json['isReimbursementAttachedToPosition'];
//     contractorId = json['contractorId'];
//     positionId = json['positionId'];
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       '_id': id,
//       'deductionAmount': deductionAmount,
//       'deductionCategoryType': deductionCategoryType,
//       'deductionNotes': deductionNotes,
//       'deductionFromClientInvoice': deductionFromClientInvoice,
//       'isReimbursementAttachedToPosition': isReimbursementAttachedToPosition,
//       'contractorId': contractorId,
//       'positionId': positionId,
//     };
//   }
// }

class GroupedDeduction {
  num? amount;
  int? quantity;
  String? categoryType;

  GroupedDeduction({this.amount, this.quantity, this.categoryType});

  GroupedDeduction.fromJson(Map<String, dynamic> json) {
    amount = json['amount'];
    quantity = json['quantity'];
    categoryType = json['categoryType'];
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'quantity': quantity,
      'categoryType': categoryType,
    };
  }
}

class GroupedReimbursement {
  num? amount;
  int? quantity;
  String? categoryType;

  GroupedReimbursement({this.amount, this.quantity, this.categoryType});

  GroupedReimbursement.fromJson(Map<String, dynamic> json) {
    amount = json['amount'];
    quantity = json['quantity'];
    categoryType = json['categoryType'];
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'quantity': quantity,
      'categoryType': categoryType,
    };
  }
}

class ContractorDetails {
  String? id;
  String? profileId;
  String? contractorName;
  String? contractorType;
  String? email;
  String? mobile;
  bool? isApproved;
  bool? isGustoApproved;
  String? preferredName;
  String? gustoApprovedOn;
  GustoApprovedBy? gustoApprovedBy;
  List<String>? coordinatorName;
  String? workBookId;

  ContractorDetails({
    this.id,
    this.profileId,
    this.contractorName,
    this.email,
    this.mobile,
    this.isApproved,
    this.contractorType,
    this.preferredName,
    this.isGustoApproved,
    this.gustoApprovedOn,
    this.gustoApprovedBy,
    this.coordinatorName,
    this.workBookId,
  });

  ContractorDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    profileId = json['profileId'];
    contractorName = json['contractorName'];
    email = json['email'];
    contractorType = json['contractorType'];
    isApproved = json['isApproved'];
    isGustoApproved = json['isGustoApproved'];
    preferredName = json['preferredName'];
    gustoApprovedOn = json['gustoApprovedOn'];
    gustoApprovedBy = json['gustoApprovedBy'] != null
        ? GustoApprovedBy.fromJson(json['gustoApprovedBy'])
        : null;
    mobile = json['mobile'];
    coordinatorName = json['coordinatorName']?.cast<String>();
    workBookId = json['workBookId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['profileId'] = profileId;
    data['contractorName'] = contractorName;
    data['email'] = email;
    data['isApproved'] = isApproved;
    data['contractorType'] = contractorType;
    data['isGustoApproved'] = isGustoApproved;
    data['preferredName'] = preferredName;
    data['gustoApprovedOn'] = gustoApprovedOn;
    if (gustoApprovedBy != null) {
      data['gustoApprovedBy'] = gustoApprovedBy!.toJson();
    }
    data['mobile'] = mobile;
    data['coordinatorName'] = coordinatorName;
    data['workBookId'] = workBookId;
    return data;
  }
}

class GustoApprovedBy {
  String? name;
  String? userId;

  GustoApprovedBy({this.name, this.userId});

  GustoApprovedBy.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    userId = json['userId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['userId'] = userId;
    return data;
  }
}

class EventDetails {
  String? id;
  String? eventName;
  String? eventVenue;
  String? eventLocation;
  String? eventStart;
  String? eventState;
  String? eventEnd;
  String? eventTimeZone;
  Terms? terms;
  String? companyName;

  EventDetails({
    this.id,
    this.eventName,
    this.eventVenue,
    this.eventLocation,
    this.eventStart,
    this.eventState,
    this.eventEnd,
    this.eventTimeZone,
    this.terms,
    this.companyName,
  });

  EventDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    eventName = json['eventName'];
    eventVenue = json['eventVenue'];
    eventLocation = json['eventLocation'];
    eventStart = json['eventStart'];
    eventEnd = json['eventEnd'];
    eventState = json['eventState'];
    eventTimeZone = json['eventTimeZone'];
    terms = json['terms'] != null ? Terms.fromJson(json['terms']) : null;
    companyName = json['companyName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['eventName'] = eventName;
    data['eventVenue'] = eventVenue;
    data['eventLocation'] = eventLocation;
    data['eventState'] = eventState;
    data['eventStart'] = eventStart;
    data['eventEnd'] = eventEnd;
    data['eventTimeZone'] = eventTimeZone;
    if (terms != null) {
      data['terms'] = terms!.toJson();
    }
    data['companyName'] = companyName;
    return data;
  }
}

class Terms {
  int? halfDayHours;
  int? fullDayHours;
  int? overTimeHours;
  bool? contractorHourlyRate;
  bool? clientHourlyRate;
  bool? clientHalfDayInc;
  bool? contractorHalfDayInc;
  bool? californiaContractorPO_SOW;
  String? termsUpdatedOn;
  TermsUpdatedBy? termsUpdatedBy;

  Terms({
    this.halfDayHours,
    this.fullDayHours,
    this.overTimeHours,
    this.contractorHourlyRate,
    this.clientHourlyRate,
    this.clientHalfDayInc,
    this.contractorHalfDayInc,
    this.californiaContractorPO_SOW,
    this.termsUpdatedOn,
    this.termsUpdatedBy,
  });

  Terms.fromJson(Map<String, dynamic> json) {
    halfDayHours = json['halfDayHours'];
    fullDayHours = json['fullDayHours'];
    overTimeHours = json['overTimeHours'];
    contractorHourlyRate = json['contractorHourlyRate'];
    clientHourlyRate = json['clientHourlyRate'];
    clientHalfDayInc = json['clientHalfDayInc'];
    contractorHalfDayInc = json['contractorHalfDayInc'];
    californiaContractorPO_SOW = json['californiaContractorPO_SOW'];
    termsUpdatedOn = json['termsUpdatedOn'];
    termsUpdatedBy = json['termsUpdatedBy'] != null
        ? TermsUpdatedBy.fromJson(json['termsUpdatedBy'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['halfDayHours'] = halfDayHours;
    data['fullDayHours'] = fullDayHours;
    data['overTimeHours'] = overTimeHours;
    data['contractorHourlyRate'] = contractorHourlyRate;
    data['clientHourlyRate'] = clientHourlyRate;
    data['clientHalfDayInc'] = clientHalfDayInc;
    data['contractorHalfDayInc'] = contractorHalfDayInc;
    data['californiaContractorPO_SOW'] = californiaContractorPO_SOW;
    data['termsUpdatedOn'] = termsUpdatedOn;
    if (termsUpdatedBy != null) {
      data['termsUpdatedBy'] = termsUpdatedBy!.toJson();
    }
    return data;
  }
}

class TermsUpdatedBy {
  String? userId;
  String? name;
  String? userRole;

  TermsUpdatedBy({this.userId, this.name, this.userRole});

  TermsUpdatedBy.fromJson(Map<String, dynamic> json) {
    userId = json['userId'];
    name = json['name'];
    userRole = json['userRole'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['userId'] = userId;
    data['name'] = name;
    data['userRole'] = userRole;
    return data;
  }
}

class PositionData {
  String? positionId;
  List<PositionDataModel>? positionData;
  String? sId;
  String? createdAt;
  String? updatedAt;

  PositionData({
    this.positionId,
    this.positionData,
    this.sId,
    this.createdAt,
    this.updatedAt,
  });

  PositionData.fromJson(Map<String, dynamic> json) {
    positionId = json['positionId'];
    if (json['positionData'] != null) {
      positionData = <PositionDataModel>[];
      json['positionData'].forEach((v) {
        positionData!.add(PositionDataModel.fromJson(v));
      });
    }
    sId = json['_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['positionId'] = positionId;
    if (positionData != null) {
      data['positionData'] = positionData!.map((v) => v.toJson()).toList();
    }
    data['id'] = sId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}

class PositionDataModel {
  String? sId;
  String? positionName;
  int? positionOrder;
  String? startDate;
  String? timeIn;
  String? timeOut;
  num? numberOfHours;
  int? quantity;
  String? complexity;
  String? selectOption;
  String? additionalComments;
  String? attire;
  String? positionId;
  String? positionDescription;
  String? positionBrief;
  List<String>? equipmentRequired;
  List<String>? tag;
  num? defaultRate;
  num? contractorRate;
  num? estimateAppliedRate;
  num? updatedContractorRate;
  num? totalAmount;
  String? sessionName;
  String? sessionStart;
  String? sessionEnd;
  String? sessionContactPoint;
  String? meetingLocation;
  String? mobile;
  String? actualStart;
  String? actualEnd;
  String? firstBreak;
  String? afterFirstBreakIn;
  String? secondBreak;
  String? afterSecondBreakIn;
  String? oT;
  String? dT;
  String? notes;
  PositionTerms? positionTerms;
  String? contractorName;
  String? preferredName;
  String? assignedContractor;
  String? assignedBy;
  String? outSourceContractorId;
  String? positionTermsId;
  LatestPODocId? latestPODocId;
  String? sessionId;
  String? actualMidnightOT;
  String? mealPenalty;
  String? contractorActualStart;
  String? contractorActualEnd;
  String? contractorFirstBreak;
  String? contractorAfterFirstBreakIn;
  String? contractorSecondBreak;
  String? contractorAfterSecondBreakIn;
  String? contractorOT;
  String? contractorDT;
  String? contractorActualMidnightOT;
  String? contractorMealPenalty;
  String? contractorMealPenaltyHours;
  num? californiaContractorRate;
  List<ReportedIssue>? reportedIssues;
  RxBool? isHalfdayHours;
  RxBool? isHalfDayManualOverride;
  bool? isPoAccepted;
  bool? isFullDay;
  bool? isCaliforniaPositionDailyRate;
  bool? isPoRejected;
  bool? isPoDeduct;
  bool? isPoAutoAccepted;
  String? rejectedPoReason;
  String? POGenerationTime;
  String? POReGenTime;
  String? SOWGenerationTime;
  bool? isPoLinkSend;
  bool? isSowLinkSend;
  bool? isPORegenerated;
  String? PoReGenStatus;
  int? POReGenCount;
  String? mealPenaltyHours;
  List<ReimbursementModel>? reImbursement;
  TravelDayDetails? traveldayDetails;
  bool? isContractorChanged;
  bool? isShiftEditedAfterPOSent;

  PositionDataModel({
    this.sId,
    this.positionName,
    this.positionOrder,
    this.startDate,
    this.timeIn,
    this.timeOut,
    this.quantity,
    this.complexity,
    this.selectOption,
    this.additionalComments,
    this.attire,
    this.numberOfHours,
    this.positionId,
    this.isHalfdayHours,
    this.isHalfDayManualOverride,
    this.positionDescription,
    this.positionBrief,
    this.mealPenaltyHours,
    this.equipmentRequired,
    this.tag,
    this.defaultRate,
    this.contractorRate,
    this.estimateAppliedRate,
    this.updatedContractorRate,
    this.totalAmount,
    this.sessionName,
    this.sessionStart,
    this.sessionEnd,
    this.sessionContactPoint,
    this.meetingLocation,
    this.mobile,
    this.actualStart,
    this.actualEnd,
    this.firstBreak,
    this.afterFirstBreakIn,
    this.secondBreak,
    this.afterSecondBreakIn,
    this.oT,
    this.dT,
    this.notes,
    this.positionTerms,
    this.contractorName,
    this.preferredName,
    this.assignedContractor,
    this.assignedBy,
    this.outSourceContractorId,
    this.positionTermsId,
    this.latestPODocId,
    this.sessionId,
    this.actualMidnightOT,
    this.mealPenalty,
    this.contractorActualStart,
    this.contractorActualEnd,
    this.contractorFirstBreak,
    this.contractorAfterFirstBreakIn,
    this.contractorSecondBreak,
    this.contractorAfterSecondBreakIn,
    this.contractorOT,
    this.contractorDT,
    this.contractorActualMidnightOT,
    this.contractorMealPenalty,
    this.contractorMealPenaltyHours,
    this.californiaContractorRate,
    this.reportedIssues,
    this.isPoAccepted,
    this.isFullDay,
    this.isPoAutoAccepted,
    this.isPoDeduct,
    this.isPoRejected,
    this.isCaliforniaPositionDailyRate,
    this.rejectedPoReason,
    this.POGenerationTime,
    this.POReGenTime,
    this.SOWGenerationTime,
    this.isPoLinkSend,
    this.isSowLinkSend,
    this.isPORegenerated,
    this.PoReGenStatus,
    this.POReGenCount,
    this.reImbursement,
    this.traveldayDetails,
    this.isContractorChanged,
    this.isShiftEditedAfterPOSent,
  });

  PositionDataModel.fromJson(Map<String, dynamic> json) {
    RxBool isHalfDay = RxBool(json['isHalfdayHours'] ?? false);
    RxBool isHalfDayManualOverride =
        RxBool(json['isHalfDayManualOverride'] ?? false);

    sId = json['id'];
    positionName = json['positionName'];
    if (json['positionOrder'] is String) {
      positionOrder = int.tryParse(json['positionOrder']);
    } else {
      positionOrder = json['positionOrder'];
    }
    startDate = json['startDate'];
    timeIn = json['timeIn'];
    timeOut = json['timeOut'];
    quantity = json['quantity'] is String
        ? int.tryParse(json['quantity'])
        : json['quantity'];
    complexity = json['complexity'];
    selectOption = json['selectOption'];
    numberOfHours = json['numberOfHours'] is String
        ? num.parse(json['numberOfHours'])
        : json['numberOfHours'];
    isHalfdayHours = isHalfDay;
    isHalfDayManualOverride = isHalfDayManualOverride;
    additionalComments = json['notes'];
    attire = json['attire'];
    positionId = json['positionId'];
    positionDescription = json['positionDescription'];
    positionBrief = json['positionBrief'];
    mealPenaltyHours = json['mealPenaltyHours'];
    equipmentRequired = (json['equipmentRequired'] as List?)?.cast<String>();
    tag = (json['tag'] as List?)?.cast<String>();
    defaultRate = json['defaultRate'] is String
        ? num.parse(json['defaultRate'])
        : json['defaultRate'];
    contractorRate = json['contractorRate'] is String
        ? num.parse(json['contractorRate'])
        : json['contractorRate'];
    estimateAppliedRate = json['estimateAppliedRate'] is String
        ? num.parse(json['estimateAppliedRate'])
        : json['estimateAppliedRate'];
    updatedContractorRate = json['updatedContractorRate'] is String
        ? num.parse(json['updatedContractorRate'])
        : json['updatedContractorRate'];
    totalAmount = json['totalAmount'] is String
        ? num.parse(json['totalAmount'])
        : json['totalAmount'];
    sessionName = json['sessionName'];
    sessionStart = json['sessionStart'];
    sessionEnd = json['sessionEnd'];
    sessionContactPoint = json['sessionContactPoint'];
    meetingLocation = json['meetingLocation'];
    mobile = json['mobile'];
    actualStart = json['actualStart'];
    actualEnd = json['actualEnd'];
    firstBreak = json['firstBreak'];
    afterFirstBreakIn = json['afterFirstBreakIn'];
    secondBreak = json['secondBreak'];
    afterSecondBreakIn = json['afterSecondBreakIn'];
    oT = json['oT'];
    dT = json['dT'];
    notes = json['notes'];
    positionTerms = json['positionTerms'] != null
        ? PositionTerms.fromJson(json['positionTerms'])
        : null;
    contractorName = json['contractorName'];
    preferredName = json['preferredName'];
    assignedContractor = json['assignedContractor'];
    assignedBy = json['assignedBy'];
    outSourceContractorId = json['outSourceContractorId'];
    if (json['positionTermsId'] is Map) {
      positionTermsId =
          json['positionTermsId']['id'] ?? json['positionTermsId']['_id'];
    } else {
      positionTermsId = json['positionTermsId'];
    }
    if (json['latestPODocId'] is String) {
      latestPODocId = LatestPODocId(id: json['latestPODocId']);
    } else {
      latestPODocId = json['latestPODocId'] != null
          ? LatestPODocId.fromJson(json['latestPODocId'])
          : null;
    }
    sessionId = json['sessionId'];
    actualMidnightOT = json['actualMidnightOT'];
    mealPenalty = json['mealPenalty'];
    contractorActualStart = json['contractorActualStart'];
    contractorActualEnd = json['contractorActualEnd'];
    contractorFirstBreak = json['contractorFirstBreak'];
    contractorAfterFirstBreakIn = json['contractorAfterFirstBreakIn'];
    contractorSecondBreak = json['contractorSecondBreak'];
    contractorAfterSecondBreakIn = json['contractorAfterSecondBreakIn'];
    contractorOT = json['contractorOT'];
    contractorDT = json['contractorDT'];
    contractorActualMidnightOT = json['contractorActualMidnightOT'];
    contractorMealPenalty = json['contractorMealPenalty'];
    contractorMealPenaltyHours = json['contractorMealPenaltyHours'];
    californiaContractorRate = json['californiaContractorRate'] is String
        ? num.parse(json['californiaContractorRate'])
        : json['californiaContractorRate'];
    if (json['reportedIssues'] != null) {
      reportedIssues = (json['reportedIssues'] as List)
          .map((item) => ReportedIssue.fromJson(item))
          .toList();
    }
    isPoAccepted = json['isPoAccepted'];
    isFullDay = json['isFullDay'];
    isPoAutoAccepted = json['isPoAutoAccepted'] ?? false;
    isPoDeduct = json['isPoDeduct'] ?? false;
    isPoRejected = json['isPoRejected'];
    rejectedPoReason = json['rejectedPoReason'];
    POGenerationTime = json['POGenerationTime'];
    POReGenTime = json['POReGenTime'];
    SOWGenerationTime = json['SOWGenerationTime'];
    isPoLinkSend = json['isPoLinkSend'];
    isSowLinkSend = json['isSowLinkSend'];
    isCaliforniaPositionDailyRate =
        json['isCaliforniaPositionDailyRate'] ?? false;
    isPORegenerated = json['isPORegenerated'];
    PoReGenStatus = json['PoReGenStatus'];
    POReGenCount = json['POReGenCount'];
    traveldayDetails = json['traveldayId'] != null
        ? TravelDayDetails.fromJson(json['traveldayId'])
        : null;
    if (json['reImbursement'] != null) {
      reImbursement = (json['reImbursement'] as List)
          .map((item) => ReimbursementModel.fromJson(item))
          .toList();
    }
    isContractorChanged = json['isContractorChanged'];
    isShiftEditedAfterPOSent = json['isShiftEditedAfterPOSent'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = sId;
    data['positionName'] = positionName;
    data['positionOrder'] = positionOrder;
    data['startDate'] = startDate;
    data['timeIn'] = timeIn;
    data['timeOut'] = timeOut;
    data['quantity'] = quantity;
    data['isHalfdayHours'] = isHalfdayHours?.value;
    data['isHalfDayManualOverride'] = isHalfDayManualOverride?.value;
    data['complexity'] = complexity;
    data['selectOption'] = selectOption;
    data['notes'] = additionalComments;
    data['attire'] = attire;
    data['positionId'] = positionId;
    data['positionDescription'] = positionDescription;
    data['positionBrief'] = positionBrief;
    data['equipmentRequired'] = equipmentRequired;
    data['tag'] = tag;
    data['mealPenaltyHours'] = mealPenaltyHours;
    data['defaultRate'] = defaultRate;
    data['contractorRate'] = contractorRate;
    data['estimateAppliedRate'] = estimateAppliedRate;
    data['updatedContractorRate'] = updatedContractorRate;
    data['totalAmount'] = totalAmount;
    data['sessionName'] = sessionName;
    data['sessionStart'] = sessionStart;
    data['sessionEnd'] = sessionEnd;
    data['sessionContactPoint'] = sessionContactPoint;
    data['meetingLocation'] = meetingLocation;
    data['mobile'] = mobile;
    data['actualStart'] = actualStart;
    data['actualEnd'] = actualEnd;
    data['firstBreak'] = firstBreak;
    data['numberOfHours'] = numberOfHours;
    data['afterFirstBreakIn'] = afterFirstBreakIn;
    data['secondBreak'] = secondBreak;
    data['afterSecondBreakIn'] = afterSecondBreakIn;
    data['oT'] = oT;
    data['dT'] = dT;
    data['notes'] = notes;
    if (positionTerms != null) {
      data['positionTerms'] = positionTerms!.toJson();
    }
    data['contractorName'] = contractorName;
    data['preferredName'] = preferredName;
    data['assignedContractor'] = assignedContractor;
    data['assignedBy'] = assignedBy;
    data['outSourceContractorId'] = outSourceContractorId;
    data['positionTermsId'] = positionTermsId;
    data['latestPODocId'] = latestPODocId;
    data['sessionId'] = sessionId;
    data['actualMidnightOT'] = actualMidnightOT;
    data['mealPenalty'] = mealPenalty;
    data['contractorActualStart'] = contractorActualStart;
    data['contractorActualEnd'] = contractorActualEnd;
    data['contractorFirstBreak'] = contractorFirstBreak;
    data['contractorAfterFirstBreakIn'] = contractorAfterFirstBreakIn;
    data['contractorSecondBreak'] = contractorSecondBreak;
    data['contractorAfterSecondBreakIn'] = contractorAfterSecondBreakIn;
    data['contractorOT'] = contractorOT;
    data['contractorDT'] = contractorDT;
    data['contractorActualMidnightOT'] = contractorActualMidnightOT;
    data['contractorMealPenalty'] = contractorMealPenalty;
    data['contractorMealPenaltyHours'] = contractorMealPenaltyHours;
    data['californiaContractorRate'] = californiaContractorRate;
    if (reportedIssues != null) {
      data['reportedIssues'] = reportedIssues!.map((v) => v.toJson()).toList();
    }
    data['isPoAccepted'] = isPoAccepted;
    data['isFullDay'] = isFullDay;
    data['isPoAutoAccepted'] = isPoAutoAccepted;
    data['isPoDeduct'] = isPoDeduct;
    data['isPoRejected'] = isPoRejected;
    data['rejectedPoReason'] = rejectedPoReason;
    data['POGenerationTime'] = POGenerationTime;
    data['POReGenTime'] = POReGenTime;
    data['SOWGenerationTime'] = SOWGenerationTime;
    data['isPoLinkSend'] = isPoLinkSend;
    data['isSowLinkSend'] = isSowLinkSend;
    data['isPORegenerated'] = isPORegenerated;
    data['PoReGenStatus'] = PoReGenStatus;
    data['POReGenCount'] = POReGenCount;
    data['traveldayId'] = traveldayDetails;
    if (reImbursement != null) {
      data['reImbursement'] = reImbursement!.map((v) => v.toJson()).toList();
    }
    data['isCaliforniaPositionDailyRate'] = isCaliforniaPositionDailyRate;
    data['isContractorChanged'] = isContractorChanged;
    data['isShiftEditedAfterPOSent'] = isShiftEditedAfterPOSent;
    return data;
  }
}

class LatestPODocId {
  String? poStatus;
  String? id;
  List<PoStatusTimestamp>? poStatusTimestamps;

  LatestPODocId({
    this.poStatus,
    this.id,
    this.poStatusTimestamps,
  });

  factory LatestPODocId.fromJson(Map<String, dynamic>? json) {
    if (json == null) return LatestPODocId();

    return LatestPODocId(
      id: json['_id'] as String?,
      poStatus: json['poStatus'] as String?,
      poStatusTimestamps: (json['poStatusTimestamps'] as List?)
          ?.map((e) => PoStatusTimestamp.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'poStatus': poStatus,
      'poStatusTimestamps': poStatusTimestamps?.map((e) => e.toJson()).toList(),
    };
  }
}

class PoStatusTimestamp {
  String? status;
  String? updatedAt;
  String? id;

  PoStatusTimestamp({
    this.status,
    this.updatedAt,
    this.id,
  });

  factory PoStatusTimestamp.fromJson(Map<String, dynamic>? json) {
    if (json == null) return PoStatusTimestamp();

    return PoStatusTimestamp(
      status: json['status'] as String?,
      updatedAt: json['updatedAt'] as String?,
      id: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'updatedAt': updatedAt,
      '_id': id,
    };
  }
}

class PositionTerms {
  String? id;
  String? eventId;
  String? positionId;
  int? halfDayHours;
  int? fullDayHours;
  int? overTimeHours;
  bool? contractorHourlyRate;
  bool? clientHourlyRate;
  bool? clientHalfDayInc;
  bool? contractorHalfDayInc;
  bool? termsForContractor;
  bool? termsForClient;
  PositionTermsUpdatedBy? positionTermsUpdatedBy;
  String? positionTermsUpdatedOn;
  int? v;

  PositionTerms({
    this.id,
    this.eventId,
    this.positionId,
    this.halfDayHours,
    this.fullDayHours,
    this.overTimeHours,
    this.contractorHourlyRate,
    this.clientHourlyRate,
    this.clientHalfDayInc,
    this.contractorHalfDayInc,
    this.termsForContractor,
    this.termsForClient,
    this.positionTermsUpdatedBy,
    this.positionTermsUpdatedOn,
    this.v,
  });

  PositionTerms.fromJson(Map<String, dynamic> json) {
    id = json['_id'];
    eventId = json['eventId'];
    positionId = json['positionId'];
    halfDayHours = json['halfDayHours'];
    fullDayHours = json['fullDayHours'];
    overTimeHours = json['overTimeHours'];
    contractorHourlyRate = json['contractorHourlyRate'];
    clientHourlyRate = json['clientHourlyRate'];
    clientHalfDayInc = json['clientHalfDayInc'];
    contractorHalfDayInc = json['contractorHalfDayInc'];
    termsForContractor = json['termsForContractor'];
    termsForClient = json['termsForClient'];
    positionTermsUpdatedBy = json['positionTermsUpdatedBy'] != null
        ? PositionTermsUpdatedBy.fromJson(json['positionTermsUpdatedBy'])
        : null;
    positionTermsUpdatedOn = json['positionTermsUpdatedOn'];
    v = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = id;
    data['eventId'] = eventId;
    data['positionId'] = positionId;
    data['halfDayHours'] = halfDayHours;
    data['fullDayHours'] = fullDayHours;
    data['overTimeHours'] = overTimeHours;
    data['contractorHourlyRate'] = contractorHourlyRate;
    data['clientHourlyRate'] = clientHourlyRate;
    data['clientHalfDayInc'] = clientHalfDayInc;
    data['contractorHalfDayInc'] = contractorHalfDayInc;
    data['termsForContractor'] = termsForContractor;
    data['termsForClient'] = termsForClient;
    if (positionTermsUpdatedBy != null) {
      data['positionTermsUpdatedBy'] = positionTermsUpdatedBy!.toJson();
    }
    data['positionTermsUpdatedOn'] = positionTermsUpdatedOn;
    data['__v'] = v;
    return data;
  }
}

class PositionTermsUpdatedBy {
  String? userId;
  String? name;
  String? userRole;

  PositionTermsUpdatedBy({this.userId, this.name, this.userRole});

  PositionTermsUpdatedBy.fromJson(Map<String, dynamic> json) {
    userId = json['userId'];
    name = json['name'];
    userRole = json['userRole'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['userId'] = userId;
    data['name'] = name;
    data['userRole'] = userRole;
    return data;
  }
}

class ReportedIssue {
  String? id;
  String? issueDescription;
  String? reportedDate;

  ReportedIssue({this.id, this.issueDescription, this.reportedDate});

  ReportedIssue.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    issueDescription = json['issueDescription'];
    reportedDate = json['reportedDate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['issueDescription'] = issueDescription;
    data['reportedDate'] = reportedDate;
    return data;
  }
}

class ReimbursementModel {
  String? reImbursementStatus;
  String? reImbursementType;
  String? reImbursementCategoryType;
  String? expanseDate;
  int? claimAmount;
  String? notes;
  List<ParkingImage>? parkingImage;
  String? gearDescription;
  String? explanation;
  String? id;
  String? createdAt;
  String? updatedAt;
  int? approvedAmount;
  bool? reImburseAddInClientInvoice;
  String? rejectReason;

  ReimbursementModel({
    this.reImbursementStatus,
    this.reImbursementType,
    this.expanseDate,
    this.claimAmount,
    this.notes,
    this.parkingImage,
    this.gearDescription,
    this.reImbursementCategoryType,
    this.explanation,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.reImburseAddInClientInvoice,
    this.approvedAmount,
    this.rejectReason,
  });

  ReimbursementModel.fromJson(Map<String, dynamic> json) {
    reImbursementStatus = json['reImbursementStatus'];
    reImbursementType = json['reImbursementType'];
    expanseDate = json['expanseDate'];
    claimAmount = json['claimAmount'];
    notes = json['notes'];
    if (json['parkingImage'] != null) {
      parkingImage = (json['parkingImage'] as List)
          .map((e) => ParkingImage.fromJson(e))
          .toList();
    }
    gearDescription = json['gearDescription'];
    explanation = json['explanation'];
    id = json['_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    approvedAmount = json['approvedAmount'];
    rejectReason = json['rejectReason'];
    reImbursementCategoryType = json['reImbursementCategoryType'];
    reImburseAddInClientInvoice = json['reImburseAddInClientInvoice'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['reImbursementStatus'] = reImbursementStatus;
    data['reImbursementType'] = reImbursementType;
    data['expanseDate'] = expanseDate;
    data['claimAmount'] = claimAmount;
    data['notes'] = notes;
    if (parkingImage != null) {
      data['parkingImage'] = parkingImage!.map((v) => v.toJson()).toList();
    }
    data['gearDescription'] = gearDescription;
    data['explanation'] = explanation;
    data['id'] = id;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['approvedAmount'] = approvedAmount;
    data['reImbursementCategoryType'] = reImbursementCategoryType;
    data['reImburseAddInClientInvoice'] = reImburseAddInClientInvoice;
    data['rejectReason'] = rejectReason;
    return data;
  }
}

class ParkingImage {
  String? url;
  String? id;

  ParkingImage({this.url, this.id});

  ParkingImage.fromJson(Map<String, dynamic> json) {
    url = json['url'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['url'] = url;
    data['id'] = id;
    return data;
  }
}
