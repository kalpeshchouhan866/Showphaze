import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/sow_detail_model.dart';

class AssignedContractors {
  int? status;
  String? message;
  bool? success;
  List<Contractor>? contractors;
  int? total;

  AssignedContractors({
    this.status,
    this.message,
    this.success,
    this.contractors,
    this.total,
  });

  factory AssignedContractors.fromJson(Map<String, dynamic> json) =>
      AssignedContractors(
        status: json["status"],
        message: json["message"],
        success: json["success"],
        contractors: json["contractors"] == null
            ? []
            : List<Contractor>.from(
                json["contractors"]!.map((x) => Contractor.fromJson(x))),
        total: json["total"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "success": success,
        "contractors": contractors == null
            ? []
            : List<dynamic>.from(contractors!.map((x) => x.toJson())),
        "total": total,
      };
}

class Contractor {
  String? id;
  String? contractorId;
  String? contractorName;
  String? firstName;
  String? lastName;
  String? middleName;
  String? city;
  String? state;
  String? email;
  String? mobile;
  String? workBookId;
  bool? isApproved;
  ApprovedBy? approvedBy;
  String? approvedOn; // sometimes ISO string, sometimes timestamp number
  String? companyName;
  bool? isGustoApproved;
  ApprovedBy? gustoApprovedBy;
  String? gustoApprovedOn;
  String? contractorType;
  bool? isActive;
  bool? smsPermissionStatus;
  bool? smsConsentStatusBySms;
  bool? smsOptedOut;
  String? preferredName;
  String? preferredname;
  String? abbreviatedCityName;
  String? abbreviatedStateName;
  String? profileId;
  bool? isADPCompleted;
  bool? isPersonalInformationAdded;
  bool? isAgreementAccepted;
  bool? isRoleInformationAdded;

  List<PositionsDetails>? positionNames;

  // SOW & PO arrays (they have the same length as positionNames)
  List<bool>? sowLinkSend;
  List<bool>? sowGenerated;
  List<String?>? sowLinks;

  List<bool>? poLinkSend;
  List<bool>? poGenerated;
  List<String?>? poLinks;

  bool? isContractorRestricted;
  bool? isContractorFlagged;
  String? flaggedRemark;
  String? restrictedRemark;

  Contractor({
    this.contractorId,
    this.id,
    this.contractorName,
    this.firstName,
    this.lastName,
    this.middleName,
    this.city,
    this.state,
    this.email,
    this.mobile,
    this.workBookId,
    this.isApproved,
    this.approvedBy,
    this.approvedOn,
    this.companyName,
    this.isGustoApproved,
    this.gustoApprovedBy,
    this.gustoApprovedOn,
    this.contractorType,
    this.isActive,
    this.smsPermissionStatus,
    this.smsConsentStatusBySms,
    this.smsOptedOut,
    this.preferredName,
    this.preferredname,
    this.abbreviatedCityName,
    this.abbreviatedStateName,
    this.positionNames,
    this.sowLinkSend,
    this.sowGenerated,
    this.sowLinks,
    this.poLinkSend,
    this.poGenerated,
    this.poLinks,
    this.isContractorRestricted,
    this.isContractorFlagged,
    this.flaggedRemark,
    this.restrictedRemark,
    this.profileId,
    this.isADPCompleted,
    this.isPersonalInformationAdded,
    this.isAgreementAccepted,
    this.isRoleInformationAdded,
  });

  factory Contractor.fromJson(Map<String, dynamic> json) => Contractor(
        contractorId: json["contractorId"],
        id: json["contractorId"],
        contractorName: json["contractorName"],
        firstName: json["firstName"],
        lastName: json["lastName"],
        middleName: json["middleName"],
        city: json["city"],
        state: json["state"],
        email: json["email"],
        mobile: json["mobile"],
        workBookId: json["workBookId"],
        isApproved: json["isApproved"],
        approvedBy: json["approvedBy"] == null ||
                json["approvedBy"].runtimeType == String
            ? null
            : ApprovedBy.fromJson(json["approvedBy"]),
        approvedOn: json["approvedOn"]?.toString(),
        companyName: json["companyName"],
        isGustoApproved: json["isGustoApproved"],
        gustoApprovedBy: json["gustoApprovedBy"] is Map
            ? ApprovedBy.fromJson(json["gustoApprovedBy"])
            : null,
        gustoApprovedOn: json["gustoApprovedOn"]?.toString(),
        contractorType: json["contractorType"],
        isActive: json["isActive"],
        smsPermissionStatus: json["smsPermissionStatus"],
        smsConsentStatusBySms: json["smsConsentStatusBySms"],
        smsOptedOut: json['smsOptedOut'],
        preferredName: json["preferredName"],
        preferredname: json["preferredname"],
        abbreviatedCityName: json["abbreviatedCityName"],
        abbreviatedStateName: json["abbreviatedStateName"],
        positionNames: json["positionNames"] == null
            ? []
            : List<PositionsDetails>.from(json["positionNames"]!
                .map((x) => PositionsDetails.fromJson(x))),
        sowLinkSend: json["SowLinkSend"] == null
            ? []
            : List<bool>.from(json["SowLinkSend"]!.map((x) => x)),
        sowGenerated: json["SowGenerated"] == null
            ? []
            : List<bool>.from(json["SowGenerated"]!.map((x) => x)),
        sowLinks: json["SowLinks"] == null
            ? []
            : List<String?>.from(json["SowLinks"]!.map((x) => x)),
        poLinkSend: json["POLinkSend"] == null
            ? []
            : List<bool>.from(json["POLinkSend"]!.map((x) => x)),
        poGenerated: json["POGenerated"] == null
            ? []
            : List<bool>.from(json["POGenerated"]!.map((x) => x)),
        poLinks: json["POLinks"] == null
            ? []
            : List<String?>.from(json["POLinks"]!.map((x) => x)),
        isContractorRestricted: json["isContractorRestricted"],
        isContractorFlagged: json["isContractorFlagged"],
        flaggedRemark: json["flaggedRemark"],
        restrictedRemark: json["restrictedRemark"],
        profileId: json["profileId"],
        isADPCompleted: json["isADPCompleted"],
        isPersonalInformationAdded: json["isPersonalInformationAdded"],
        isAgreementAccepted: json["isAgreementAccepted"],
        isRoleInformationAdded: json["isRoleInformationAdded"],
      );

  Map<String, dynamic> toJson() => {
        "contractorId": contractorId,
        "id": id,
        "contractorName": contractorName,
        "firstName": firstName,
        "lastName": lastName,
        "middleName": middleName,
        "city": city,
        "state": state,
        "email": email,
        "mobile": mobile,
        "workBookId": workBookId,
        "isApproved": isApproved,
        "approvedBy": approvedBy?.toJson(),
        "approvedOn": approvedOn,
        "companyName": companyName,
        "isGustoApproved": isGustoApproved,
        "gustoApprovedBy": gustoApprovedBy?.toJson(),
        "gustoApprovedOn": gustoApprovedOn,
        "contractorType": contractorType,
        "isActive": isActive,
        "smsPermissionStatus": smsPermissionStatus,
        "smsConsentStatusBySms": smsConsentStatusBySms,
        "smsOptedOut": smsOptedOut,
        "preferredName": preferredName,
        "preferredname": preferredname,
        "abbreviatedCityName": abbreviatedCityName,
        "abbreviatedStateName": abbreviatedStateName,
        "positionNames": positionNames == null
            ? []
            : List<dynamic>.from(positionNames!.map((x) => x.toJson())),
        "SowLinkSend": sowLinkSend,
        "SowGenerated": sowGenerated,
        "SowLinks": sowLinks,
        "POLinkSend": poLinkSend,
        "POGenerated": poGenerated,
        "POLinks": poLinks,
        "isContractorRestricted": isContractorRestricted,
        "isContractorFlagged": isContractorFlagged,
        "flaggedRemark": flaggedRemark,
        "restrictedRemark": restrictedRemark,
        "profileId": profileId,
        "workBookId": workBookId,
        "isADPCompleted": isADPCompleted,
        "isPersonalInformationAdded": isPersonalInformationAdded,
        "isAgreementAccepted": isAgreementAccepted,
        "isRoleInformationAdded": isRoleInformationAdded,
      };
}

class ApprovedBy {
  String? name;
  String? userId;

  ApprovedBy({this.name, this.userId});

  factory ApprovedBy.fromJson(Map<String, dynamic> json) => ApprovedBy(
        name: json["name"],
        userId: json["userId"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "userId": userId,
      };
}

// class PositionDetail {
//   String? positionName;
//   String? startDate;
//   DateTime? timeIn;
//   DateTime? timeOut;
//   DateTime? actualStart;
//   DateTime? actualEnd;
//   LatestPODocId? latestPODocId;

//   PositionDetail({
//     this.positionName,
//     this.startDate,
//     this.timeIn,
//     this.timeOut,
//     this.actualStart,
//     this.actualEnd,
//     this.latestPODocId,
//   });

//   factory PositionDetail.fromJson(Map<String, dynamic> json) => PositionDetail(
//         positionName: json["positionName"],
//         startDate: json["startDate"],
//         timeIn: json["timeIn"] == null ? null : DateTime.parse(json["timeIn"]),
//         timeOut: json["timeOut"] == null ? null : DateTime.parse(json["timeOut"]),
//         actualStart: json["actualStart"] == null ? null : DateTime.parse(json["actualStart"]),
//         actualEnd: json["actualEnd"] == null ? null : DateTime.parse(json["actualEnd"]),
//         latestPODocId: json["latestPODocId"] == null
//             ? null
//             : LatestPODocId.fromJson(json["latestPODocId"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "positionName": positionName,
//         "startDate": startDate,
//         "timeIn": timeIn?.toIso8601String(),
//         "timeOut": timeOut?.toIso8601String(),
//         "actualStart": actualStart?.toIso8601String(),
//         "actualEnd": actualEnd?.toIso8601String(),
//         "latestPODocId": latestPODocId?.toJson(),
//       };
// }
