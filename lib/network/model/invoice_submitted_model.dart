// To parse this JSON data, do
//
//     final invoiceSubmitted = invoiceSubmittedFromJson(jsonString);

import 'dart:convert';

InvoiceSubmitted invoiceSubmittedFromJson(String str) =>
    InvoiceSubmitted.fromJson(json.decode(str));

String invoiceSubmittedToJson(InvoiceSubmitted data) =>
    json.encode(data.toJson());

class InvoiceSubmitted {
  final String? id;
  final String? eventId;
  final String? inVoiceNumber;
  final String? invoicePONumber;
  final String? PONumber;
  final List<dynamic>? estimate;
  final int? grandTotalEstimate;
  final Tax? tax;
  final Terms? terms;
  final ContactInformation? contactInformation;
  final List<InvoiceSession>? sessions;
  final bool? isEstimateApproved;
  final bool? isRevisedEstimateGenerated;
  final bool? approved;
  final bool? clientApproved;
  final InvoiceGeneratedBy? invoiceGeneratedBy;
  final String? invoiceGeneratedAt;
  final double? grandTotalInvoice;
  final String? invoiceType;
  final List<ReimbursementCategoryTotal>? reimbursementCategoryTotals;
  final String? createdAt;
  final String? updatedAt;
  final List<InvoiceConfiguration>? configurations;

  InvoiceSubmitted({
    this.id,
    this.inVoiceNumber,
    this.invoicePONumber,
    this.PONumber,
    this.eventId,
    this.estimate,
    this.grandTotalEstimate,
    this.tax,
    this.terms,
    this.contactInformation,
    this.sessions,
    this.isEstimateApproved,
    this.isRevisedEstimateGenerated,
    this.approved,
    this.clientApproved,
    this.invoiceGeneratedBy,
    this.invoiceGeneratedAt,
    this.grandTotalInvoice,
    this.invoiceType,
    this.reimbursementCategoryTotals,
    this.createdAt,
    this.updatedAt,
    this.configurations,
  });

  factory InvoiceSubmitted.fromJson(Map<String, dynamic> json) =>
      InvoiceSubmitted(
        id: json["_id"],
        inVoiceNumber: json["inVoiceNumber"] ?? "",
        invoicePONumber: json["invoicePONumber"] ?? "",
        PONumber: json["PONumber"] ?? "",
        eventId: json["eventId"],
        estimate: json["estimate"] == null
            ? []
            : List<dynamic>.from(json["estimate"].map((x) => x)),
        grandTotalEstimate: json["grandTotalEstimate"],
        tax: json["tax"] == null ? null : Tax.fromJson(json["tax"]),
        terms: json["terms"] == null ? null : Terms.fromJson(json["terms"]),
        contactInformation: json["contactInformation"] == null
            ? null
            : ContactInformation.fromJson(json["contactInformation"]),
        sessions: json["sessions"] == null
            ? []
            : List<InvoiceSession>.from(
                json["sessions"].map((x) => InvoiceSession.fromJson(x))),
        isEstimateApproved: json["isEstimateApproved"],
        isRevisedEstimateGenerated: json["isRevisedEstimateGenerated"],
        approved: json["approved"],
        clientApproved: json["clientApproved"],
        invoiceGeneratedBy: json["invoiceGeneratedBy"] == null
            ? null
            : InvoiceGeneratedBy.fromJson(json["invoiceGeneratedBy"]),
        invoiceGeneratedAt: json["invoiceGeneratedAt"],
        grandTotalInvoice: json["grandTotalInvoice"]?.toDouble(),
        invoiceType: json["invoiceType"],
        reimbursementCategoryTotals: json["reimbursementCategoryTotals"] == null
            ? []
            : List<ReimbursementCategoryTotal>.from(
                json["reimbursementCategoryTotals"]!
                    .map((x) => ReimbursementCategoryTotal.fromJson(x))),
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        configurations: json["configurations"] == null
            ? []
            : List<InvoiceConfiguration>.from(json["configurations"]!
                .map((x) => InvoiceConfiguration.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "inVoiceNumber": inVoiceNumber,
        "invoicePONumber": invoicePONumber,
        "PONumber": PONumber,
        "eventId": eventId,
        "estimate":
            estimate == null ? [] : List<dynamic>.from(estimate!.map((x) => x)),
        "grandTotalEstimate": grandTotalEstimate,
        "tax": tax?.toJson(),
        "terms": terms?.toJson(),
        "contactInformation": contactInformation?.toJson(),
        "sessions": sessions == null
            ? []
            : List<dynamic>.from(sessions!.map((x) => x.toJson())),
        "isEstimateApproved": isEstimateApproved,
        "isRevisedEstimateGenerated": isRevisedEstimateGenerated,
        "approved": approved,
        "clientApproved": clientApproved,
        "invoiceGeneratedBy": invoiceGeneratedBy?.toJson(),
        "invoiceGeneratedAt": invoiceGeneratedAt,
        "grandTotalInvoice": grandTotalInvoice,
        "invoiceType": invoiceType,
        "reimbursementCategoryTotals": reimbursementCategoryTotals == null
            ? []
            : List<dynamic>.from(
                reimbursementCategoryTotals!.map((x) => x.toJson())),
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "configurations": configurations == null
            ? []
            : List<dynamic>.from(configurations!.map((x) => x.toJson())),
      };
}

class InvoiceConfiguration {
  final String? configurationId;
  final int? indexNumber;
  final String? estimateName;
  final List<String>? sessionId;
  final bool? isEstimateSubmitted;
  final bool? isEstimateApproved;
  final bool? isEstimateRevised;
  final bool? isEstimateRejected;
  final InvoiceGeneratedBy? estimateConfigured;
  final String? id;

  InvoiceConfiguration({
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

  factory InvoiceConfiguration.fromJson(Map<String, dynamic> json) =>
      InvoiceConfiguration(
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
            : InvoiceGeneratedBy.fromJson(json["estimateConfigured"]),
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

class InvoiceGeneratedBy {
  final String? userId;
  final String? userRole;
  final String? name;

  InvoiceGeneratedBy({
    this.userId,
    this.userRole,
    this.name,
  });

  factory InvoiceGeneratedBy.fromJson(Map<String, dynamic> json) =>
      InvoiceGeneratedBy(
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

  factory ContactInformation.fromJson(Map<String, dynamic> json) =>
      ContactInformation(
        firstName: json["firstName"],
        lastName: json["lastName"],
        mobile: json["mobile"],
        email: json["email"],
        company: json["company"],
        isDeleted: json["isDeleted"],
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

class ReimbursementCategoryTotal {
  final List<Reimbursement>? reimbursements;
  final String? sessionId;
  final String? sessionName;
  final String? id;
  final String? createdAt;
  final String? updatedAt;

  ReimbursementCategoryTotal({
    this.reimbursements,
    this.sessionId,
    this.sessionName,
    this.id,
    this.createdAt,
    this.updatedAt,
  });

  factory ReimbursementCategoryTotal.fromJson(Map<String, dynamic> json) =>
      ReimbursementCategoryTotal(
        reimbursements: json["reimbursements"] == null
            ? []
            : List<Reimbursement>.from(
                json["reimbursements"]!.map((x) => Reimbursement.fromJson(x))),
        sessionId: json["sessionId"],
        sessionName: json["sessionName"],
        id: json["_id"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
      );

  Map<String, dynamic> toJson() => {
        "reimbursements": reimbursements == null
            ? []
            : List<dynamic>.from(reimbursements!.map((x) => x.toJson())),
        "sessionId": sessionId,
        "sessionName": sessionName,
        "_id": id,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
      };
}

class Reimbursement {
  final String? reImbursementCategoryType;
  final int? totalApprovedAmount;
  final String? id;

  Reimbursement({
    this.reImbursementCategoryType,
    this.totalApprovedAmount,
    this.id,
  });

  factory Reimbursement.fromJson(Map<String, dynamic> json) => Reimbursement(
        reImbursementCategoryType: json["reImbursementCategoryType"],
        totalApprovedAmount: json["totalApprovedAmount"],
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "reImbursementCategoryType": reImbursementCategoryType,
        "totalApprovedAmount": totalApprovedAmount,
        "_id": id,
      };
}

class InvoiceSession {
  final String? id;
  final String? sessionName;
  final String? sessionStart;
  final String? sessionEnd;
  final String? sessionContactPoint;
  final String? mobile;
  final bool? isDeleted;
  final List<Position>? positions;
  final String? sessionId;

  InvoiceSession({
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

  factory InvoiceSession.fromJson(Map<String, dynamic> json) => InvoiceSession(
        id: json["Id"],
        sessionName: json["sessionName"],
        sessionStart:
            json["sessionStart"],
        sessionEnd: json["sessionEnd"],
        sessionContactPoint: json["sessionContactPoint"],
        mobile: json["mobile"],
        isDeleted: json["isDeleted"],
        positions: json["positions"] == null
            ? []
            : List<Position>.from(
                json["positions"].map((x) => Position.fromJson(x))),
        sessionId: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "Id": id,
        "sessionName": sessionName,
        "sessionStart": sessionStart,
        "sessionEnd": sessionEnd,
        "sessionContactPoint": sessionContactPoint,
        "mobile": mobile,
        "isDeleted": isDeleted,
        "positions": positions == null
            ? []
            : List<dynamic>.from(positions!.map((x) => x.toJson())),
        "_id": sessionId,
      };
}

class Position {
  final String? assignedContractor;
  final String? positionPositionId;
  final String? id;
  final String? positionName;
  final String? startDate;
  final String? timeIn;
  final String? timeOut;
  final int? quantity;
  final String? complexity;
  final String? selectOption;
  final String? ppeRequirements;
  final String? additionalComments;
  final String? attire;
  final String? assignedBy;
  final bool? isDeleted;
  final String? actualStart;
  final String? firstBreak;
  final String? afterFirstBreakIn;
  final dynamic secondBreak;
  final dynamic afterSecondBreakIn;
  final String? actualEnd;
  final String? mealPenalty;
  final String? oT;
  final String? dT;
  final String? notes;
  final num? estimateAppliedRate;
  final dynamic numberOfHours;
  final bool? isHalfdayHours;
  final bool? isHalfDayManualOverride;
  final List<ReImbursement>? reImbursement;
  final PositionData? positionData;
  final String? positionId;
  final String? createdAt;
  final String? updatedAt;
  final dynamic totalAmount;

  Position({
    this.assignedContractor,
    this.positionPositionId,
    this.id,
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
    this.actualStart,
    this.firstBreak,
    this.afterFirstBreakIn,
    this.secondBreak,
    this.afterSecondBreakIn,
    this.actualEnd,
    this.mealPenalty,
    this.oT,
    this.dT,
    this.notes,
    this.estimateAppliedRate,
    this.numberOfHours,
    this.isHalfdayHours,
    this.isHalfDayManualOverride,
    this.reImbursement,
    this.positionData,
    this.positionId,
    this.createdAt,
    this.updatedAt,
    this.totalAmount,
  });

  factory Position.fromJson(Map<String, dynamic> json) => Position(
        assignedContractor: json["assignedContractor"],
        positionPositionId: json["positionId"],
        id: json["Id"],
        positionName: json["positionName"],
        startDate: json["startDate"],
        timeIn: json["timeIn"],
        timeOut: json["timeOut"],
        quantity: json["quantity"],
        complexity: json["complexity"],
        selectOption: json["selectOption"],
        ppeRequirements: json["PPE_Requirements"],
        additionalComments: json["additionalComments"],
        attire: json["attire"],
        assignedBy: json["assignedBy"],
        isDeleted: json["isDeleted"],
        actualStart: json["actualStart"],
        firstBreak: json["firstBreak"],
        afterFirstBreakIn: json["afterFirstBreakIn"],
        secondBreak: json["secondBreak"],
        afterSecondBreakIn: json["afterSecondBreakIn"],
        actualEnd: json["actualEnd"],
        mealPenalty: json["mealPenalty"],
        oT: json["oT"],
        dT: json["dT"],
        notes: json["notes"],
        estimateAppliedRate: json["estimateAppliedRate"],
        numberOfHours: json["numberOfHours"],
        isHalfdayHours: json["isHalfdayHours"],
        isHalfDayManualOverride: json["isHalfDayManualOverride"],
        reImbursement: json["reImbursement"] == null
            ? []
            : List<ReImbursement>.from(
                json["reImbursement"].map((x) => ReImbursement.fromJson(x))),
        positionData: json["positionData"] == null
            ? null
            : PositionData.fromJson(json["positionData"]),
        positionId: json["_id"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        totalAmount: json["totalAmount"],
      );

  Map<String, dynamic> toJson() => {
        "assignedContractor": assignedContractor,
        "positionId": positionPositionId,
        "Id": id,
        "positionName": positionName,
        "startDate": startDate,
        "timeIn": timeIn,
        "timeOut": timeOut,
        "quantity": quantity,
        "complexity": complexity,
        "selectOption": selectOption,
        "PPE_Requirements": ppeRequirements,
        "additionalComments": additionalComments,
        "attire": attire,
        "assignedBy": assignedBy,
        "isDeleted": isDeleted,
        "actualStart": actualStart,
        "firstBreak": firstBreak,
        "afterFirstBreakIn": afterFirstBreakIn,
        "secondBreak": secondBreak,
        "afterSecondBreakIn": afterSecondBreakIn,
        "actualEnd": actualEnd,
        "mealPenalty": mealPenalty,
        "oT": oT,
        "dT": dT,
        "notes": notes,
        "estimateAppliedRate": estimateAppliedRate,
        "numberOfHours": numberOfHours,
        "isHalfdayHours": isHalfdayHours,
        "isHalfDayManualOverride": isHalfDayManualOverride,
        "reImbursement": reImbursement == null
            ? []
            : List<dynamic>.from(reImbursement!.map((x) => x.toJson())),
        "positionData": positionData?.toJson(),
        "_id": positionId,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "totalAmount": totalAmount,
      };
}

class PositionData {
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
        id: json["id"],
        positionName: json["positionName"],
        positionDescription: json["positionDescription"],
        positionBrief: json["positionBrief"],
        equipmentRequired: json["equipmentRequired"] == null
            ? []
            : List<String>.from(json["equipmentRequired"]!.map((x) => x)),
        tag: json["tag"] == null
            ? []
            : List<String>.from(json["tag"]!.map((x) => x)),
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
        "equipmentRequired": equipmentRequired == null
            ? []
            : List<dynamic>.from(equipmentRequired!.map((x) => x)),
        "tag": tag == null ? [] : List<dynamic>.from(tag!.map((x) => x)),
        "defaultRate": defaultRate,
        "contractorRate": contractorRate,
        "contractorCount": contractorCount,
        "isActive": isActive,
        "isTeamLead": isTeamLead,
        "isDeleted": isDeleted,
      };
}

class ReImbursement {
  final String? reImbursementStatus;
  final String? reImbursementType;
  final String? expanseDate;
  final int? claimAmount;
  final int? approvedAmount;
  final String? notes;
  final List<ParkingImage>? parkingImage;
  final String? gearDescription;
  final String? explanation;
  final String? reImbursementCategoryType;
  final bool? reImburseAddInClientInvoice;
  final String? id;
  final String? createdAt;
  final String? updatedAt;

  ReImbursement({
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
    this.id,
    this.createdAt,
    this.updatedAt,
  });

  factory ReImbursement.fromJson(Map<String, dynamic> json) => ReImbursement(
        reImbursementStatus: json["reImbursementStatus"],
        reImbursementType: json["reImbursementType"],
        expanseDate: json["expanseDate"],
        claimAmount: json["claimAmount"],
        approvedAmount: json["approvedAmount"],
        notes: json["notes"],
        parkingImage: json["parkingImage"] == null
            ? []
            : List<ParkingImage>.from(
                json["parkingImage"]!.map((x) => ParkingImage.fromJson(x))),
        gearDescription: json["gearDescription"],
        explanation: json["explanation"],
        reImbursementCategoryType: json["reImbursementCategoryType"],
        reImburseAddInClientInvoice: json["reImburseAddInClientInvoice"],
        id: json["_id"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
      );

  Map<String, dynamic> toJson() => {
        "reImbursementStatus": reImbursementStatus,
        "reImbursementType": reImbursementType,
        "expanseDate": expanseDate,
        "claimAmount": claimAmount,
        "approvedAmount": approvedAmount,
        "notes": notes,
        "parkingImage": parkingImage == null
            ? []
            : List<dynamic>.from(parkingImage!.map((x) => x.toJson())),
        "gearDescription": gearDescription,
        "explanation": explanation,
        "reImbursementCategoryType": reImbursementCategoryType,
        "reImburseAddInClientInvoice": reImburseAddInClientInvoice,
        "_id": id,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
      };
}

class ParkingImage {
  final String? url;
  final String? key;
  final String? fileName;
  final String? id;

  ParkingImage({
    this.url,
    this.key,
    this.fileName,
    this.id,
  });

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

class Tax {
  final String? taxName;
  final int? taxValue;

  Tax({
    this.taxName,
    this.taxValue,
  });

  factory Tax.fromJson(Map<String, dynamic> json) => Tax(
        taxName: json["taxName"],
        taxValue: json["taxValue"],
      );

  Map<String, dynamic> toJson() => {
        "taxName": taxName,
        "taxValue": taxValue,
      };
}

class Terms {
  final int? halfDayHours;
  final int? fullDayHours;
  final int? overTimeHours;

  Terms({
    this.halfDayHours,
    this.fullDayHours,
    this.overTimeHours,
  });

  factory Terms.fromJson(Map<String, dynamic> json) => Terms(
        halfDayHours: json["halfDayHours"],
        fullDayHours: json["fullDayHours"],
        overTimeHours: json["overTimeHours"],
      );

  Map<String, dynamic> toJson() => {
        "halfDayHours": halfDayHours,
        "fullDayHours": fullDayHours,
        "overTimeHours": overTimeHours,
      };
}

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
