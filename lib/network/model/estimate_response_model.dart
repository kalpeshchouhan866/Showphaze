import 'package:get/get_rx/src/rx_types/rx_types.dart';

import 'new_request_details_position_list.dart';

class EstimateResponse {
  final String? configId;
  final Estimate? estimate;

  EstimateResponse({
    this.configId,
    this.estimate,
  });

  factory EstimateResponse.fromJson(Map<String, dynamic> json) {
    return EstimateResponse(
      configId: json['configId'] as String?,
      estimate:
          json['estimate'] != null ? Estimate.fromJson(json['estimate']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'configId': configId,
      'estimate': estimate?.toJson(),
    };
  }
}

class Estimate {
  final String? id;
  final String? eventId;
  final List<EstimateItem>? estimate;
  final num? estimatedProfit;
  final num? grandTotalEstimate;
  final Tax? tax;
  final Terms? terms;
  final Configurations? configurations;
  final ContactInformation? contactInformation;
  final List<EstimateSession>? sessions;
  final bool? isEstimateApproved;
  final bool? isRevisedEstimateGenerated;
  final bool? approved;
  final bool? clientApproved;
  final EstimateGeneratedBy? estimateGeneratedBy;
  final String? estimateGeneratedAt;
  final List<ConfigurationId>? configurationIds;
  final String? estimateNumber;
  final String? poNumber;
  final String? createdAt;
  final String? updatedAt;
  final int? v;
  final dynamic estimateApprovedAt;
  final EstimateApprovedBy? estimateApprovedBy;
  final List<NonTaxableCharge>? nonTaxableCharges;

  Estimate({
    this.id,
    this.eventId,
    this.estimate,
    this.estimatedProfit,
    this.grandTotalEstimate,
    this.tax,
    this.terms,
    this.configurations,
    this.contactInformation,
    this.sessions,
    this.isEstimateApproved,
    this.isRevisedEstimateGenerated,
    this.approved,
    this.clientApproved,
    this.estimateGeneratedBy,
    this.estimateGeneratedAt,
    this.configurationIds,
    this.estimateNumber,
    this.poNumber,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.estimateApprovedAt,
    this.estimateApprovedBy,
    this.nonTaxableCharges,
  });

  factory Estimate.fromJson(Map<String, dynamic> json) {
    return Estimate(
      id: json['_id'] as String?,
      eventId: json['eventId'] as String?,
      estimate: json['estimate'] != null
          ? (json['estimate'] as List)
              .map((e) => EstimateItem.fromJson(e))
              .toList()
          : null,
      estimatedProfit: json['estimatedProfit'] as num?,
      grandTotalEstimate: json['grandTotalEstimate'] as num?,
      tax: json['tax'] != null ? Tax.fromJson(json['tax']) : null,
      terms:
          json['terms'] != null ? Terms.fromJson(json['terms'], false) : null,
      configurations: json['configurations'] != null
          ? Configurations.fromJson(json['configurations'])
          : null,
      contactInformation: json['contactInformation'] != null
          ? ContactInformation.fromJson(json['contactInformation'])
          : null,
      sessions: json['sessions'] != null
          ? (json['sessions'] as List)
              .map((e) => EstimateSession.fromJson(e))
              .toList()
          : null,
      isEstimateApproved: json['isEstimateApproved'] as bool?,
      isRevisedEstimateGenerated: json['isRevisedEstimateGenerated'] as bool?,
      approved: json['approved'] as bool?,
      clientApproved: json['clientApproved'] as bool?,
      estimateGeneratedBy: json['estimateGeneratedBy'] != null
          ? EstimateGeneratedBy.fromJson(json['estimateGeneratedBy'])
          : null,
      estimateGeneratedAt: json['estimateGeneratedAt'] as String?,
      configurationIds: json['configurationIds'] != null
          ? (json['configurationIds'] as List)
              .map((e) => ConfigurationId.fromJson(e))
              .toList()
          : null,
      estimateNumber: json['estimateNumber'] as String?,
      poNumber: json['PONumber'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      v: json['__v'] as int?,
      estimateApprovedAt: json['estimateApprovedAt'],
      estimateApprovedBy: json['estimateApprovedBy'] != null
          ? EstimateApprovedBy.fromJson(json['estimateApprovedBy'])
          : null,
      nonTaxableCharges: json['nonTaxableCharges'] != null
          ? (json['nonTaxableCharges'] as List)
              .map((e) => NonTaxableCharge.fromJson(e))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'eventId': eventId,
      'estimate': estimate?.map((e) => e.toJson()).toList(),
      'estimatedProfit': estimatedProfit,
      'grandTotalEstimate': grandTotalEstimate,
      'tax': tax?.toJson(),
      'terms': terms?.toJson(),
      'configurations': configurations?.toJson(),
      'contactInformation': contactInformation?.toJson(),
      'sessions': sessions?.map((e) => e.toJson()).toList(),
      'isEstimateApproved': isEstimateApproved,
      'isRevisedEstimateGenerated': isRevisedEstimateGenerated,
      'approved': approved,
      'clientApproved': clientApproved,
      'estimateGeneratedBy': estimateGeneratedBy?.toJson(),
      'estimateGeneratedAt': estimateGeneratedAt,
      'configurationIds': configurationIds?.map((e) => e.toJson()).toList(),
      'estimateNumber': estimateNumber,
      'PONumber': poNumber,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': v,
      'estimateApprovedAt': estimateApprovedAt,
      'estimateApprovedBy': estimateApprovedBy?.toJson(),
      'nonTaxableCharges': nonTaxableCharges?.map((e) => e.toJson()).toList(),
    };
  }
}

class NonTaxableCharge {
  final String? id;
  final String? contractorId;
  final String nonTaxableCategoryType;
  final String? nonTaxableDate;
  final double nonTaxableAmount;
  final String? nonTaxableNotes;
  final String? type;

  NonTaxableCharge({
    this.id,
    this.contractorId,
    required this.nonTaxableCategoryType,
    this.nonTaxableDate,
    required this.nonTaxableAmount,
    this.nonTaxableNotes,
    this.type,
  });

  factory NonTaxableCharge.fromJson(Map<String, dynamic> json) {
    return NonTaxableCharge(
      id: json['_id'] as String?,
      contractorId: json['contractorId'] as String?,
      nonTaxableCategoryType: json['nonTaxableCategoryType'] as String? ?? '',
      nonTaxableDate: json['nonTaxableDate'] as String?,
      nonTaxableAmount: (json['nonTaxableAmount'] as num?)?.toDouble() ?? 0.0,
      nonTaxableNotes: json['nonTaxableNotes'] as String?,
      type: json['type'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'contractorId': contractorId,
      'nonTaxableCategoryType': nonTaxableCategoryType,
      'nonTaxableDate': nonTaxableDate,
      'nonTaxableAmount': nonTaxableAmount,
      'nonTaxableNotes': nonTaxableNotes,
      'type': type,
    };
  }
}

class EstimateItem {
  final String? sessionId;
  final num? estimateSession;
  final String? id;

  EstimateItem({
    this.sessionId,
    this.estimateSession,
    this.id,
  });

  factory EstimateItem.fromJson(Map<String, dynamic> json) {
    return EstimateItem(
      sessionId: json['sessionId'] as String?,
      estimateSession: json['estimateSession'] as num?,
      id: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sessionId': sessionId,
      'estimateSession': estimateSession,
      '_id': id,
    };
  }
}

class Tax {
  final String? taxName;
  final int? taxValue;

  Tax({
    this.taxName,
    this.taxValue,
  });

  factory Tax.fromJson(Map<String, dynamic> json) {
    return Tax(
      taxName: json['taxName'] as String?,
      taxValue: json['taxValue'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taxName': taxName,
      'taxValue': taxValue,
    };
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

class Configurations {
  final String? id;
  final int? indexNumber;
  String? estimateName;
  final List<String>? sessionId;
  final bool? isEstimateSubmitted;
  final bool? isEstimateApproved;
  final bool? isEstimateRevised;
  final bool? isEstimateRejected;
  final bool? isMasterConfig;
  final EstimateConfigured? estimateConfigured;
  final String? poNumber;
  final String? configurationId;

  Configurations({
    this.id,
    this.indexNumber,
    this.estimateName,
    this.sessionId,
    this.isEstimateSubmitted,
    this.isEstimateApproved,
    this.isEstimateRevised,
    this.isEstimateRejected,
    this.isMasterConfig,
    this.estimateConfigured,
    this.poNumber,
    this.configurationId,
  });

  factory Configurations.fromJson(Map<String, dynamic> json) {
    return Configurations(
      id: json['id'] as String?,
      indexNumber: json['indexNumber'] as int?,
      estimateName: json['estimateName'] as String?,
      sessionId: json['sessionId'] != null
          ? (json['sessionId'] as List).map((e) => e as String).toList()
          : null,
      isEstimateSubmitted: json['isEstimateSubmitted'] as bool?,
      isEstimateApproved: json['isEstimateApproved'] as bool?,
      isEstimateRevised: json['isEstimateRevised'] as bool?,
      isEstimateRejected: json['isEstimateRejected'] as bool?,
      isMasterConfig: json['isMasterConfig'] as bool?,
      estimateConfigured: json['estimateConfigured'] != null
          ? EstimateConfigured.fromJson(json['estimateConfigured'])
          : null,
      poNumber: json['PONumber'] as String?,
      configurationId: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'indexNumber': indexNumber,
      'estimateName': estimateName,
      'sessionId': sessionId,
      'isEstimateSubmitted': isEstimateSubmitted,
      'isEstimateApproved': isEstimateApproved,
      'isEstimateRevised': isEstimateRevised,
      'isEstimateRejected': isEstimateRejected,
      'isMasterConfig': isMasterConfig,
      'estimateConfigured': estimateConfigured?.toJson(),
      'PONumber': poNumber,
      '_id': configurationId,
    };
  }
}

class EstimateConfigured {
  final String? userId;
  final String? userRole;
  final String? name;

  EstimateConfigured({
    this.userId,
    this.userRole,
    this.name,
  });

  factory EstimateConfigured.fromJson(Map<String, dynamic> json) {
    return EstimateConfigured(
      userId: json['userId'] as String?,
      userRole: json['userRole'] as String?,
      name: json['name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userRole': userRole,
      'name': name,
    };
  }
}

class ContactInformation {
  final String? firstName;
  final String? lastName;
  final String? mobile;
  final String? email;
  final String? company;
  final bool? isDeleted;

  ContactInformation({
    this.firstName,
    this.lastName,
    this.mobile,
    this.email,
    this.company,
    this.isDeleted,
  });

  factory ContactInformation.fromJson(Map<String, dynamic> json) {
    return ContactInformation(
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      mobile: json['mobile'] as String?,
      email: json['email'] as String?,
      company: json['company'] as String?,
      isDeleted: json['isDeleted'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'mobile': mobile,
      'email': email,
      'company': company,
      'isDeleted': isDeleted,
    };
  }
}

class EstimateSession {
  final String? id;
  final String? sessionName;
  final String? sessionStart;
  final String? sessionEnd;
  final String? sessionContactPoint;
  final String? mobile;
  final bool? isDeleted;
  final List<PositionsDetails>? positions;
  final String? sessionId;

  EstimateSession({
    this.id,
    this.sessionName,
    this.sessionStart,
    this.sessionEnd,
    this.sessionContactPoint,
    this.mobile,
    this.isDeleted,
    this.positions,
    this.sessionId,
  });

  factory EstimateSession.fromJson(Map<String, dynamic> json) {
    return EstimateSession(
      id: json['Id'] as String?,
      sessionName: json['sessionName'] as String?,
      sessionStart: json['sessionStart'] as String?,
      sessionEnd: json['sessionEnd'] as String?,
      sessionContactPoint: json['sessionContactPoint'] as String?,
      mobile: json['mobile'] as String?,
      isDeleted: json['isDeleted'] as bool?,
      positions: json['positions'] != null
          ? (json['positions'] as List)
              .map((e) => PositionsDetails.fromJson(e))
              .toList()
          : null,
      sessionId: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'sessionName': sessionName,
      'sessionStart': sessionStart,
      'sessionEnd': sessionEnd,
      'sessionContactPoint': sessionContactPoint,
      'mobile': mobile,
      'isDeleted': isDeleted,
      'positions': positions?.map((e) => e.toJson()).toList(),
      '_id': sessionId,
    };
  }
}

// class EstimatePosition {
//   final String? assignedContractor; // Added
//   final String? assignedBy; // Added
//   final String? actualStart; // Added
//   final String? firstBreak; // Added
//   final String? afterFirstBreakIn; // Added
//   final dynamic secondBreak; // Added
//   final dynamic afterSecondBreakIn; // Added
//   final String? actualEnd; // Added
//   final String? mealPenalty; // Added
//   final dynamic updatedContractorRate; // Added
//   final dynamic totalAmount; // Added
//   final String? overNightShift;

//   final String? positionId;
//   final String? id;
//   final String? positionName;
//   final String? startDate;
//   final String? timeIn;
//   final String? timeOut;
//   final int? quantity;
//   final String? complexity;
//   final String? selectOption;
//   final String? ppeRequirements;
//   final String? additionalComments;
//   final String? attire;
//   final bool? isDeleted;
//   final dynamic ot;
//   final dynamic dt;
//   final num? estimateAppliedRate;
//   final dynamic numberOfHours;
//   final RxBool? isHalfdayHours;
//   final RxBool? isHalfDayManualOverride;
//   final List<dynamic>? reportedIssues;
//   final EstimatePositionData? positionData;
//   final String? positionDataId;
//   final String? createdAt;
//   final String? updatedAt;
//   PositionTerms? positionTerms;

//   EstimatePosition({
//     this.assignedContractor, // Added
//     this.assignedBy, // Added
//     this.actualStart, // Added
//     this.firstBreak, // Added
//     this.afterFirstBreakIn, // Added
//     this.secondBreak, // Added
//     this.afterSecondBreakIn, // Added
//     this.actualEnd, // Added
//     this.mealPenalty, // Added
//     this.updatedContractorRate, // Added
//     this.totalAmount, // Added
//     this.overNightShift, // Added

//     this.positionId,
//     this.id,
//     this.positionName,
//     this.startDate,
//     this.timeIn,
//     this.timeOut,
//     this.quantity,
//     this.complexity,
//     this.selectOption,
//     this.ppeRequirements,
//     this.additionalComments,
//     this.attire,
//     this.isDeleted,
//     this.ot,
//     this.dt,
//     this.estimateAppliedRate,
//     this.numberOfHours,
//     this.isHalfdayHours,
//     this.isHalfDayManualOverride,
//     this.reportedIssues,
//     this.positionData,
//     this.positionDataId,
//     this.createdAt,
//     this.updatedAt,
//     this.positionTerms,
//   });

//   factory EstimatePosition.fromJson(Map<String, dynamic> json) {
//     return EstimatePosition(
//       assignedContractor: json['assignedContractor'],
//       assignedBy: json['assignedBy'],
//       actualStart: json['actualStart'],
//       firstBreak: json['firstBreak'],
//       afterFirstBreakIn: json['afterFirstBreakIn'],
//       secondBreak: json['secondBreak'],
//       afterSecondBreakIn: json['afterSecondBreakIn'],
//       actualEnd: json['actualEnd'],
//       mealPenalty: json['mealPenalty'],
//       updatedContractorRate: json['updatedContractorRate'],
//       totalAmount: json['totalAmount'],
//       overNightShift: json['overNightShift'], // Added

//       positionId: json['positionId'],
//       id: json['Id'],
//       positionName: json['positionName'],
//       startDate: json['startDate'],
//       timeIn: json['timeIn'],
//       timeOut: json['timeOut'],
//       quantity: json['quantity'],
//       complexity: json['complexity'],
//       selectOption: json['selectOption'],
//       ppeRequirements: json['PPE_Requirements'],
//       additionalComments: json['additionalComments'],
//       attire: json['attire'],
//       isDeleted: json['isDeleted'],
//       ot: json['oT'],
//       dt: json['dT'],
//       estimateAppliedRate: json['estimateAppliedRate'],
//       numberOfHours: json['numberOfHours'],
//       isHalfdayHours: RxBool(json['isHalfdayHours'] ?? false),
//       isHalfDayManualOverride: RxBool(
//       json['isHalfDayManualOverride'] ?? false,
//     ),
//       reportedIssues: json['reportedIssues'] != null
//           ? List<dynamic>.from(json['reportedIssues'])
//           : null,
//       positionData: json['positionData'] != null
//           ? EstimatePositionData.fromJson(json['positionData'])
//           : null,
//       positionDataId: json['_id'],
//       createdAt: json['createdAt'],
//       updatedAt: json['updatedAt'],
//        positionTerms: json['positionTerms'] != null
//           ? PositionTerms.fromJson(json['positionTerms'])
//           : null,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'assignedContractor': assignedContractor,
//       'assignedBy': assignedBy,
//       'actualStart': actualStart,
//       'firstBreak': firstBreak,
//       'afterFirstBreakIn': afterFirstBreakIn,
//       'secondBreak': secondBreak,
//       'afterSecondBreakIn': afterSecondBreakIn,
//       'actualEnd': actualEnd,
//       'mealPenalty': mealPenalty,
//       'updatedContractorRate': updatedContractorRate,
//       'totalAmount': totalAmount,
//       'overNightShift': overNightShift, // Added

//       'positionId': positionId,
//       'Id': id,
//       'positionName': positionName,
//       'startDate': startDate,
//       'timeIn': timeIn,
//       'timeOut': timeOut,
//       'quantity': quantity,
//       'complexity': complexity,
//       'selectOption': selectOption,
//       'PPE_Requirements': ppeRequirements,
//       'additionalComments': additionalComments,
//       'attire': attire,
//       'isDeleted': isDeleted,
//       'oT': ot,
//       'dT': dt,
//       'estimateAppliedRate': estimateAppliedRate,
//       'numberOfHours': numberOfHours,
//       'isHalfdayHours': isHalfdayHours,
//       'isHalfDayManualOverride': isHalfDayManualOverride,
//       'reportedIssues': reportedIssues,
//       'positionData': positionData?.toJson(),
//       '_id': positionDataId,
//       'createdAt': createdAt,
//       'updatedAt': updatedAt,
//        'positionTerms': positionTerms?.toJson(),
//     };
//   }
// }

class EstimatePositionData {
  final String? id;
  final String? positionName;
  final String? positionDescription;
  final String? positionBrief;
  final List<String>? equipmentRequired;
  final List<String>? tag;
  final num? defaultRate;
  final num? contractorRate;
  final num? contractorCount;
  final bool? isActive;
  final bool? isTeamLead;
  final bool? isDeleted;
  final bool? isFullDay;

  EstimatePositionData({
    this.id,
    this.positionName,
    this.positionDescription,
    this.positionBrief,
    this.equipmentRequired,
    this.tag,
    this.defaultRate,
    this.contractorRate,
    this.contractorCount,
    this.isActive,
    this.isTeamLead,
    this.isDeleted,
    this.isFullDay,
  });

  factory EstimatePositionData.fromJson(Map<String, dynamic> json) {
    return EstimatePositionData(
      id: json['id'] as String?,
      positionName: json['positionName'] as String?,
      positionDescription: json['positionDescription'] as String?,
      positionBrief: json['positionBrief'] as String?,
      equipmentRequired: json['equipmentRequired'] != null
          ? (json['equipmentRequired'] as List).map((e) => e as String).toList()
          : null,
      tag: json['tag'] != null
          ? (json['tag'] as List).map((e) => e as String).toList()
          : null,
      defaultRate: json['defaultRate'],
      contractorRate: json['contractorRate'],
      contractorCount: json['contractorCount'],
      isActive: json['isActive'] as bool?,
      isTeamLead: json['isTeamLead'] as bool?,
      isDeleted: json['isDeleted'] as bool?,
      isFullDay: json['isFullDay'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'positionName': positionName,
      'positionDescription': positionDescription,
      'positionBrief': positionBrief,
      'equipmentRequired': equipmentRequired,
      'tag': tag,
      'defaultRate': defaultRate,
      'contractorRate': contractorRate,
      'contractorCount': contractorCount,
      'isActive': isActive,
      'isTeamLead': isTeamLead,
      'isDeleted': isDeleted,
      'isFullDay': isFullDay,
    };
  }
}

class EstimateGeneratedBy {
  final String? userId;
  final String? userRole;
  final String? name;

  EstimateGeneratedBy({
    this.userId,
    this.userRole,
    this.name,
  });

  factory EstimateGeneratedBy.fromJson(Map<String, dynamic> json) {
    return EstimateGeneratedBy(
      userId: json['userId'] as String?,
      userRole: json['userRole'] as String?,
      name: json['name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userRole': userRole,
      'name': name,
    };
  }
}

class ConfigurationId {
  final String? id;
  final String? configurationId;

  ConfigurationId({
    this.id,
    this.configurationId,
  });

  factory ConfigurationId.fromJson(Map<String, dynamic> json) {
    return ConfigurationId(
      id: json['id'] as String?,
      configurationId: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      '_id': configurationId,
    };
  }
}

class EstimateApprovedBy {
  final String? userId;
  final String? name;
  final String? userRole;

  EstimateApprovedBy({
    this.userId,
    this.name,
    this.userRole,
  });

  factory EstimateApprovedBy.fromJson(Map<String, dynamic> json) {
    return EstimateApprovedBy(
      userId: json['userId'] as String?,
      name: json['name'] as String?,
      userRole: json['userRole'] as String?,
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
