// To parse this JSON data, do
//
//     final invoiceResponse = invoiceResponseFromJson(jsonString);

import 'package:showphaze/network/model/estimate_response_model.dart';
import 'package:showphaze/network/model/new_request_details_position_list.dart';

class InvoiceResponse {
  String? configId;
  bool? isMasterConfig;
  Invoice? invoice;

  InvoiceResponse({
    this.configId,
    this.isMasterConfig,
    this.invoice,
  });

  factory InvoiceResponse.fromJson(Map<String, dynamic> json) =>
      InvoiceResponse(
        configId: json["configId"],
        isMasterConfig: json["isMasterConfig"],
        invoice:
            json["invoice"] == null ? null : Invoice.fromJson(json["invoice"]),
      );

  Map<String, dynamic> toJson() => {
        "configId": configId,
        "isMasterConfig": isMasterConfig,
        "invoice": invoice?.toJson(),
      };
}

class Invoice {
  String? id;
  String? eventId;
  String? userId;
  List<dynamic>? secUserIds;
  List<dynamic>? estimate;
  double? grandTotalEstimate;
  Tax? tax;
  Terms? terms;
  String? inVoiceNumber;
  String? poNumber;
  Configurations? configurations;
  ContactInformation? contactInformation;
  List<Session>? sessions;
  bool? isEstimateApproved;
  bool? isRevisedEstimateGenerated;
  bool? approved;
  bool? clientApproved;
  InvoiceGeneratedBy? invoiceGeneratedBy;
  DateTime? invoiceGeneratedAt;
  List<ConfigurationId>? configurationIds;
  double? grandTotalInvoice;
  String? invoiceType;
  List<ReimbursementCategoryTotal>? reimbursementCategoryTotals;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  List<dynamic>? extraInvoiceEmails;

  Invoice({
    this.id,
    this.eventId,
    this.userId,
    this.secUserIds,
    this.estimate,
    this.grandTotalEstimate,
    this.tax,
    this.terms,
    this.inVoiceNumber,
    this.poNumber,
    this.configurations,
    this.contactInformation,
    this.sessions,
    this.isEstimateApproved,
    this.isRevisedEstimateGenerated,
    this.approved,
    this.clientApproved,
    this.invoiceGeneratedBy,
    this.invoiceGeneratedAt,
    this.configurationIds,
    this.grandTotalInvoice,
    this.invoiceType,
    this.reimbursementCategoryTotals,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.extraInvoiceEmails,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) => Invoice(
        id: json["_id"],
        eventId: json["eventId"],
        userId: json["userId"],
        secUserIds: json["secUserIds"] == null
            ? []
            : List<dynamic>.from(json["secUserIds"]!.map((x) => x)),
        estimate: json["estimate"] == null
            ? []
            : List<dynamic>.from(json["estimate"]!.map((x) => x)),
        grandTotalEstimate: (json["grandTotalEstimate"] as num?)?.toDouble(),
        tax: json["tax"] == null ? null : Tax.fromJson(json["tax"]),
        terms: json["terms"] == null ? null : Terms.fromJson(json["terms"]),
        inVoiceNumber: json["inVoiceNumber"],
        poNumber: json["PONumber"],
        configurations: json["configurations"] == null
            ? null
            : Configurations.fromJson(json["configurations"]),
        contactInformation: json["contactInformation"] == null
            ? null
            : ContactInformation.fromJson(json["contactInformation"]),
        sessions: json["sessions"] == null
            ? []
            : List<Session>.from(
                json["sessions"]!.map((x) => Session.fromJson(x))),
        isEstimateApproved: json["isEstimateApproved"],
        isRevisedEstimateGenerated: json["isRevisedEstimateGenerated"],
        approved: json["approved"],
        clientApproved: json["clientApproved"],
        invoiceGeneratedBy: json["invoiceGeneratedBy"] == null
            ? null
            : InvoiceGeneratedBy.fromJson(json["invoiceGeneratedBy"]),
        invoiceGeneratedAt: json["invoiceGeneratedAt"] == null
            ? null
            : DateTime.parse(json["invoiceGeneratedAt"]),
        configurationIds: json["configurationIds"] == null
            ? []
            : List<ConfigurationId>.from(json["configurationIds"]!
                .map((x) => ConfigurationId.fromJson(x))),
        grandTotalInvoice: json["grandTotalInvoice"]?.toDouble(),
        invoiceType: json["invoiceType"],
        reimbursementCategoryTotals: json["reimbursementCategoryTotals"] == null
            ? []
            : List<ReimbursementCategoryTotal>.from(
                json["reimbursementCategoryTotals"]!
                    .map((x) => ReimbursementCategoryTotal.fromJson(x))),
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        extraInvoiceEmails: json["extraInvoiceEmails"] == null
            ? []
            : List<dynamic>.from(json["extraInvoiceEmails"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "eventId": eventId,
        "userId": userId,
        "secUserIds": secUserIds == null
            ? []
            : List<dynamic>.from(secUserIds!.map((x) => x)),
        "estimate":
            estimate == null ? [] : List<dynamic>.from(estimate!.map((x) => x)),
        "grandTotalEstimate": grandTotalEstimate,
        "tax": tax?.toJson(),
        "terms": terms?.toJson(),
        "inVoiceNumber": inVoiceNumber,
        "PONumber": poNumber,
        "configurations": configurations?.toJson(),
        "contactInformation": contactInformation?.toJson(),
        "sessions": sessions == null
            ? []
            : List<dynamic>.from(sessions!.map((x) => x.toJson())),
        "isEstimateApproved": isEstimateApproved,
        "isRevisedEstimateGenerated": isRevisedEstimateGenerated,
        "approved": approved,
        "clientApproved": clientApproved,
        "invoiceGeneratedBy": invoiceGeneratedBy?.toJson(),
        "invoiceGeneratedAt": invoiceGeneratedAt?.toIso8601String(),
        "configurationIds": configurationIds == null
            ? []
            : List<dynamic>.from(configurationIds!.map((x) => x.toJson())),
        "grandTotalInvoice": grandTotalInvoice,
        "invoiceType": invoiceType,
        "reimbursementCategoryTotals": reimbursementCategoryTotals == null
            ? []
            : List<dynamic>.from(
                reimbursementCategoryTotals!.map((x) => x.toJson())),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "extraInvoiceEmails": extraInvoiceEmails == null
            ? []
            : List<dynamic>.from(extraInvoiceEmails!.map((x) => x)),
      };
}

class ConfigurationId {
  String? configurationIdId;
  String? id;

  ConfigurationId({
    this.configurationIdId,
    this.id,
  });

  factory ConfigurationId.fromJson(Map<String, dynamic> json) =>
      ConfigurationId(
        configurationIdId: json["id"],
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "id": configurationIdId,
        "_id": id,
      };
}

class InvoiceGeneratedBy {
  String? userId;
  String? userRole;
  String? name;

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
  String? firstName;
  String? lastName;
  String? mobile;
  String? email;
  String? company;
  bool? isDeleted;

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
  List<Reimbursement>? reimbursements;
  String? sessionId;
  String? sessionName;
  String? id;
  DateTime? createdAt;
  DateTime? updatedAt;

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
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "reimbursements": reimbursements == null
            ? []
            : List<dynamic>.from(reimbursements!.map((x) => x.toJson())),
        "sessionId": sessionId,
        "sessionName": sessionName,
        "_id": id,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
      };
}

class Reimbursement {
  String? reImbursementCategoryType;
  int? totalApprovedAmount;
  String? id;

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

class Session {
  String? id;
  String? sessionName;
  String? sessionStart;
  String? sessionEnd;
  String? sessionContactPoint;
  String? mobile;
  bool? isDeleted;
  List<PositionsDetails>? positions;
  String? sessionId;
  String? meetingLocation;

  Session({
    this.id,
    this.sessionName,
    this.sessionStart,
    this.sessionEnd,
    this.sessionContactPoint,
    this.mobile,
    this.isDeleted,
    this.positions,
    this.sessionId,
    this.meetingLocation,
  });

  factory Session.fromJson(Map<String, dynamic> json) => Session(
        id: json["_id"],
        sessionName: json["sessionName"],
        sessionStart:
            json["sessionStart"] == null ? null : json["sessionStart"],
        sessionEnd: json["sessionEnd"] == null ? null : json["sessionEnd"],
        sessionContactPoint: json["sessionContactPoint"],
        mobile: json["mobile"],
        isDeleted: json["isDeleted"],
        positions: json["position"] == null
            ? []
            : List<PositionsDetails>.from(
                json["position"]!.map((x) => PositionsDetails.fromJson(x))),
        sessionId: json["_id"],
        meetingLocation: json["meetingLocation"],
      );

  Map<String, dynamic> toJson() => {
        "Id": id,
        "sessionName": sessionName,
        "sessionStart": sessionStart,
        "sessionEnd": sessionEnd,
        "sessionContactPoint": sessionContactPoint,
        "mobile": mobile,
        "isDeleted": isDeleted,
        "position": positions == null
            ? []
            : List<dynamic>.from(positions!.map((x) => x.toJson())),
        "_id": sessionId,
        "meetingLocation": meetingLocation,
      };
}

// class Position {
//   String? assignedContractor;
//   String? positionPositionId;
//   String? id;
//   String? positionName;
//   DateTime? startDate;
//   String? timeIn;
//   String? timeOut;
//   int? quantity;
//   String? complexity;
//   String? selectOption;
//   String? ppeRequirements;
//   String? additionalComments;
//   String? attire;
//   String? assignedBy;
//   bool? isDeleted;
//   String? actualStart;
//   String? actualEnd;
//   String? mealPenalty;
//   String? oT;
//   String? dT;
//   int? numberOfHours;
//   bool? isHalfdayHours;
//   bool? isHalfDayManualOverride;
//   List<ReImbursement>? reImbursement;
//   PositionData? positionData;
//   String? positionId;
//   DateTime? createdAt;
//   DateTime? updatedAt;
//   String? contractorName;
//   int? estimateAppliedRate;

//   Position({
//     this.assignedContractor,
//     this.positionPositionId,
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
//     this.assignedBy,
//     this.isDeleted,
//     this.actualStart,
//     this.actualEnd,
//     this.mealPenalty,
//     this.oT,
//     this.dT,
//     this.numberOfHours,
//     this.isHalfdayHours,
//     this.isHalfDayManualOverride,
//     this.reImbursement,
//     this.positionData,
//     this.positionId,
//     this.createdAt,
//     this.updatedAt,
//     this.contractorName,
//     this.estimateAppliedRate,
//   });

//   factory Position.fromJson(Map<String, dynamic> json) => Position(
//         assignedContractor: json["assignedContractor"],
//         positionPositionId: json["positionId"],
//         id: json["Id"],
//         positionName: json["positionName"],
//         startDate: json["startDate"] == null
//             ? null
//             : DateTime.parse(json["startDate"]),
//         timeIn: json["timeIn"],
//         timeOut: json["timeOut"],
//         quantity: json["quantity"],
//         complexity: json["complexity"],
//         selectOption: json["selectOption"],
//         ppeRequirements: json["PPE_Requirements"],
//         additionalComments: json["additionalComments"],
//         attire: json["attire"],
//         assignedBy: json["assignedBy"],
//         isDeleted: json["isDeleted"],
//         actualStart: json["actualStart"],
//         actualEnd: json["actualEnd"],
//         mealPenalty: json["mealPenalty"],
//         oT: json["oT"],
//         dT: json["dT"],
//         numberOfHours: json["numberOfHours"],
//         isHalfdayHours: json["isHalfdayHours"],
//         isHalfDayManualOverride: json["isHalfDayManualOverride"],
//         reImbursement: json["reImbursement"] == null
//             ? []
//             : List<ReImbursement>.from(
//                 json["reImbursement"]!.map((x) => ReImbursement.fromJson(x))),
//         positionData: json["positionData"] == null
//             ? null
//             : PositionData.fromJson(json["positionData"]),
//         positionId: json["_id"],
//         createdAt: json["createdAt"] == null
//             ? null
//             : DateTime.parse(json["createdAt"]),
//         updatedAt: json["updatedAt"] == null
//             ? null
//             : DateTime.parse(json["updatedAt"]),
//         contractorName: json["contractorName"],
//         estimateAppliedRate: json["estimateAppliedRate"],
//       );

//   Map<String, dynamic> toJson() => {
//         "assignedContractor": assignedContractor,
//         "positionId": positionPositionId,
//         "Id": id,
//         "positionName": positionName,
//         "startDate":
//             "${startDate!.year.toString().padLeft(4, '0')}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}",
//         "timeIn": timeIn,
//         "timeOut": timeOut,
//         "quantity": quantity,
//         "complexity": complexity,
//         "selectOption": selectOption,
//         "PPE_Requirements": ppeRequirements,
//         "additionalComments": additionalComments,
//         "attire": attire,
//         "assignedBy": assignedBy,
//         "isDeleted": isDeleted,
//         "actualStart": actualStart,
//         "actualEnd": actualEnd,
//         "mealPenalty": mealPenalty,
//         "oT": oT,
//         "dT": dT,
//         "numberOfHours": numberOfHours,
//         "isHalfdayHours": isHalfdayHours,
//         "isHalfDayManualOverride": isHalfDayManualOverride,
//         "reImbursement": reImbursement == null
//             ? []
//             : List<dynamic>.from(reImbursement!.map((x) => x.toJson())),
//         "positionData": positionData?.toJson(),
//         "_id": positionId,
//         "createdAt": createdAt?.toIso8601String(),
//         "updatedAt": updatedAt?.toIso8601String(),
//         "contractorName": contractorName,
//         "estimateAppliedRate": estimateAppliedRate,
//       };
// }

// class PositionData {
//   String? id;
//   String? positionName;
//   String? positionDescription;
//   String? positionBrief;
//   List<String>? equipmentRequired;
//   List<String>? tag;
//   int? defaultRate;
//   int? contractorRate;
//   int? contractorCount;
//   bool? isActive;
//   bool? isTeamLead;
//   bool? isDeleted;

//   PositionData({
//     this.id,
//     this.positionName,
//     this.positionDescription,
//     this.positionBrief,
//     this.equipmentRequired,
//     this.tag,
//     this.defaultRate,
//     this.contractorRate,
//     this.contractorCount,
//     this.isActive,
//     this.isTeamLead,
//     this.isDeleted,
//   });

//   factory PositionData.fromJson(Map<String, dynamic> json) => PositionData(
//         id: json["id"],
//         positionName: json["positionName"],
//         positionDescription: json["positionDescription"],
//         positionBrief: json["positionBrief"],
//         equipmentRequired: json["equipmentRequired"] == null
//             ? []
//             : List<String>.from(json["equipmentRequired"]!.map((x) => x)),
//         tag: json["tag"] == null
//             ? []
//             : List<String>.from(json["tag"]!.map((x) => x)),
//         defaultRate: json["defaultRate"],
//         contractorRate: json["contractorRate"],
//         contractorCount: json["contractorCount"],
//         isActive: json["isActive"],
//         isTeamLead: json["isTeamLead"],
//         isDeleted: json["isDeleted"],
//       );

//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "positionName": positionName,
//         "positionDescription": positionDescription,
//         "positionBrief": positionBrief,
//         "equipmentRequired": equipmentRequired == null
//             ? []
//             : List<dynamic>.from(equipmentRequired!.map((x) => x)),
//         "tag": tag == null ? [] : List<dynamic>.from(tag!.map((x) => x)),
//         "defaultRate": defaultRate,
//         "contractorRate": contractorRate,
//         "contractorCount": contractorCount,
//         "isActive": isActive,
//         "isTeamLead": isTeamLead,
//         "isDeleted": isDeleted,
//       };
// }

class ReImbursement {
  String? reImbursementStatus;
  String? reImbursementType;
  DateTime? expanseDate;
  int? claimAmount;
  int? approvedAmount;
  String? notes;
  List<ParkingImage>? parkingImage;
  String? gearDescription;
  String? explanation;
  String? reImbursementCategoryType;
  bool? reImburseAddInClientInvoice;
  InvoiceGeneratedBy? reImbursementApprovedBy;
  DateTime? reImbursementApprovedOn;
  String? id;
  DateTime? createdAt;
  DateTime? updatedAt;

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
    this.reImbursementApprovedBy,
    this.reImbursementApprovedOn,
    this.id,
    this.createdAt,
    this.updatedAt,
  });

  factory ReImbursement.fromJson(Map<String, dynamic> json) => ReImbursement(
        reImbursementStatus: json["reImbursementStatus"],
        reImbursementType: json["reImbursementType"],
        expanseDate: json["expanseDate"] == null
            ? null
            : DateTime.parse(json["expanseDate"]),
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
        reImbursementApprovedBy: json["reImbursementApprovedBy"] == null
            ? null
            : InvoiceGeneratedBy.fromJson(json["reImbursementApprovedBy"]),
        reImbursementApprovedOn: json["reImbursementApprovedOn"] == null
            ? null
            : DateTime.parse(json["reImbursementApprovedOn"]),
        id: json["_id"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "reImbursementStatus": reImbursementStatus,
        "reImbursementType": reImbursementType,
        "expanseDate": expanseDate?.toIso8601String(),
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
        "reImbursementApprovedBy": reImbursementApprovedBy?.toJson(),
        "reImbursementApprovedOn": reImbursementApprovedOn?.toIso8601String(),
        "_id": id,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
      };
}

class ParkingImage {
  String? url;
  String? key;
  String? fileName;
  String? id;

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
  String? taxName;
  int? taxValue;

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
  int? halfDayHours;
  int? fullDayHours;
  int? overTimeHours;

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
