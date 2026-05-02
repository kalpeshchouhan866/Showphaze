import 'package:get/get.dart';
import 'package:showphaze/network/model/estimate_response_model.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';

class RequestPositionData {
  List<PositionsDetails>? positions;
  int? totalPositionsCount;
  String? eventTimezone;
  String? sId;

  RequestPositionData({
    this.positions,
    this.totalPositionsCount,
    this.eventTimezone,
    this.sId,
  });

  // Factory constructor to create an instance from JSON
  factory RequestPositionData.fromJson(Map<String, dynamic> json) {
    return RequestPositionData(
      positions: json['positions'] != null
          ? (json['positions'] as List)
              .map((v) => PositionsDetails.fromJson(v))
              .toList()
          : null,
      eventTimezone: json['eventTimezone'],
      totalPositionsCount: json['totalPositionsCount'],
    );
  }

  // Converts an instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'positions': positions?.map((v) => v.toJson()).toList(),
      'eventTimezone': eventTimezone,
      'totalPositionsCount': totalPositionsCount,
    };
  }
}

class PositionsDetails {
  String? positionId;
  String? positionName;
  String? startDate;
  String? timeIn;
  String? timeOut;
  int? quantity;
  num? clientPreferredRate;
  String? clientNotes;
  String? complexity;
  String? selectOption;
  String? ppeRequirements;
  String? additionalComments;
  String? attire;
  bool? overNightShift;
  bool? isDeleted;
  bool? isCaliforniaPositionDailyRate;
  bool? isGeneratedSow;
  bool? isGeneratedPo;
  bool? isPoAccepted;
  bool? isPoRejected;
  bool? isPoLinkSend;
  bool? isSowLinkSend;
  bool? isPoAutoAccepted;
  bool? isPORegenerated;
  bool? isExpand;
  String? poReGenStatus;
  int? poReGenCount;
  num? defaultRate;
  num? contractorRate;
  bool? isClientApproved;
  bool? isClientReApproved;
  bool? isAutoAddedCrew;
  bool? isAutoAdded;
  RxBool? isHalfdayHours;
  RxBool? isHalfDayManualOverride;
  String? sessionId;
  String? sId;
  String? createdAt;
  String? updatedAt;
  String? actualEnd;
  String? lastUpdatedBy;
  String? actualStart;
  String? afterFirstBreakIn;
  String? afterSecondBreakIn;
  String? firstBreak;
  String? secondBreak;
  String? oT;
  String? dT;
  String? contractorActualEnd;
  String? contractorActualStart;
  String? contractorAfterFirstBreakIn;
  String? contractorAfterSecondBreakIn;
  String? contractorFirstBreak;
  String? contractorSecondBreak;
  String? mealPenalty;
  String? mealPenaltyHours;
  String? notes;
  final EstimatePositionData? positionData;
  dynamic assignedContractor;
  dynamic assignedBy;
  String? contractorName;
  String? assignedByName;
  String? preferredName;
  String? preferredname;
  String? userRole; // ADD THIS
  String? outSourceContractorName; // ADD THIS
  bool? isApproved;
  bool? isGustoApproved;
  String? contractorType;
  num? updatedContractorRate;
  num? totalAmount;
  num? estimateAppliedRate;
  num? numberOfHours;
  num? previousAppliedRate;
  List<ReportedIssue>? reportedIssues;
  List<ReImbursement>? reImbursement;
  List<SavedBy>? savedBy;

  // NEW FIELDS FROM THE RESPONSE
  String? positionDescription;
  String? positionBrief;
  List<String>? equipmentRequired;
  List<String>? tag;
  bool? isActive;
  bool? isFullDay;
  dynamic outSourceContractorId;
  String? positionTermsId;
  num? positionOrder;
  num? totalSowAmount;
  num? californiaContractorRate;
  String? SOWGenerationTime;
  bool? isPoDeduct;
  bool? isOpportunitySent;
  bool? isCrewManuallyRemoved;
  String? actualMidnightOT;
  String? contractorOT;
  String? contractorDT;
  String? contractorActualMidnightOT;
  String? contractorMealPenalty;
  String? contractorMealPenaltyHours;
  PositionTerms? positionTerms;
  bool? isFreelanceEC;
  bool? isClientRateChanged;
  bool? isClientDefaultRate;
  bool? isContractorRateChanged;
  bool? isContractorDefaultRate;
  bool? isBackupPosition;
  bool? isContractorChanged;
  bool? isShiftEditedAfterPOSent;
  // dynamic traveldayId;
  TravelDayDetails? traveldayDetails;

  String? contractor_actualStart;
  String? contractor_actualEnd;
  String? contractor_firstBreak;
  String? contractor_afterFirstBreakIn;
  String? contractor_secondBreak;
  String? contractor_afterSecondBreakIn;

  LatestPODocId? latestPODocId;

  PositionsDetails({
    this.positionId,
    this.positionName,
    this.startDate,
    this.timeIn,
    this.timeOut,
    this.afterFirstBreakIn,
    this.afterSecondBreakIn,
    this.firstBreak,
    this.secondBreak,
    this.defaultRate,
    this.contractorRate,
    this.oT,
    this.dT,
    this.quantity,
    this.clientPreferredRate,
    this.clientNotes,
    this.overNightShift,
    this.complexity,
    this.selectOption,
    this.ppeRequirements,
    this.numberOfHours,
    this.mealPenaltyHours,
    this.additionalComments,
    this.attire,
    this.isAutoAdded,
    this.isHalfdayHours,
    this.isHalfDayManualOverride,
    this.sessionId,
    this.isDeleted,
    this.isCaliforniaPositionDailyRate,
    this.isGeneratedSow,
    this.isGeneratedPo,
    this.isPoAccepted,
    this.isPoRejected,
    this.isPoLinkSend,
    this.isSowLinkSend,
    this.isExpand,
    this.isPoAutoAccepted,
    this.isPORegenerated,
    this.poReGenStatus,
    this.poReGenCount,
    this.isClientApproved,
    this.isClientReApproved,
    this.isAutoAddedCrew,
    this.sId,
    this.mealPenalty,
    this.createdAt,
    this.updatedAt,
    this.actualEnd,
    this.actualStart,
    this.notes,
    this.contractorActualEnd,
    this.contractorActualStart,
    this.contractorAfterFirstBreakIn,
    this.contractorAfterSecondBreakIn,
    this.contractorFirstBreak,
    this.contractorSecondBreak,
    this.positionData,
    this.contractorName,
    this.assignedByName,
    this.preferredName,
    this.preferredname,
    this.userRole, // ADD THIS
    this.outSourceContractorName, // ADD THIS
    this.assignedContractor,
    this.isApproved,
    this.isGustoApproved,
    this.contractorType,
    this.updatedContractorRate,
    this.totalAmount,
    this.estimateAppliedRate,
    this.previousAppliedRate,
    this.assignedBy,
    this.reportedIssues,
    this.reImbursement,
    this.lastUpdatedBy,
    this.savedBy,
    this.isBackupPosition,

    // NEW FIELDS
    this.positionDescription,
    this.positionBrief,
    this.equipmentRequired,
    this.tag,
    this.isActive,
    this.isFullDay,
    this.outSourceContractorId,
    this.positionTermsId,
    this.totalSowAmount,
    this.positionOrder,
    this.californiaContractorRate,
    this.SOWGenerationTime,
    this.isPoDeduct,
    this.isOpportunitySent,
    this.isCrewManuallyRemoved,
    this.actualMidnightOT,
    this.contractorOT,
    this.contractorDT,
    this.contractorActualMidnightOT,
    this.contractorMealPenalty,
    this.contractorMealPenaltyHours,
    this.positionTerms,
    this.isFreelanceEC,
    // this.traveldayId,
    this.traveldayDetails,
    this.contractor_actualStart,
    this.contractor_actualEnd,
    this.contractor_firstBreak,
    this.contractor_afterFirstBreakIn,
    this.contractor_secondBreak,
    this.contractor_afterSecondBreakIn,
    this.latestPODocId,
    this.isClientRateChanged,
    this.isContractorRateChanged,
    this.isClientDefaultRate,
    this.isContractorDefaultRate,
    this.isContractorChanged,
    this.isShiftEditedAfterPOSent,
  });

  factory PositionsDetails.fromJson(Map<String, dynamic> json) {
    RxBool isHalfDay = RxBool(json['isHalfdayHours'] ?? false);
    RxBool isHalfDayManualOverride =
        RxBool(json['isHalfDayManualOverride'] ?? false);

    return PositionsDetails(
      positionId: json['positionId'],
      positionName: json['positionName'],
      startDate: json['startDate'],
      timeIn: json['timeIn'],
      timeOut: json['timeOut'],
      mealPenaltyHours: json['mealPenaltyHours'],
      numberOfHours: json['numberOfHours'] is String
          ? num.tryParse(json['numberOfHours']) ?? 0
          : json['numberOfHours'] ?? 0,
      afterFirstBreakIn: json['afterFirstBreakIn'],
      afterSecondBreakIn: json['afterSecondBreakIn'],
      firstBreak: json['firstBreak'],
      secondBreak: json['secondBreak'],
      isBackupPosition: json['isBackupPosition'],
      oT: json['oT'],
      dT: json['dT'],
      defaultRate: json['defaultRate'] is String
          ? num.tryParse(json['defaultRate']) ?? 0
          : json['defaultRate'] ?? 0,
      contractorRate: json['contractorRate'] is String
          ? num.tryParse(json['contractorRate']) ?? 0
          : json['contractorRate'] ?? 0,
      isAutoAdded: json['isAutoAdded'],
      isHalfdayHours: isHalfDay,
      isHalfDayManualOverride: isHalfDayManualOverride,
      overNightShift: json['overNightShift'],
      sessionId: json['sessionId'] ?? '',
      quantity: json['quantity'] is String
          ? int.tryParse(json['quantity'])
          : json['quantity'],
      clientPreferredRate: json['clientPreferredRate'] is String
          ? num.tryParse(json['clientPreferredRate'])
          : json['clientPreferredRate'],
      clientNotes: json['clientNotes'],
      complexity: json['complexity'],
      mealPenalty: json['mealPenalty'],
      selectOption: json['selectOption'],
      ppeRequirements: json['PPE_Requirements'],
      additionalComments: json['additionalComments'],
      attire: json['attire'],
      notes: json['notes'],
      isDeleted: json['isDeleted'],
      isCaliforniaPositionDailyRate: json['isCaliforniaPositionDailyRate'],
      isGeneratedSow: json['isGeneratedSow'],
      isGeneratedPo: json['isGeneratedPo'],
      isPoAccepted: json['isPoAccepted'],
      isPoRejected: json['isPoRejected'],
      isPoLinkSend: json['isPoLinkSend'],
      isSowLinkSend: json['isSowLinkSend'],
      isPoAutoAccepted: json['isPoAutoAccepted'],
      isPORegenerated: json['isPORegenerated'],
      poReGenStatus: json['PoReGenStatus'],
      poReGenCount: json['POReGenCount'],
      isClientApproved: json['isClientApproved'],
      isClientReApproved: json['isClientReApproved'],
      isAutoAddedCrew: json['isAutoAddedCrew'],
      sId: json['_id'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      actualEnd: json['actualEnd'],
      actualStart: json['actualStart'],
      lastUpdatedBy: json['lastUpdatedBy'],
      contractorActualEnd: json['contractorActualEnd'],
      contractorActualStart: json['contractorActualStart'],
      contractorAfterFirstBreakIn: json['contractorAfterFirstBreakIn'],
      contractorAfterSecondBreakIn: json['contractorAfterSecondBreakIn'],
      contractorFirstBreak: json['contractorFirstBreak'],
      contractorSecondBreak: json['contractorSecondBreak'],
      isExpand: json['isExpand'] ?? false,
      positionData: json['positionData'] != null
          ? (json['positionData'] is Map<String, dynamic>
              ? EstimatePositionData.fromJson(json['positionData'])
              : (json['positionData'] is List &&
                      (json['positionData'] as List).isNotEmpty &&
                      (json['positionData'] as List).first
                          is Map<String, dynamic>
                  ? EstimatePositionData.fromJson(
                      (json['positionData'] as List).first)
                  : null))
          : null,
      contractorName: json['contractorName'],
      assignedByName: json['assignedByName'],
      preferredName: json['preferredName'],
      preferredname: json['preferredname'],
      userRole: json['userRole'], // ADD THIS
      outSourceContractorName: json['outSourceContractorName'], // ADD THIS
      assignedContractor: json['assignedContractor'] != null
          ? (json['assignedContractor'] is Map<String, dynamic>
              ? AssignedContractor.fromJson(json['assignedContractor'])
              : json['assignedContractor'] as String?)
          : null,
      isApproved: json['isApproved'] ?? false,
      isGustoApproved: json['isGustoApproved'] ?? false,
      contractorType: json['contractorType'],
      updatedContractorRate: json['updatedContractorRate'] is String
          ? num.tryParse(json['updatedContractorRate'])
          : json['updatedContractorRate'],
      totalAmount: json['totalAmount'] is String
          ? num.tryParse(json['totalAmount'])
          : json['totalAmount'],
      estimateAppliedRate: json['estimateAppliedRate'] is String
          ? num.tryParse(json['estimateAppliedRate']) ?? 0.0
          : json['estimateAppliedRate'] ?? 0.0,
      previousAppliedRate: json['estimateAppliedRate'] is String
          ? num.tryParse(json['estimateAppliedRate']) ?? 0.0
          : json['estimateAppliedRate'] ?? 0.0,
      assignedBy: json['assignedBy'] != null
          ? (json['assignedBy'] is Map<String, dynamic>
              ? AssignedBy.fromJson(json['assignedBy'])
              : json['assignedBy'] as String?)
          : null,
      reportedIssues: json['reportedIssues'] != null
          ? (json['reportedIssues'] as List<dynamic>)
              .map((e) => ReportedIssue.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
      reImbursement: json["reImbursement"] == null
          ? []
          : List<ReImbursement>.from(
              json["reImbursement"]!.map((x) => ReImbursement.fromJson(x)),
            ),
      savedBy: json['savedBy'] != null
          ? (json['savedBy'] as List<dynamic>)
              .map((e) => SavedBy.fromJson(e))
              .toList()
          : [],

      // NEW FIELDS
      positionDescription: json['positionDescription'] ?? '',
      positionBrief: json['positionBrief'] ?? '',
      equipmentRequired: json['equipmentRequired'] != null
          ? List<String>.from(json['equipmentRequired'])
          : [],
      tag: json['tag'] != null ? List<String>.from(json['tag']) : [],
      isActive: json['isActive'] ?? false,
      isFullDay: json['isFullDay'] ?? false,
      outSourceContractorId: json['outSourceContractorId'] != null
          ? (json['outSourceContractorId'] is Map<String, dynamic>
              ? OutSourceContractorId.fromJson(json['outSourceContractorId'])
              : json['outSourceContractorId'] as String?)
          : null,
      positionTermsId: json['positionTermsId'],
      totalSowAmount: json['totalSowAmount'] is String
          ? num.tryParse(json['totalSowAmount']) ?? 0
          : json['totalSowAmount'] ?? 0,
      positionOrder: json['positionOrder'] is String
          ? num.tryParse(json['positionOrder']) ?? 0
          : json['positionOrder'] ?? 0,
      californiaContractorRate: json['californiaContractorRate'] is String
          ? num.tryParse(json['californiaContractorRate']) ?? 0
          : json['californiaContractorRate'] ?? 0,
      SOWGenerationTime: json['SOWGenerationTime'],
      isPoDeduct: json['isPoDeduct'] ?? false,
      isOpportunitySent: json['isOpportunitySent'] ?? false,
      isCrewManuallyRemoved: json['isCrewManuallyRemoved'] ?? false,
      actualMidnightOT: json['actualMidnightOT'],
      contractorOT: json['contractorOT'],
      contractorDT: json['contractorDT'],
      contractorActualMidnightOT: json['contractorActualMidnightOT'],
      contractorMealPenalty: json['contractorMealPenalty'],
      contractorMealPenaltyHours: json['contractorMealPenaltyHours'],
      positionTerms: json['positionTerms'] != null
          ? (json['positionTerms'] is Map<String, dynamic>
              ? PositionTerms.fromJson(json['positionTerms'])
              : null)
          : null,
      isFreelanceEC: json['isFreelanceEC'] ?? false,
      isClientRateChanged: json['isClientRateChanged'] ?? false,
      // traveldayId: json['traveldayId'] != null
      //     ? (json['traveldayId'] is Map<String, dynamic>
      //         ? TravelDay.fromJson(json['traveldayId'])
      //         : json['traveldayId'] as String?)
      //     : null,
      traveldayDetails: json['traveldayId'] != null
          ? (json['traveldayId'] is Map<String, dynamic>
              ? TravelDayDetails.fromJson(json['traveldayId'])
              : (json['traveldayId'] is String
                  ? TravelDayDetails(id: json['traveldayId'])
                  : null))
          : null,
      contractor_actualStart: json['contractor_actualStart'],
      contractor_actualEnd: json['contractor_actualEnd'],
      contractor_firstBreak: json['contractor_firstBreak'],
      contractor_afterFirstBreakIn: json['contractor_afterFirstBreakIn'],
      contractor_secondBreak: json['contractor_secondBreak'],
      contractor_afterSecondBreakIn: json['contractor_afterSecondBreakIn'],

      latestPODocId: json['latestPODocId'] != null
          ? (json['latestPODocId'] is Map<String, dynamic>
              ? LatestPODocId.fromJson(json['latestPODocId'])
              : (json['latestPODocId'] is String
                  ? LatestPODocId(id: json['latestPODocId'])
                  : null))
          : null,

      isContractorRateChanged: json['isContractorRateChanged'],
      isClientDefaultRate: json['isClientDefaultRate'],
      isContractorDefaultRate: json['isContractorDefaultRate'],
      isContractorChanged: json['isContractorChanged'],
      isShiftEditedAfterPOSent: json['isShiftEditedAfterPOSent'],
    );
  }

  Map<String, dynamic> toJsonForCalculation() {
    return <String, dynamic>{
      'timeIn': timeIn,
      'timeOut': timeOut,
      'positionName': positionName,
      'startDate': startDate,
      '_id': sId,
      'firstBreak': firstBreak,
      'secondBreak': secondBreak,
      'afterFirstBreakIn': afterFirstBreakIn,
      'afterSecondBreakIn': afterSecondBreakIn,
      'oT': oT,
      'dT': dT,
      'actualEnd': actualEnd,
      'actualStart': actualStart,
      'previousAppliedRate': previousAppliedRate,
      'selectOption': selectOption,
      'numberOfHours': numberOfHours ?? 0,
      'updatedContractorRate': updatedContractorRate,
      'contractorRate': contractorRate,
      'estimateAppliedRate': estimateAppliedRate,
      'defaultRate': defaultRate,
      'isHalfdayHours': isHalfdayHours?.value,
      'isHalfDayManualOverride': isHalfDayManualOverride?.value,
    };
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'positionId': positionId,
      'positionName': positionName,
      'startDate': startDate,
      'timeIn': timeIn,
      'timeOut': timeOut,
      'numberOfHours': numberOfHours ?? 0,
      'quantity': quantity,
      'clientPreferredRate': clientPreferredRate,
      'clientNotes': clientNotes,
      'complexity': complexity,
      'selectOption': selectOption,
      'PPE_Requirements': ppeRequirements,
      'additionalComments': additionalComments,
      'attire': attire,
      'isDeleted': isDeleted,
      'mealPenaltyHours': mealPenaltyHours,
      'mealPenalty': mealPenalty,
      'firstBreak': firstBreak,
      'secondBreak': secondBreak,
      'afterFirstBreakIn': afterFirstBreakIn,
      'afterSecondBreakIn': afterSecondBreakIn,
      'oT': oT,
      'dT': dT,
      'defaultRate': defaultRate,
      'contractorRate': contractorRate,
      'isAutoAdded': isAutoAdded,
      'isHalfdayHours': isHalfdayHours?.value,
      'isHalfDayManualOverride': isHalfDayManualOverride?.value,
      'overNightShift': overNightShift,
      'sessionId': sessionId,
      'isGeneratedSow': isGeneratedSow,
      'isGeneratedPo': isGeneratedPo,
      'isPoAccepted': isPoAccepted,
      'isPoRejected': isPoRejected,
      'isPoLinkSend': isPoLinkSend,
      'isSowLinkSend': isSowLinkSend,
      'isPoAutoAccepted': isPoAutoAccepted,
      'isPORegenerated': isPORegenerated,
      'PoReGenStatus': poReGenStatus,
      'POReGenCount': poReGenCount,
      'isExpand': isExpand ?? false,
      'isClientApproved': isClientApproved,
      'isClientReApproved': isClientReApproved,
      'isAutoAddedCrew': isAutoAddedCrew,
      'isCaliforniaPositionDailyRate': isCaliforniaPositionDailyRate,
      '_id': sId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'actualEnd': actualEnd,
      'actualStart': actualStart,
      'lastUpdatedBy': lastUpdatedBy,
      'contractorActualEnd': contractorActualEnd,
      'contractorActualStart': contractorActualStart,
      'contractorAfterFirstBreakIn': contractorAfterFirstBreakIn,
      'contractorAfterSecondBreakIn': contractorAfterSecondBreakIn,
      'contractorFirstBreak': contractorFirstBreak,
      'contractorSecondBreak': contractorSecondBreak,
      'positionData': positionData,
      'assignedContractor': assignedContractor is AssignedContractor
          ? assignedContractor.toJson()
          : assignedContractor,
      'assignedBy': assignedBy?.toJson(),
      'contractorName': contractorName,
      'assignedByName': assignedByName,
      'preferredName': preferredName,
      'preferredname': preferredname,
      'userRole': userRole, // ADD THIS
      'outSourceContractorName': outSourceContractorName, // ADD THIS
      'isApproved': isApproved,
      'isGustoApproved': isGustoApproved,
      'contractorType': contractorType,
      'updatedContractorRate': updatedContractorRate,
      'totalAmount': totalAmount,
      'estimateAppliedRate': estimateAppliedRate,
      'previousAppliedRate': previousAppliedRate,
      'reportedIssues': reportedIssues!.isEmpty
          ? []
          : reportedIssues!.map((e) => e.toJson()).toList(),
      'reImbursement': reImbursement!.isEmpty
          ? []
          : reImbursement!.map((e) => e.toJson()).toList(),

      // NEW FIELDS
      'positionDescription': positionDescription,
      'positionBrief': positionBrief,
      'equipmentRequired': equipmentRequired,
      'tag': tag,
      'isActive': isActive,
      'isFullDay': isFullDay,
      'outSourceContractorId': outSourceContractorId is OutSourceContractorId
          ? outSourceContractorId.toJson()
          : outSourceContractorId,
      'positionTermsId': positionTermsId,
      'totalSowAmount': totalSowAmount,
      'positionOrder': positionOrder,
      'californiaContractorRate': californiaContractorRate,
      'SOWGenerationTime': SOWGenerationTime,
      'isPoDeduct': isPoDeduct,
      'isOpportunitySent': isOpportunitySent,
      'isCrewManuallyRemoved': isCrewManuallyRemoved,
      'actualMidnightOT': actualMidnightOT,
      'contractorOT': contractorOT,
      'contractorDT': contractorDT,
      'contractorActualMidnightOT': contractorActualMidnightOT,
      'contractorMealPenalty': contractorMealPenalty,
      'contractorMealPenaltyHours': contractorMealPenaltyHours,
      'positionTerms': positionTerms?.toJson(),
      'isFreelanceEC': isFreelanceEC ?? false,
      // 'traveldayId':
      //     traveldayId is TravelDay ? traveldayId.toJson() : traveldayId,
      'traveldayDetails': traveldayDetails?.toJson(),
      'contractor_actualStart': contractor_actualStart,
      'contractor_actualEnd': contractor_actualEnd,
      'contractor_firstBreak': contractor_firstBreak,
      'contractor_afterFirstBreakIn': contractor_afterFirstBreakIn,
      'contractor_secondBreak': contractor_secondBreak,
      'contractor_afterSecondBreakIn': contractor_afterSecondBreakIn,
      'isClientRateChanged': isClientRateChanged ?? false,
      'isBackupPosition': isBackupPosition ?? false,
      'isContractorRateChanged': isContractorRateChanged ?? false,
      'isClientDefaultRate': isClientDefaultRate ?? false,
      'isContractorDefaultRate': isContractorDefaultRate ?? false,
      'isContractorChanged': isContractorChanged ?? false,
      'isShiftEditedAfterPOSent': isShiftEditedAfterPOSent ?? false,

      'latestPODocId': latestPODocId?.toJson(),
    };

    return data;
  }

  String? getAssignedById() {
    if (assignedBy is String) {
      return assignedBy as String; // It's already an ID string
    } else if (assignedBy is AssignedBy) {
      return (assignedBy as AssignedBy).id; // Extract ID from object
    }
    return null;
  }
}

class TravelDay {
  String? id;
  String? travelDayType;
  int? numberOfDays;
  String? note;
  List<TravelDetail>? travelDetails;

  TravelDay({
    this.id,
    this.travelDayType,
    this.numberOfDays,
    this.note,
    this.travelDetails,
  });

  factory TravelDay.fromJson(Map<String, dynamic> json) {
    return TravelDay(
      id: json['_id'],
      travelDayType: json['travelDayType'],
      numberOfDays: json['numberOfDays'],
      note: json['note'],
      travelDetails: json['travelDetails'] != null
          ? (json['travelDetails'] as List)
              .map((e) => TravelDetail.fromJson(e))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'travelDayType': travelDayType,
      'numberOfDays': numberOfDays,
      'note': note,
      'travelDetails': travelDetails?.map((e) => e.toJson()).toList(),
    };
  }
}

class OutSourceContractorId {
  String? id;
  String? firstName;
  String? middleName;
  String? lastName;
  String? email;
  String? mobile;
  String? state;
  String? city;
  String? companyName;
  bool? isApproved;
  bool? isGustoApproved;
  String? contractorType;
  bool? isContractorFlagged;
  bool? isContractorRestricted;
  String? flaggedRemark;
  String? restrictedRemark;
  bool? isOnBoarding;
  String? preferredName;
  String? preferredname;
  String? abbreviatedCityName;
  String? abbreviatedStateName;
  bool? smsConsentStatusBySms;
  bool? smsPermissionStatus;
  bool? smsOptedOut;
  bool? isProvisionalContractor;
  String? profileId;
  String? workBookId;
  bool? isADPCompleted;
  bool? isActive;

  OutSourceContractorId({
    this.id,
    this.firstName,
    this.middleName,
    this.lastName,
    this.email,
    this.mobile,
    this.state,
    this.city,
    this.companyName,
    this.isApproved,
    this.isGustoApproved,
    this.contractorType,
    this.isContractorFlagged,
    this.isContractorRestricted,
    this.flaggedRemark,
    this.restrictedRemark,
    this.isOnBoarding,
    this.preferredName,
    this.preferredname,
    this.abbreviatedCityName,
    this.abbreviatedStateName,
    this.smsConsentStatusBySms,
    this.smsPermissionStatus,
    this.smsOptedOut,
    this.isProvisionalContractor,
    this.profileId,
    this.workBookId,
    this.isADPCompleted,
    this.isActive,
  });

  factory OutSourceContractorId.fromJson(Map<String, dynamic> json) {
    return OutSourceContractorId(
      id: json['_id'] as String?,
      firstName: json['firstName'] as String?,
      middleName: json['middleName'] as String?,
      lastName: json['lastName'] as String?,
      email: json['email'] as String?,
      mobile: json['mobile']?.toString(),
      state: json['state'] as String?,
      city: json['city'] as String?,
      companyName: json['companyName'] as String?,
      isApproved: json['isApproved'] as bool?,
      isGustoApproved: json['isGustoApproved'] as bool?,
      contractorType: json['contractorType'] as String?,
      isContractorFlagged: json['isContractorFlagged'] as bool?,
      isContractorRestricted: json['isContractorRestricted'] as bool? ?? false,
      flaggedRemark: json['flaggedRemark'] as String?,
      restrictedRemark: json['restrictedRemark'] as String?,
      isOnBoarding: json['isOnBoarding'] as bool?,
      preferredName: json['preferredName'] as String?,
      preferredname: json['preferredname'] as String?,
      abbreviatedCityName: json['abbreviatedCityName'] as String?,
      abbreviatedStateName: json['abbreviatedStateName'] as String?,
      smsConsentStatusBySms: json['smsConsentStatusBySms'] as bool? ?? false,
      smsPermissionStatus: json['smsPermissionStatus'] as bool? ?? false,
      smsOptedOut: json['smsOptedOut'] as bool? ?? false,
      isProvisionalContractor:
          json['isProvisionalContractor'] as bool? ?? false,
      profileId: json['profileId'] as String?,
      workBookId: json['workBookId'] as String?,
      isADPCompleted: json['isADPCompleted'] as bool?,
      isActive: json['isActive'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'middleName': middleName,
      'lastName': lastName,
      'email': email,
      'mobile': mobile,
      'state': state,
      'city': city,
      'companyName': companyName,
      'isApproved': isApproved,
      'isGustoApproved': isGustoApproved,
      'contractorType': contractorType,
      'isContractorFlagged': isContractorFlagged,
      'isContractorRestricted': isContractorRestricted,
      'flaggedRemark': flaggedRemark,
      'restrictedRemark': restrictedRemark,
      'isOnBoarding': isOnBoarding,
      'preferredName': preferredName,
      'preferredname': preferredname,
      'abbreviatedCityName': abbreviatedCityName,
      'abbreviatedStateName': abbreviatedStateName,
      'smsConsentStatusBySms': smsConsentStatusBySms,
      'smsPermissionStatus': smsPermissionStatus,
      'smsOptedOut': smsOptedOut,
      'isProvisionalContractor': isProvisionalContractor,
      'profileId': profileId,
      'workBookId': workBookId,
      'isADPCompleted': isADPCompleted,
      'isActive': isActive,
    };
  }
}

// NEW POSITION TERMS CLASS
class PositionTerms {
  String? sId;
  String? eventId;
  String? positionId;
  bool? contractorHourlyRate;
  bool? clientHourlyRate;
  bool? clientHalfDayInc;
  bool? contractorHalfDayInc;
  bool? termsForContractor;
  bool? termsForClient;
  PositionTermsUpdatedBy? positionTermsUpdatedBy;
  String? positionTermsUpdatedOn;
  int? iV;
  num? fullDayHours;
  num? halfDayHours;
  num? overTimeHours;

  PositionTerms({
    this.sId,
    this.eventId,
    this.positionId,
    this.contractorHourlyRate,
    this.clientHourlyRate,
    this.clientHalfDayInc,
    this.contractorHalfDayInc,
    this.termsForContractor,
    this.termsForClient,
    this.positionTermsUpdatedBy,
    this.positionTermsUpdatedOn,
    this.iV,
    this.fullDayHours,
    this.halfDayHours,
    this.overTimeHours,
  });

  factory PositionTerms.fromJson(Map<String, dynamic> json) {
    return PositionTerms(
      sId: json['_id'],
      eventId: json['eventId'],
      positionId: json['positionId'],
      contractorHourlyRate: json['contractorHourlyRate'],
      clientHourlyRate: json['clientHourlyRate'],
      clientHalfDayInc: json['clientHalfDayInc'],
      contractorHalfDayInc: json['contractorHalfDayInc'],
      termsForContractor: json['termsForContractor'],
      termsForClient: json['termsForClient'],
      positionTermsUpdatedBy: json['positionTermsUpdatedBy'] != null
          ? PositionTermsUpdatedBy.fromJson(json['positionTermsUpdatedBy'])
          : null,
      positionTermsUpdatedOn: json['positionTermsUpdatedOn'],
      iV: json['__v'] ?? 0,
      fullDayHours: json['fullDayHours'],
      halfDayHours: json['halfDayHours'],
      overTimeHours: json['overTimeHours'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': sId,
      'eventId': eventId,
      'positionId': positionId,
      'contractorHourlyRate': contractorHourlyRate,
      'clientHourlyRate': clientHourlyRate,
      'clientHalfDayInc': clientHalfDayInc,
      'contractorHalfDayInc': contractorHalfDayInc,
      'termsForContractor': termsForContractor,
      'termsForClient': termsForClient,
      'positionTermsUpdatedBy': positionTermsUpdatedBy?.toJson(),
      'positionTermsUpdatedOn': positionTermsUpdatedOn,
      '__v': iV,
      'fullDayHours': fullDayHours,
      'halfDayHours': halfDayHours,
      'overTimeHours': overTimeHours,
    };
  }
}

// NEW POSITION TERMS UPDATED BY CLASS
class PositionTermsUpdatedBy {
  String? userId;
  String? name;
  String? userRole;

  PositionTermsUpdatedBy({
    this.userId,
    this.name,
    this.userRole,
  });

  factory PositionTermsUpdatedBy.fromJson(Map<String, dynamic> json) {
    return PositionTermsUpdatedBy(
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

class PositionDataList {
  String? id;
  String? positionName;
  bool? isExpand;
  String? positionDescription;
  String? positionBrief;
  num? defaultRate;
  num? contractorRate;
  List<String>? equipmentRequired;
  List<String>? tag;
  bool? isActive;

  PositionDataList({
    this.id,
    this.positionName,
    this.positionDescription,
    this.positionBrief,
    this.defaultRate,
    this.contractorRate,
    this.equipmentRequired,
    this.tag,
    this.isExpand,
    this.isActive,
  });

  factory PositionDataList.fromJson(Map<String, dynamic> json) {
    return PositionDataList(
      id: json['_id'],
      positionName: json['positionName'],
      positionDescription: json['positionDescription'],
      positionBrief: json['positionBrief'],
      defaultRate: json['defaultRate'] ?? 0,
      contractorRate: json['contractorRate'] ?? 0,
      equipmentRequired: json['equipmentRequired'] != null
          ? List<String>.from(json['equipmentRequired'])
          : [],
      tag: json['tag'] != null ? List<String>.from(json['tag']) : [],
      isExpand: json['isExpand'] ?? false,
      isActive: json['isActive'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'positionName': positionName,
      'positionDescription': positionDescription,
      'positionBrief': positionBrief,
      'defaultRate': defaultRate,
      'contractorRate': contractorRate,
      'equipmentRequired': equipmentRequired,
      'tag': tag,
      'isActive': isActive,
    };
  }
}

class ReportedIssue {
  bool isIssueRaised;
  bool isIssueResolved;
  List<ContractorMessage> contractorMessages;
  List<dynamic> adminResponse;
  String id;

  ReportedIssue({
    required this.isIssueRaised,
    required this.isIssueResolved,
    required this.contractorMessages,
    required this.adminResponse,
    required this.id,
  });

  factory ReportedIssue.fromJson(Map<String, dynamic> json) {
    return ReportedIssue(
      isIssueRaised: json['isIssueRaised'] as bool,
      isIssueResolved: json['isIssueResolved'] as bool,
      contractorMessages: (json['contractorMessages'] as List<dynamic>)
          .map((e) => ContractorMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
      adminResponse: json['adminResponse'] as List<dynamic>,
      id: json['_id'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isIssueRaised': isIssueRaised,
      'isIssueResolved': isIssueResolved,
      'contractorMessages': contractorMessages.map((e) => e.toJson()).toList(),
      'adminResponse': adminResponse,
      '_id': id,
    };
  }
}

class SavedBy {
  String date;
  String name;
  String id;

  SavedBy({required this.date, required this.name, required this.id});

  factory SavedBy.fromJson(Map<String, dynamic> json) {
    return SavedBy(
      date: json['date'] as String,
      name: json['name'] as String,
      id: json['_id'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'date': date, 'name': name, '_id': id};
  }
}

class AssignedContractor {
  String id;
  String? firstName;
  String? middleName;
  String? lastName;
  String? abbreviatedStateName;
  String? abbreviatedCityName;

  String? companyName;
  String? preferredName;
  String? preferredname;
  String? email;
  String? mobile;
  String? state;
  String? city;
  bool? isApproved;
  bool? isContractorFlagged;
  bool? isContractorRestricted;
  String? flaggedRemark;
  String? restrictedRemark;
  bool? isGustoApproved;
  bool? isOnBoarding;
  String? contractorType;
  GustoApprovedBy? gustoApprovedBy;
  DateTime? gustoApprovedOn;
  String? mailingAddress;
  String? zipCode;

  bool? isProvisionalContractor;
  bool? isPersonalInformationAdded;
  bool? isRoleInformationAdded;

  bool? smsConsentStatusBySms;
  bool? smsPermissionStatus;
  bool? smsOptedOut;
  String? profileId;
  String? workBookId;
  bool? isAgreementAccepted;
  bool? isADPCompleted;
  bool? isActive;

  AssignedContractor({
    required this.id,
    this.firstName,
    this.middleName,
    this.preferredName,
    this.preferredname,
    this.abbreviatedStateName,
    this.abbreviatedCityName,
    this.lastName,
    this.email,
    this.mobile,
    this.state,
    this.city,
    this.companyName,
    this.isApproved,
    this.isContractorFlagged,
    this.isContractorRestricted,
    this.flaggedRemark,
    this.restrictedRemark,
    this.isGustoApproved,
    this.contractorType,
    this.gustoApprovedBy,
    this.gustoApprovedOn,
    this.isOnBoarding,
    this.mailingAddress,
    this.zipCode,
    this.smsConsentStatusBySms,
    this.smsPermissionStatus,
    this.smsOptedOut,
    this.isProvisionalContractor,
    this.isPersonalInformationAdded,
    this.isRoleInformationAdded,
    this.profileId,
    this.workBookId,
    this.isAgreementAccepted,
    this.isADPCompleted,
    this.isActive,
  });

  factory AssignedContractor.fromJson(Map<String, dynamic> json) =>
      AssignedContractor(
        id: json["_id"] ?? '',
        firstName: json["firstName"] ?? '',
        middleName: json["middleName"] ?? '',
        abbreviatedStateName: json["abbreviatedStateName"] ?? '',
        abbreviatedCityName: json["abbreviatedCityName"] ?? '',
        preferredName: json["preferredName"] ?? '',
        preferredname: json["preferredname"] ?? '',
        lastName: json["lastName"] ?? '',
        email: json["email"] ?? '',
        mobile: json["mobile"] ?? '',
        state: json["state"] ?? '',
        city: json["city"],
        companyName: json["companyName"],
        isApproved: json["isApproved"] ?? false,
        isContractorFlagged: json["isContractorFlagged"] ?? false,
        isContractorRestricted: json["isContractorRestricted"] ?? false,
        flaggedRemark: json["flaggedRemark"] ?? '',
        restrictedRemark: json["restrictedRemark"] ?? '',
        isGustoApproved: json["isGustoApproved"] ?? false,
        contractorType: json["contractorType"] ?? '',
        gustoApprovedBy: json["gustoApprovedBy"] != null
            ? GustoApprovedBy.fromJson(json["gustoApprovedBy"])
            : GustoApprovedBy(name: '', userId: ''),
        gustoApprovedOn: json["gustoApprovedOn"] != null
            ? _parseDateTime(json["gustoApprovedOn"]) // CHANGED THIS LINE
            : DateTime.now(),
        mailingAddress: json["mailingAddress"],
        isOnBoarding: json["isOnBoarding"],
        zipCode: json["zipCode"],
        smsConsentStatusBySms: json["smsConsentStatusBySms"] ?? false,
        smsPermissionStatus: json["smsPermissionStatus"] ?? false,
        smsOptedOut: json["smsOptedOut"] ?? false,
        isProvisionalContractor: json["isProvisionalContractor"] ?? false,
        isPersonalInformationAdded: json["isPersonalInformationAdded"],
        isRoleInformationAdded: json["isRoleInformationAdded"],
        profileId: json["profileId"] ?? '',
        workBookId: json["workBookId"] ?? '',
        isAgreementAccepted: json["isAgreementAccepted"] ?? false,
        isADPCompleted: json["isADPCompleted"] as bool?,
        isActive: json["isActive"] as bool?,
      );

  static DateTime _parseDateTime(dynamic dateValue) {
    if (dateValue is String) {
      // Check if it's a timestamp string
      if (RegExp(r'^\d+$').hasMatch(dateValue)) {
        try {
          int timestamp = int.parse(dateValue);
          return DateTime.fromMillisecondsSinceEpoch(timestamp);
        } catch (e) {
          return DateTime.now();
        }
      }
      // Try to parse as ISO string
      try {
        return DateTime.parse(dateValue);
      } catch (e) {
        return DateTime.now();
      }
    } else if (dateValue is int) {
      return DateTime.fromMillisecondsSinceEpoch(dateValue);
    }
    return DateTime.now();
  }

  Map<String, dynamic> toJson() => {
        "_id": id,
        "firstName": firstName,
        "middleName": middleName,
        "preferredName": preferredName,
        "preferredname": preferredname,
        "lastName": lastName,
        "companyName": companyName,
        "email": email,
        "mobile": mobile,
        "state": state,
        "city": city,
        "isApproved": isApproved,
        "isContractorFlagged": isContractorFlagged,
        "isContractorRestricted": isContractorRestricted,
        "flaggedRemark": flaggedRemark,
        "restrictedRemark": restrictedRemark,
        "isGustoApproved": isGustoApproved,
        "contractorType": contractorType,
        "gustoApprovedBy": gustoApprovedBy?.toJson(),
        "gustoApprovedOn": gustoApprovedOn?.toIso8601String(),
        "abbreviatedStateName": abbreviatedStateName,
        "abbreviatedCityName": abbreviatedCityName,
        "mailingAddress": mailingAddress,
        "isOnBoarding": isOnBoarding,
        "zipCode": zipCode,
        "smsConsentStatusBySms": smsConsentStatusBySms,
        "smsPermissionStatus": smsPermissionStatus,
        "smsOptedOut": smsOptedOut,
        "isProvisionalContractor": isProvisionalContractor,
        "profileId": profileId,
        "isAgreementAccepted": isAgreementAccepted,
        "isADPCompleted": isADPCompleted,
        "isActive": isActive,
      };
}

class GustoApprovedBy {
  String? name;
  String? userId;

  GustoApprovedBy({this.name, this.userId});

  factory GustoApprovedBy.fromJson(Map<String, dynamic> json) =>
      GustoApprovedBy(
        name: json["name"] ?? '',
        userId: json["userId"] ?? '',
      );

  Map<String, dynamic> toJson() => {"name": name, "userId": userId};
}

class AssignedBy {
  String fullName;
  String id;

  AssignedBy({required this.fullName, required this.id});

  factory AssignedBy.fromJson(Map<String, dynamic> json) {
    return AssignedBy(
      fullName: json['fullName'] as String,
      id: json['_id'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'fullName': fullName, '_id': id};
  }
}

class ContractorMessage {
  String message;
  DateTime raisedAt;
  String id;

  ContractorMessage({
    required this.message,
    required this.raisedAt,
    required this.id,
  });

  factory ContractorMessage.fromJson(Map<String, dynamic> json) {
    return ContractorMessage(
      message: json['message'] as String,
      raisedAt: DateTime.parse(json['raisedAt'] as String),
      id: json['_id'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'raisedAt': raisedAt.toIso8601String(),
      '_id': id,
    };
  }
}

class ReImbursement {
  String? reImbursementStatus;
  String? reImbursementType;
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
  String? rejectReason;
  String? reImbursementCategoryType;
  bool? reImburseAddInClientInvoice;

  ReImbursement({
    this.reImbursementStatus,
    this.reImbursementType,
    this.expanseDate,
    this.claimAmount,
    this.notes,
    this.parkingImage,
    this.gearDescription,
    this.explanation,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.approvedAmount,
    this.reImbursementCategoryType,
    this.rejectReason,
    this.reImburseAddInClientInvoice,
  });

  ReImbursement copyWith({
    String? reImbursementStatus,
    String? reImbursementType,
    String? expanseDate,
    int? claimAmount,
    String? notes,
    List<ParkingImage>? parkingImage,
    String? gearDescription,
    String? explanation,
    String? id,
    String? createdAt,
    String? updatedAt,
    int? approvedAmount,
    String? rejectReason,
    String? reImbursementCategoryType,
    bool? reImburseAddInClientInvoice,
  }) =>
      ReImbursement(
        reImbursementStatus: reImbursementStatus ?? this.reImbursementStatus,
        reImbursementType: reImbursementType ?? this.reImbursementType,
        expanseDate: expanseDate ?? this.expanseDate,
        claimAmount: claimAmount ?? this.claimAmount,
        notes: notes ?? this.notes,
        parkingImage: parkingImage ?? this.parkingImage,
        gearDescription: gearDescription ?? this.gearDescription,
        explanation: explanation ?? this.explanation,
        id: id ?? this.id,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        approvedAmount: approvedAmount ?? this.approvedAmount,
        rejectReason: rejectReason ?? this.rejectReason,
        reImbursementCategoryType:
            reImbursementCategoryType ?? this.reImbursementCategoryType,
        reImburseAddInClientInvoice:
            reImburseAddInClientInvoice ?? this.reImburseAddInClientInvoice,
      );

  factory ReImbursement.fromJson(Map<String, dynamic> json) => ReImbursement(
        reImbursementStatus: json["reImbursementStatus"],
        reImbursementType: json["reImbursementType"],
        expanseDate: json["expanseDate"],
        claimAmount: json["claimAmount"] ?? 0,
        notes: json["notes"],
        parkingImage: json["parkingImage"] == null
            ? []
            : List<ParkingImage>.from(
                json["parkingImage"]!.map((x) => ParkingImage.fromJson(x)),
              ),
        gearDescription: json["gearDescription"],
        explanation: json["explanation"],
        id: json["_id"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        approvedAmount: json["approvedAmount"] ?? 0,
        rejectReason: json["rejectReason"],
        reImbursementCategoryType: json["reImbursementCategoryType"],
        reImburseAddInClientInvoice: json["reImburseAddInClientInvoice"],
      );

  Map<String, dynamic> toJson() => {
        "reImbursementStatus": reImbursementStatus,
        "reImbursementType": reImbursementType,
        "expanseDate": expanseDate,
        "claimAmount": claimAmount,
        "notes": notes,
        "parkingImage": parkingImage == null
            ? []
            : List<dynamic>.from(parkingImage!.map((x) => x.toJson())),
        "gearDescription": gearDescription,
        "explanation": explanation,
        "_id": id,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "approvedAmount": approvedAmount,
        "rejectReason": rejectReason,
        "reImbursementCategoryType": reImbursementCategoryType,
      };
}

class ParkingImage {
  String? url;
  String? key;
  String? fileName;
  String? id;

  ParkingImage({this.url, this.key, this.fileName, this.id});

  ParkingImage copyWith({
    String? url,
    String? key,
    String? fileName,
    String? id,
  }) =>
      ParkingImage(
        url: url ?? this.url,
        key: key ?? this.key,
        fileName: fileName ?? this.fileName,
        id: id ?? this.id,
      );

  factory ParkingImage.fromJson(Map<String, dynamic> json) => ParkingImage(
        url: json["url"],
        key: json["key"],
        fileName: json["fileName"],
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "url": url,
        "key": key,
        "fileName": fileName,
        "_id": id,
      };
}

class TravelDayDetails {
  String? id;
  String? travelDayType;
  int? numberOfDays;
  String? note;
  List<TravelDetail>? travelDetails;

  TravelDayDetails({
    this.id,
    this.travelDayType,
    this.numberOfDays,
    this.note,
    this.travelDetails,
  });

  factory TravelDayDetails.fromJson(Map<String, dynamic> json) {
    return TravelDayDetails(
      id: json['_id'],
      travelDayType: json['travelDayType'],
      numberOfDays: json['numberOfDays'],
      note: json['note'],
      travelDetails: json['travelDetails'] != null
          ? (json['travelDetails'] as List)
              .map((e) => TravelDetail.fromJson(e))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'travelDayType': travelDayType,
      'numberOfDays': numberOfDays,
      'note': note,
      'travelDetails': travelDetails?.map((e) => e.toJson()).toList(),
    };
  }
}

class TravelDetail {
  String? id;
  String? date;
  String? rate;
  num? customRateValue;
  String? chargesAppliesTo;
  String? customRateType;

  TravelDetail({
    this.id,
    this.date,
    this.rate,
    this.customRateValue,
    this.chargesAppliesTo,
    this.customRateType,
  });

  factory TravelDetail.fromJson(Map<String, dynamic> json) {
    return TravelDetail(
      id: json['_id'],
      date: json['date'],
      rate: json['rate'],
      customRateValue: json['customRateValue'],
      chargesAppliesTo: json['chargesAppliesTo'],
      customRateType: json['customRateType'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'date': date,
      'rate': rate,
      'customRateValue': customRateValue,
      'chargesAppliesTo': chargesAppliesTo,
      'customRateType': customRateType,
    };
  }
}
