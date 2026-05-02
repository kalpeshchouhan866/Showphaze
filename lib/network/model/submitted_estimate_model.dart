// To parse this JSON data, do
//

import 'package:get/get.dart';

class SubmittedEstimateModel {
  EstimateData data;

  SubmittedEstimateModel({
    required this.data,
  });

  factory SubmittedEstimateModel.fromJson(Map<String, dynamic> json) =>
      SubmittedEstimateModel(
        data: EstimateData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "data": data.toJson(),
      };
}

class EstimateData {
  final Tax? tax;
  final TermsSubmitted? terms;
  final ContactInformation? contactInformation;
  final String? id;
  final String? eventId;
  final String? PONumber;
  final String? estimateNumber;
  final List<Estimate>? estimate;
  final num? estimatedProfit;
  final num? grandTotalEstimate;
  final List<Session>? sessions;
  final bool? isEstimateApproved;
  final bool? isRevisedEstimateGenerated;
  final bool? approved;
  final bool? clientApproved;
  final String? createdAt;
  final String? updatedAt;
  final ConfigureEstimate? estimateGeneratedBy;
  final String? estimateGeneratedAt;
  final List<SubmittedConfiguration>? configurations;

  final int? v;

  EstimateData({
    this.tax,
    this.terms,
    this.contactInformation,
    this.id,
    this.estimateNumber,
    this.eventId,
    this.PONumber,
    this.estimate,
    this.estimatedProfit,
    this.grandTotalEstimate,
    this.sessions,
    this.isEstimateApproved,
    this.isRevisedEstimateGenerated,
    this.approved,
    this.clientApproved,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.estimateGeneratedBy,
    this.estimateGeneratedAt,
    this.configurations,
  });

  factory EstimateData.fromJson(Map<String, dynamic> json) => EstimateData(
        tax: json['tax'] != null ? Tax.fromJson(json["tax"]) : null,
        terms: json['terms'] != null
            ? TermsSubmitted.fromJson(json["terms"])
            : null,
        contactInformation:
            ContactInformation.fromJson(json["contactInformation"]),
        id: json["_id"],
        eventId: json["eventId"],
        PONumber: json["PONumber"],
        estimateNumber: json["estimateNumber"],
        estimate: List<Estimate>.from(
            json["estimate"].map((x) => Estimate.fromJson(x))),
        estimatedProfit: json["estimatedProfit"],
        grandTotalEstimate: json["grandTotalEstimate"],
        sessions: List<Session>.from(
            json["sessions"].map((x) => Session.fromJson(x))),
        isEstimateApproved: json["isEstimateApproved"],
        isRevisedEstimateGenerated: json["isRevisedEstimateGenerated"],
        approved: json["approved"],
        clientApproved: json["clientApproved"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        v: json["__v"],
        estimateGeneratedBy: json["estimateGeneratedBy"] == null
            ? null
            : ConfigureEstimate.fromJson(json["estimateGeneratedBy"]),
        estimateGeneratedAt: json["estimateGeneratedAt"],
        configurations: json["configurations"] == null
            ? []
            : List<SubmittedConfiguration>.from(json["configurations"]!
                .map((x) => SubmittedConfiguration.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "tax": tax,
        "terms": terms,
        "contactInformation": contactInformation,
        "_id": id,
        "eventId": eventId,
        "estimateNumber": estimateNumber,
        "PONumber": PONumber,
        "estimate": List<dynamic>.from(estimate!.map((x) => x.toJson())),
        "estimatedProfit": estimatedProfit,
        "grandTotalEstimate": grandTotalEstimate,
        "sessions": List<dynamic>.from(sessions!.map((x) => x.toJson())),
        "isEstimateApproved": isEstimateApproved,
        "isRevisedEstimateGenerated": isRevisedEstimateGenerated,
        "approved": approved,
        "clientApproved": clientApproved,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "__v": v,
        "configurations": configurations == null
            ? []
            : List<dynamic>.from(configurations!.map((x) => x.toJson())),
        "estimateGeneratedBy": estimateGeneratedBy?.toJson(),
        "estimateGeneratedAt": estimateGeneratedAt,
      };
}

class SubmittedConfiguration {
  final String? configurationId;
  final int? indexNumber;
  final String? estimateName;
  final List<String>? sessionId;
  final bool? isEstimateSubmitted;
  final bool? isEstimateApproved;
  final bool? isEstimateRevised;
  final bool? isEstimateRejected;
  final ConfigureEstimate? estimateConfigured;
  final String? id;

  SubmittedConfiguration({
    this.configurationId,
    this.indexNumber,
    this.estimateName,
    this.sessionId,
    this.isEstimateSubmitted,
    this.isEstimateApproved,
    this.isEstimateRevised,
    this.isEstimateRejected,
    this.estimateConfigured,
    this.id,
  });

  factory SubmittedConfiguration.fromJson(Map<String, dynamic> json) =>
      SubmittedConfiguration(
        configurationId: json["id"],
        indexNumber: json["indexNumber"],
        estimateName: json["estimateName"],
        sessionId: json["sessionId"] == null
            ? []
            : List<String>.from(json["sessionId"]!.map((x) => x)),
        isEstimateSubmitted: json["isEstimateSubmitted"],
        isEstimateApproved: json["isEstimateApproved"],
        isEstimateRevised: json["isEstimateRevised"],
        isEstimateRejected: json["isEstimateRejected"],
        estimateConfigured: json["estimateConfigured"] == null
            ? null
            : ConfigureEstimate.fromJson(json["estimateConfigured"]),
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "id": configurationId,
        "indexNumber": indexNumber,
        "estimateName": estimateName,
        "sessionId": sessionId == null
            ? []
            : List<dynamic>.from(sessionId!.map((x) => x)),
        "isEstimateSubmitted": isEstimateSubmitted,
        "isEstimateApproved": isEstimateApproved,
        "isEstimateRevised": isEstimateRevised,
        "isEstimateRejected": isEstimateRejected,
        "estimateConfigured": estimateConfigured?.toJson(),
        "_id": id,
      };
}

class ConfigureEstimate {
  final String? userId;
  final String? userRole;
  final String? name;

  ConfigureEstimate({
    this.userId,
    this.userRole,
    this.name,
  });

  factory ConfigureEstimate.fromJson(Map<String, dynamic> json) =>
      ConfigureEstimate(
        userId: json["userId"],
        userRole: json["userRole"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "userId": userId,
        "userRole": userRole,
        "name": name,
      };
}

class ContactInformation {
  String firstName;
  String lastName;
  String mobile;
  String email;
  String company;
  bool isDeleted;

  ContactInformation({
    required this.firstName,
    required this.lastName,
    required this.mobile,
    required this.email,
    required this.company,
    required this.isDeleted,
  });

  factory ContactInformation.fromJson(Map<String, dynamic> json) =>
      ContactInformation(
        firstName: json["firstName"] ?? "",
        lastName: json["lastName"] ?? "",
        mobile: json["mobile"] ?? "",
        email: json["email"] ?? "",
        company: json["company"] ?? "",
        isDeleted: json["isDeleted"] ?? false,
      );

  Map<String, dynamic> toJson() => {
        "firstName": firstName,
        "lastName": lastName,
        "mobile": mobile,
        "email": email,
        "company": company,
        "isDeleted": isDeleted,
      };
}

class Estimate {
  String sessionId;
  num estimateSession;
  String id;

  Estimate({
    required this.sessionId,
    required this.estimateSession,
    required this.id,
  });

  factory Estimate.fromJson(Map<String, dynamic> json) => Estimate(
        sessionId: json["sessionId"] ?? "",
        estimateSession: json["estimateSession"] ?? 0,
        id: json["_id"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "sessionId": sessionId,
        "estimateSession": estimateSession,
        "_id": id,
      };
}

class Session {
  String id;
  String sessionName;
  String sessionStart;
  String sessionEnd;
  String sessionContactPoint;
  String mobile;
  String meetingLocation;
  bool isDeleted;
  List<PositionSubmitted> positions;
  String sessionId;

  Session({
    required this.id,
    required this.sessionName,
    required this.sessionStart,
    required this.sessionEnd,
    required this.sessionContactPoint,
    required this.mobile,
    required this.meetingLocation,
    required this.isDeleted,
    required this.positions,
    required this.sessionId,
  });

  factory Session.fromJson(Map<String, dynamic> json) => Session(
        id: json["Id"],
        sessionName: json["sessionName"],
        sessionStart: json["sessionStart"],
        sessionEnd: json["sessionEnd"],
        sessionContactPoint: json["sessionContactPoint"],
        mobile: json["mobile"] ?? "",
        meetingLocation: json["meetingLocation"] ?? "",
        isDeleted: json["isDeleted"],
        positions: List<PositionSubmitted>.from(
            json["positions"].map((x) => PositionSubmitted.fromJson(x))),
        sessionId: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "Id": id,
        "sessionName": sessionName,
        "sessionStart": sessionStart,
        "sessionEnd": sessionEnd,
        "sessionContactPoint": sessionContactPoint,
        "mobile": mobile,
        "meetingLocation": meetingLocation,
        "isDeleted": isDeleted,
        "positions": List<dynamic>.from(positions.map((x) => x.toJson())),
        "_id": sessionId,
      };
}

class PositionSubmitted {
  PositionData positionData;
  String? assignedContractor;
  String positionId;
  String Id;
  String positionName;
  String startDate;
  String timeIn;
  String timeOut;
  int quantity;
  String complexity;
  String selectOption;
  String additionalComments;
  String attire;
  String? assignedBy;
  String? oT;
  bool? overNightShift;

  String? dT;
  String? actualStart;
  String? actualEnd;
  num? numberOfHours;
  String? mealPenaltyHours;
  bool isDeleted;
  RxBool isHalfdayHours;
  RxBool isHalfDayManualOverride;
  num? estimateAppliedRate;
  List<dynamic> reportedIssues;
  String? id;
  String createdAt;
  String updatedAt;
  num? updatedContractorRate;
  num? totalAmount;
  String? ppeRequirements;
  String? afterFirstBreakIn;
  String? afterSecondBreakIn;
  String? firstBreak;
  String? secondBreak;
  PositionSubmitted({
    required this.positionData,
    this.assignedContractor,
    required this.positionId,
    required this.Id,
    required this.id,
    required this.positionName,
    required this.startDate,
    required this.timeIn,
    required this.timeOut,
    this.mealPenaltyHours,
    this.oT,
    this.dT,
    this.actualStart,
    this.actualEnd,
    this.numberOfHours,
    required this.quantity,
    required this.complexity,
    this.afterFirstBreakIn,
    this.overNightShift,
    this.afterSecondBreakIn,
    this.firstBreak,
    this.secondBreak,
    required this.selectOption,
    required this.additionalComments,
    required this.attire,
    this.assignedBy,
    required this.isDeleted,
    required this.isHalfdayHours,
    required this.isHalfDayManualOverride,
    required this.estimateAppliedRate,
    required this.reportedIssues,
    required this.createdAt,
    required this.updatedAt,
    this.updatedContractorRate,
    this.totalAmount,
    this.ppeRequirements,
  });

  factory PositionSubmitted.fromJson(Map<String, dynamic> json) {
    RxBool isHalfDay = RxBool(json['isHalfdayHours'] ?? false);
    RxBool isHalfDayManualOverride =
        RxBool(json['isHalfDayManualOverride'] ?? false);

    return PositionSubmitted(
      positionData: PositionData.fromJson(json["positionData"]),
      assignedContractor: json["assignedContractor"],
      positionId: json["positionId"],
      Id: json["Id"] ?? "",
      positionName: json["positionName"],
      startDate: json["startDate"],
      timeIn: json["timeIn"],
      timeOut: json["timeOut"],
      oT: json['oT'],
      overNightShift: json['overNightShift'] ?? false,
      dT: json['dT'],
      mealPenaltyHours: json['mealPenaltyHours'],
      actualEnd: json['actualEnd'],
      actualStart: json['actualStart'],
      numberOfHours: json['numberOfHours'] ?? 0,
      afterFirstBreakIn: json['afterFirstBreakIn'],
      afterSecondBreakIn: json['afterSecondBreakIn'],
      firstBreak: json['firstBreak'],
      secondBreak: json['secondBreak'],
      quantity: json["quantity"],
      complexity: json["complexity"],
      selectOption: json["selectOption"],
      additionalComments: json["additionalComments"] ?? "",
      attire: json["attire"] ?? "",
      assignedBy: json["assignedBy"],
      isDeleted: json["isDeleted"],
      isHalfdayHours: isHalfDay,
      isHalfDayManualOverride: isHalfDayManualOverride,
      estimateAppliedRate: json["estimateAppliedRate"] ?? 0,
      reportedIssues: List<dynamic>.from(json["reportedIssues"].map((x) => x)),
      createdAt: json["createdAt"],
      updatedAt: json["updatedAt"],
      id: json["_id"] ?? "",
      updatedContractorRate: json["updatedContractorRate"],
      totalAmount: json["totalAmount"],
      ppeRequirements: json["PPE_Requirements"],
    );
  }

  Map<String, dynamic> toJson() => {
        "positionData": positionData.toJson(),
        "assignedContractor": assignedContractor,
        "positionId": positionId,
        "positionName": positionName,
        "startDate": startDate,
        "overNightShift": overNightShift,
        "timeIn": timeIn,
        "timeOut": timeOut,
        "numberOfHours": numberOfHours,
        "quantity": quantity,
        "complexity": complexity,
        "selectOption": selectOption,
        "additionalComments": additionalComments,
        "attire": attire,
        'oT': oT,
        'dT': dT,
        'mealPenaltyHours': mealPenaltyHours,
        'actualEnd': actualEnd,
        'actualStart': actualStart,
        "assignedBy": assignedBy,
        "isDeleted": isDeleted,
        "isHalfdayHours": isHalfdayHours.value,
        "isHalfDayManualOverride": isHalfDayManualOverride.value,
        "estimateAppliedRate": estimateAppliedRate,
        "reportedIssues": List<dynamic>.from(reportedIssues.map((x) => x)),
        "_id": id,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "updatedContractorRate": updatedContractorRate,
        "totalAmount": totalAmount,
        "PPE_Requirements": ppeRequirements,
      };
}

class PositionData {
  String? id;
  String? positionName;
  String? positionDescription;
  String? positionBrief;
  List<String>? equipmentRequired;
  List<String>? tag;
  num? defaultRate;
  num? contractorRate;
  num? contractorCount;
  bool? isActive;
  bool? isTeamLead;
  bool? isDeleted;

  PositionData({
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
  });

  factory PositionData.fromJson(Map<String, dynamic> json) => PositionData(
        id: json["_id"] ?? "",
        positionName: json["positionName"],
        positionDescription: json["positionDescription"],
        positionBrief: json["positionBrief"],
        equipmentRequired:
            List<String>.from(json["equipmentRequired"].map((x) => x)),
        tag: List<String>.from(json["tag"].map((x) => x)),
        defaultRate: json["defaultRate"],
        contractorRate: json["contractorRate"],
        contractorCount: json["contractorCount"],
        isActive: json["isActive"],
        isTeamLead: json["isTeamLead"],
        isDeleted: json["isDeleted"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "positionName": positionName,
        "positionDescription": positionDescription,
        "positionBrief": positionBrief,
        "equipmentRequired":
            List<dynamic>.from((equipmentRequired ?? []).map((x) => x)),
        "tag": List<dynamic>.from((tag ?? []).map((x) => x)),
        "defaultRate": defaultRate,
        "contractorRate": contractorRate,
        "contractorCount": contractorCount,
        "isActive": isActive,
        "isTeamLead": isTeamLead,
        "isDeleted": isDeleted,
      };
}

class Tax {
  String taxName;
  int taxValue;

  Tax({
    required this.taxName,
    required this.taxValue,
  });

  factory Tax.fromJson(Map<String, dynamic> json) => Tax(
        taxName: json["taxName"] ?? "Tax",
        taxValue: json["taxValue"] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        "taxName": taxName,
        "taxValue": taxValue,
      };
}

class TermsSubmitted {
  int halfDayHours;
  int fullDayHours;
  int overTimeHours;
  bool? contractorHourlyRate;
  bool? clientHourlyRate;
  bool? clientHalfDayInc;
  bool? contractorHalfDayInc;
  bool? californiaContractorPO_SOW;

  TermsSubmitted({
    required this.halfDayHours,
    required this.fullDayHours,
    required this.overTimeHours,
    this.contractorHourlyRate,
    this.clientHourlyRate,
    this.clientHalfDayInc,
    this.contractorHalfDayInc,
    this.californiaContractorPO_SOW,
  });

  factory TermsSubmitted.fromJson(Map<String, dynamic> json) => TermsSubmitted(
        halfDayHours: json["halfDayHours"],
        fullDayHours: json["fullDayHours"],
        overTimeHours: json["overTimeHours"],
        contractorHourlyRate: json["contractorHourlyRate"],
        clientHourlyRate: json["clientHourlyRate"],
        clientHalfDayInc: json["clientHalfDayInc"],
        contractorHalfDayInc: json["contractorHalfDayInc"],
        californiaContractorPO_SOW: json["californiaContractorPO_SOW"],
      );

  Map<String, dynamic> toJson() => {
        "halfDayHours": halfDayHours,
        "fullDayHours": fullDayHours,
        "overTimeHours": overTimeHours,
        "contractorHourlyRate": contractorHourlyRate,
        "clientHourlyRate": clientHourlyRate,
        "clientHalfDayInc": clientHalfDayInc,
        "contractorHalfDayInc": contractorHalfDayInc,
        "californiaContractorPO_SOW": californiaContractorPO_SOW,
      };

  // Add this copyWith method
  TermsSubmitted copyWith({
    int? halfDayHours,
    int? fullDayHours,
    int? overTimeHours,
    bool? contractorHourlyRate,
    bool? clientHourlyRate,
    bool? clientHalfDayInc,
    bool? contractorHalfDayInc,
    bool? californiaContractorPO_SOW,
  }) {
    return TermsSubmitted(
      halfDayHours: halfDayHours ?? this.halfDayHours,
      fullDayHours: fullDayHours ?? this.fullDayHours,
      overTimeHours: overTimeHours ?? this.overTimeHours,
      contractorHourlyRate: contractorHourlyRate ?? this.contractorHourlyRate,
      clientHourlyRate: clientHourlyRate ?? this.clientHourlyRate,
      clientHalfDayInc: clientHalfDayInc ?? this.clientHalfDayInc,
      contractorHalfDayInc: contractorHalfDayInc ?? this.contractorHalfDayInc,
      californiaContractorPO_SOW:
          californiaContractorPO_SOW ?? this.californiaContractorPO_SOW,
    );
  }
}
