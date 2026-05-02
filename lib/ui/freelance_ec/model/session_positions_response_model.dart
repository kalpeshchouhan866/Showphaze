class SessionPositionsResponse {
  int? status;
  String? message;
  bool? success;
  SessionPositionsData? data;

  SessionPositionsResponse({
    this.status,
    this.message,
    this.success,
    this.data,
  });

  factory SessionPositionsResponse.fromJson(Map<String, dynamic> json) {
    return SessionPositionsResponse(
      status: json['status'],
      message: json['message'],
      success: json['success'],
      data: json['data'] != null
          ? SessionPositionsData.fromJson(json['data'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'success': success,
      'data': data?.toJson(),
    };
  }
}

class SessionPositionsData {
  List<SessionPosition>? positions;
  int? totalPositionsCount;
  int? shiftCount;
  int? totalPositionsCountWithoutBackup;
  int? shiftCountWithoutBackup;

  SessionPositionsData({
    this.positions,
    this.totalPositionsCount,
    this.shiftCount,
    this.totalPositionsCountWithoutBackup,
    this.shiftCountWithoutBackup,
  });

  factory SessionPositionsData.fromJson(Map<String, dynamic> json) {
    return SessionPositionsData(
      positions: json['positions'] != null
          ? (json['positions'] as List)
              .map((e) => SessionPosition.fromJson(e))
              .toList()
          : null,
      totalPositionsCount: json['totalPositionsCount'],
      shiftCount: json['shiftCount'],
      totalPositionsCountWithoutBackup:
          json['totalPositionsCountWithoutBackup'],
      shiftCountWithoutBackup: json['shiftCountWithoutBackup'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'positions': positions?.map((e) => e.toJson()).toList(),
      'totalPositionsCount': totalPositionsCount,
      'shiftCount': shiftCount,
      'totalPositionsCountWithoutBackup': totalPositionsCountWithoutBackup,
      'shiftCountWithoutBackup': shiftCountWithoutBackup,
    };
  }
}

class SessionPosition {
  String? sId;
  String? profileId;
  String? workBookId;
  String? assignedContractor;
  dynamic outSourceContractorId;
  String? positionId;
  String? positionName;
  String? startDate;
  String? timeIn;
  String? timeOut;
  int? quantity;
  String? complexity;
  String? selectOption;
  String? ppeRequirements;
  String? additionalComments;
  String? attire;
  String? assignedBy;
  bool? isDeleted;
  num? estimateAppliedRate;
  num? updatedContractorRate;
  bool? isGeneratedSow;
  bool? isGeneratedPo;
  bool? isPoDeduct;
  bool? isPoAccepted;
  bool? isPoRejected;
  List<dynamic>? reportedIssues;
  String? lastUpdatedBy;
  bool? isPoLinkSend;
  bool? isSowLinkSend;
  bool? isPoAutoAccepted;
  bool? isPORegenerated;
  String? poReGenStatus;
  int? poReGenCount;
  List<dynamic>? reImbursement;
  bool? isClientApproved;
  bool? isClientReApproved;
  bool? isAutoAddedCrew;
  List<dynamic>? savedBy;
  bool? overNightShift;
  bool? isOpportunitySent;
  num? numberOfHours;
  bool? isHalfdayHours;
  bool? isHalfDayManualOverride;
  bool? isCrewManuallyRemoved;
  bool? isCaliforniaPositionDailyRate;
  String? contractorActualStart;
  String? contractorFirstBreak;
  String? contractorAfterFirstBreakIn;
  String? contractorSecondBreak;
  String? contractorAfterSecondBreakIn;
  String? contractorActualEnd;
  String? contractorOT;
  String? contractorDT;
  String? contractorActualMidnightOT;
  String? contractorMealPenalty;
  String? contractorMealPenaltyHours;
  dynamic latestPODocId;
  bool? isFreelanceEC;
  num? positionOrder;
  bool? isBackupPosition;
  String? clientAppliedRateUpdateAt;
  bool? isClientRateChanged;
  bool? isContractorRateChanged;
  bool? isClientDefaultRate;
  bool? isContractorDefaultRate;
  String? createdAt;
  String? updatedAt;
  PositionDataInfo? positionData;
  String? contractorName;
  String? assignedByName;
  String? middleName;
  bool? isApproved;
  bool? isADPCompleted;
  bool? isActive;
  String? contractorType;
  bool? isAgreementAccepted;
  bool? isGustoApproved;
  String? gustoApprovedOn;
  GustoApprovedByInfo? gustoApprovedBy;
  String? email;
  String? mobile;
  String? state;
  String? city;
  String? zipCode;
  String? userRole;
  String? mailingAddress;
  String? sowUrl;
  String? preferredName;
  String? preferredname;
  bool? isContractorFlagged;
  bool? isContractorRestricted;
  bool? smsPermissionStatus;
  bool? smsConsentStatusBySms;
  bool? smsOptedOut;
  bool? isOnBoarding;
  String? outSourceContractorName;
  String? outSourcePreferredName;
  String? outSourcePreferredname;
  bool? isPersonalInformationAdded;
  bool? isRoleInformationAdded;
  String? outSourceEmail;

  String? outSourceMobile;
  String? outSourceContractorType;
  String? companyName;
  num? californiaContractorRate;
  String? flaggedRemark;
  String? restrictedRemark;

  SessionPosition({
    this.sId,
    this.profileId,
    this.workBookId,
    this.assignedContractor,
    this.outSourceContractorId,
    this.positionId,
    this.positionName,
    this.startDate,
    this.timeIn,
    this.timeOut,
    this.quantity,
    this.complexity,
    this.selectOption,
    this.ppeRequirements,
    this.additionalComments,
    this.attire,
    this.assignedBy,
    this.isDeleted,
    this.estimateAppliedRate,
    this.updatedContractorRate,
    this.isGeneratedSow,
    this.isGeneratedPo,
    this.isPoDeduct,
    this.isPoAccepted,
    this.isPoRejected,
    this.reportedIssues,
    this.lastUpdatedBy,
    this.isPoLinkSend,
    this.isSowLinkSend,
    this.isPoAutoAccepted,
    this.isPORegenerated,
    this.poReGenStatus,
    this.poReGenCount,
    this.reImbursement,
    this.isClientApproved,
    this.isClientReApproved,
    this.isAutoAddedCrew,
    this.savedBy,
    this.overNightShift,
    this.isOpportunitySent,
    this.numberOfHours,
    this.isHalfdayHours,
    this.isHalfDayManualOverride,
    this.isCrewManuallyRemoved,
    this.isCaliforniaPositionDailyRate,
    this.contractorActualStart,
    this.contractorFirstBreak,
    this.contractorAfterFirstBreakIn,
    this.contractorSecondBreak,
    this.contractorAfterSecondBreakIn,
    this.contractorActualEnd,
    this.contractorOT,
    this.contractorDT,
    this.contractorActualMidnightOT,
    this.contractorMealPenalty,
    this.contractorMealPenaltyHours,
    this.latestPODocId,
    this.isFreelanceEC,
    this.positionOrder,
    this.isBackupPosition,
    this.clientAppliedRateUpdateAt,
    this.isClientRateChanged,
    this.isContractorRateChanged,
    this.isClientDefaultRate,
    this.isContractorDefaultRate,
    this.createdAt,
    this.updatedAt,
    this.positionData,
    this.contractorName,
    this.assignedByName,
    this.middleName,
    this.isApproved,
    this.isADPCompleted,
    this.isActive,
    this.contractorType,
    this.isAgreementAccepted,
    this.isGustoApproved,
    this.gustoApprovedOn,
    this.gustoApprovedBy,
    this.email,
    this.mobile,
    this.state,
    this.city,
    this.zipCode,
    this.userRole,
    this.mailingAddress,
    this.sowUrl,
    this.preferredName,
    this.preferredname,
    this.isContractorFlagged,
    this.isContractorRestricted,
    this.smsPermissionStatus,
    this.smsConsentStatusBySms,
    this.smsOptedOut,
    this.isOnBoarding,
    this.outSourceContractorName,
    this.outSourcePreferredName,
    this.outSourcePreferredname,
    this.outSourceEmail,
    this.isPersonalInformationAdded,
    this.isRoleInformationAdded,
    this.outSourceMobile,
    this.outSourceContractorType,
    this.companyName,
    this.californiaContractorRate,
    this.flaggedRemark,
    this.restrictedRemark,
  });

  factory SessionPosition.fromJson(Map<String, dynamic> json) {
    return SessionPosition(
      sId: json['_id'],
      profileId: json['profileId'],
      workBookId: json['workBookId'],
      assignedContractor: json['assignedContractor'],
      outSourceContractorId: json['outSourceContractorId'],
      positionId: json['positionId'],
      positionName: json['positionName'],
      startDate: json['startDate'],
      timeIn: json['timeIn'],
      timeOut: json['timeOut'],
      quantity: json['quantity'],
      complexity: json['complexity'],
      selectOption: json['selectOption'],
      ppeRequirements: json['PPE_Requirements'],
      additionalComments: json['additionalComments'],
      attire: json['attire'],
      assignedBy: json['assignedBy'],
      isDeleted: json['isDeleted'],
      estimateAppliedRate: json['estimateAppliedRate'],
      updatedContractorRate: json['updatedContractorRate'],
      isGeneratedSow: json['isGeneratedSow'],
      isGeneratedPo: json['isGeneratedPo'],
      isPoDeduct: json['isPoDeduct'],
      isPoAccepted: json['isPoAccepted'],
      isPoRejected: json['isPoRejected'],
      reportedIssues: json['reportedIssues'],
      lastUpdatedBy: json['lastUpdatedBy'],
      isPoLinkSend: json['isPoLinkSend'],
      isSowLinkSend: json['isSowLinkSend'],
      isPoAutoAccepted: json['isPoAutoAccepted'],
      isPORegenerated: json['isPORegenerated'],
      poReGenStatus: json['PoReGenStatus'],
      poReGenCount: json['POReGenCount'],
      reImbursement: json['reImbursement'],
      isClientApproved: json['isClientApproved'],
      isClientReApproved: json['isClientReApproved'],
      isAutoAddedCrew: json['isAutoAddedCrew'],
      savedBy: json['savedBy'],
      overNightShift: json['overNightShift'],
      isOpportunitySent: json['isOpportunitySent'],
      numberOfHours: json['numberOfHours'],
      isHalfdayHours: json['isHalfdayHours'],
      isHalfDayManualOverride: json['isHalfDayManualOverride'],
      isCrewManuallyRemoved: json['isCrewManuallyRemoved'],
      isCaliforniaPositionDailyRate: json['isCaliforniaPositionDailyRate'],
      contractorActualStart:
          json['contractorActualStart'] ?? json['actualStart'],
      contractorFirstBreak: json['contractorFirstBreak'],
      contractorAfterFirstBreakIn: json['contractorAfterFirstBreakIn'],
      contractorSecondBreak: json['contractorSecondBreak'],
      contractorAfterSecondBreakIn: json['contractorAfterSecondBreakIn'],
      contractorActualEnd: json['contractorActualEnd'] ?? json['actualEnd'],
      contractorOT: json['contractorOT'] ?? json['oT'],
      contractorDT: json['contractorDT'] ?? json['dT'],
      contractorActualMidnightOT: json['contractorActualMidnightOT'],
      contractorMealPenalty:
          json['contractorMealPenalty'] ?? json['mealPenalty'],
      contractorMealPenaltyHours: json['contractorMealPenaltyHours'],
      latestPODocId: json['latestPODocId'],
      isFreelanceEC: json['isFreelanceEC'],
      positionOrder: json['positionOrder'],
      isBackupPosition: json['isBackupPosition'],
      clientAppliedRateUpdateAt: json['clientAppliedRateUpdateAt'],
      isClientRateChanged: json['isClientRateChanged'],
      isContractorRateChanged: json['isContractorRateChanged'],
      isClientDefaultRate: json['isClientDefaultRate'],
      isContractorDefaultRate: json['isContractorDefaultRate'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      positionData: json['positionData'] != null
          ? PositionDataInfo.fromJson(json['positionData'])
          : null,
      contractorName: json['contractorName'],
      assignedByName: json['assignedByName'],
      middleName: json['middleName'],
      isApproved: json['isApproved'],
      isADPCompleted: json['isADPCompleted'],
      isActive: json['isActive'],
      contractorType: json['contractorType'],
      isAgreementAccepted: json['isAgreementAccepted'],
      isGustoApproved: json['isGustoApproved'],
      gustoApprovedOn: json['gustoApprovedOn'],
      gustoApprovedBy: json['gustoApprovedBy'] != null
          ? GustoApprovedByInfo.fromJson(json['gustoApprovedBy'])
          : null,
      email: json['email'],
      mobile: json['mobile'],
      state: json['state'],
      city: json['city'],
      zipCode: json['zipCode'],
      userRole: json['userRole'],
      mailingAddress: json['mailingAddress'],
      sowUrl: json['SOW_Url'],
      preferredName: json['preferredName'],
      preferredname: json['preferredname'],
      isContractorFlagged: json['isContractorFlagged'],
      isContractorRestricted: json['isContractorRestricted'] ?? false,
      smsPermissionStatus: json['smsPermissionStatus'],
      smsConsentStatusBySms: json['smsConsentStatusBySms'],
      smsOptedOut: json['smsOptedOut'],
      isOnBoarding: json['isOnBoarding'],
      outSourceContractorName: json['outSourceContractorName'],
      outSourcePreferredName: json['outSourcePreferredName'],
      outSourcePreferredname: json['outSourcePreferredname'],
      outSourceEmail: json['outSourceEmail'],
      isPersonalInformationAdded: json['isPersonalInformationAdded'],
      isRoleInformationAdded: json['isRoleInformationAdded'],
      outSourceMobile: json['outSourceMobile'],
      outSourceContractorType: json['outSourceContractorType'],
      companyName: json['companyName'],
      californiaContractorRate: json['californiaContractorRate'],
      flaggedRemark: json['flaggedRemark'],
      restrictedRemark: json['restrictedRemark'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': sId,
      'profileId': profileId,
      'workBookId': workBookId,
      'assignedContractor': assignedContractor,
      'outSourceContractorId': outSourceContractorId,
      'positionId': positionId,
      'positionName': positionName,
      'startDate': startDate,
      'timeIn': timeIn,
      'timeOut': timeOut,
      'quantity': quantity,
      'complexity': complexity,
      'selectOption': selectOption,
      'PPE_Requirements': ppeRequirements,
      'additionalComments': additionalComments,
      'attire': attire,
      'assignedBy': assignedBy,
      'isDeleted': isDeleted,
      'estimateAppliedRate': estimateAppliedRate,
      'updatedContractorRate': updatedContractorRate,
      'isGeneratedSow': isGeneratedSow,
      'isGeneratedPo': isGeneratedPo,
      'isPoDeduct': isPoDeduct,
      'isPoAccepted': isPoAccepted,
      'isPoRejected': isPoRejected,
      'reportedIssues': reportedIssues,
      'lastUpdatedBy': lastUpdatedBy,
      'isPoLinkSend': isPoLinkSend,
      'isSowLinkSend': isSowLinkSend,
      'isPoAutoAccepted': isPoAutoAccepted,
      'isPORegenerated': isPORegenerated,
      'PoReGenStatus': poReGenStatus,
      'POReGenCount': poReGenCount,
      'reImbursement': reImbursement,
      'isClientApproved': isClientApproved,
      'isClientReApproved': isClientReApproved,
      'isAutoAddedCrew': isAutoAddedCrew,
      'savedBy': savedBy,
      'overNightShift': overNightShift,
      'isOpportunitySent': isOpportunitySent,
      'numberOfHours': numberOfHours,
      'isHalfdayHours': isHalfdayHours,
      'isHalfDayManualOverride': isHalfDayManualOverride,
      'isCrewManuallyRemoved': isCrewManuallyRemoved,
      'isCaliforniaPositionDailyRate': isCaliforniaPositionDailyRate,
      'contractorActualStart': contractorActualStart,
      'contractorFirstBreak': contractorFirstBreak,
      'contractorAfterFirstBreakIn': contractorAfterFirstBreakIn,
      'contractorSecondBreak': contractorSecondBreak,
      'contractorAfterSecondBreakIn': contractorAfterSecondBreakIn,
      'contractorActualEnd': contractorActualEnd,
      'contractorOT': contractorOT,
      'contractorDT': contractorDT,
      'contractorActualMidnightOT': contractorActualMidnightOT,
      'contractorMealPenalty': contractorMealPenalty,
      'contractorMealPenaltyHours': contractorMealPenaltyHours,
      'latestPODocId': latestPODocId,
      'isFreelanceEC': isFreelanceEC,
      'positionOrder': positionOrder,
      'isBackupPosition': isBackupPosition,
      'clientAppliedRateUpdateAt': clientAppliedRateUpdateAt,
      'isClientRateChanged': isClientRateChanged,
      'isContractorRateChanged': isContractorRateChanged,
      'isClientDefaultRate': isClientDefaultRate,
      'isContractorDefaultRate': isContractorDefaultRate,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'positionData': positionData?.toJson(),
      'contractorName': contractorName,
      'assignedByName': assignedByName,
      'middleName': middleName,
      'isApproved': isApproved,
      'isADPCompleted': isADPCompleted,
      'isActive': isActive,
      'contractorType': contractorType,
      'isAgreementAccepted': isAgreementAccepted,
      'isGustoApproved': isGustoApproved,
      'gustoApprovedOn': gustoApprovedOn,
      'gustoApprovedBy': gustoApprovedBy?.toJson(),
      'email': email,
      'mobile': mobile,
      'state': state,
      'city': city,
      'zipCode': zipCode,
      'userRole': userRole,
      'mailingAddress': mailingAddress,
      'SOW_Url': sowUrl,
      'preferredName': preferredName,
      'preferredname': preferredname,
      'isContractorFlagged': isContractorFlagged,
      'isContractorRestricted': isContractorRestricted,
      'smsPermissionStatus': smsPermissionStatus,
      'smsConsentStatusBySms': smsConsentStatusBySms,
      'smsOptedOut': smsOptedOut,
      'isOnBoarding': isOnBoarding,
      'outSourceContractorName': outSourceContractorName,
      'outSourcePreferredName': outSourcePreferredName,
      'outSourcePreferredname': outSourcePreferredname,
      'outSourceEmail': outSourceEmail,
      'isPersonalInformationAdded': isPersonalInformationAdded,
      'isRoleInformationAdded': isRoleInformationAdded,
      'outSourceMobile': outSourceMobile,
      'outSourceContractorType': outSourceContractorType,
      'companyName': companyName,
      'californiaContractorRate': californiaContractorRate,
      'flaggedRemark': flaggedRemark,
      'restrictedRemark': restrictedRemark,
    };
  }
}

class PositionDataInfo {
  String? id;
  String? positionName;
  String? positionDescription;
  String? positionBrief;
  num? defaultRate;
  num? contractorRate;
  List<String>? equipmentRequired;
  List<String>? tag;
  bool? isActive;
  bool? isFullDay;
  bool? isBackupPosition;

  PositionDataInfo({
    this.id,
    this.positionName,
    this.positionDescription,
    this.positionBrief,
    this.defaultRate,
    this.contractorRate,
    this.equipmentRequired,
    this.tag,
    this.isActive,
    this.isFullDay,
    this.isBackupPosition,
  });

  factory PositionDataInfo.fromJson(Map<String, dynamic> json) {
    return PositionDataInfo(
      id: json['id'],
      positionName: json['positionName'],
      positionDescription: json['positionDescription'],
      positionBrief: json['positionBrief'],
      defaultRate: json['defaultRate'],
      contractorRate: json['contractorRate'],
      equipmentRequired: json['equipmentRequired'] != null
          ? List<String>.from(json['equipmentRequired'])
          : [],
      tag: json['tag'] != null ? List<String>.from(json['tag']) : [],
      isActive: json['isActive'],
      isFullDay: json['isFullDay'],
      isBackupPosition: json['isBackupPosition'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'positionName': positionName,
      'positionDescription': positionDescription,
      'positionBrief': positionBrief,
      'defaultRate': defaultRate,
      'contractorRate': contractorRate,
      'equipmentRequired': equipmentRequired,
      'tag': tag,
      'isActive': isActive,
      'isFullDay': isFullDay,
      'isBackupPosition': isBackupPosition,
    };
  }
}

class GustoApprovedByInfo {
  String? name;
  String? userId;

  GustoApprovedByInfo({
    this.name,
    this.userId,
  });

  factory GustoApprovedByInfo.fromJson(Map<String, dynamic> json) {
    return GustoApprovedByInfo(
      name: json['name'],
      userId: json['userId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'userId': userId,
    };
  }
}
