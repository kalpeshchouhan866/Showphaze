import 'package:showphaze/network/model/admin_model/airport.dart';
import 'package:showphaze/network/model/admin_model/contractor_agreements_model.dart';

class Contractor {
  final ApprovedBy? approvedBy;
  final GustoApprovedBy? gustoApprovedBy;
  final EmailNotificationPreference? emailNotificationPreference;
  final String? id;
  final String? firstName;
  final String? middleName;
  final String? lastName;
  final String? email;
  final String? mailingAddress;
  final String? mobile;
  final String? state;
  final String? city;
  final String? zipCode;
  final String? einNumber;
  final List<String>? citiesAbleToWork;
  final String? companyName;
  final String? preferredName;
  final String? preferredname;
  final String? abbreviatedStateName;
  final String? abbreviatedCityName;
  String? profileId;
  num? age;
  String? dateOfBirth;
  String? emergencyContactName;
  String? emergencyContactNumber;
  String? workBookId;

  final String? userRole;
  final bool? isActive;
  final bool? isDeleted;
  final bool? isApproved;
  final bool? profileCompleted;
  final bool? isGustoApproved;
  final bool? isTwoFactorAuthentication;
  final bool? otpUsed;
  final bool? ownCompany;
  final bool? workIndividual;
  final bool? isContractorFlagged;
  final String? flaggedRemark;
  final String? restrictedRemark;
  final bool? isContractorRestricted;
  final bool? isADPCompleted;
  final bool? isOnBoarding;
  final bool? isContractorFormCompleted;
  final bool? isPersonalInformationAdded;
  final bool? isCareerGoalsAdded;
  final bool? isRoleInformationAdded;
  final bool? isNewContractor;
  final bool? canPositionEdit;
  final bool? isAccountDeletedByUser;
  final String? userDeletedAccountAt;
  final String? userReRegisterAt;
  final bool? inviteContractor;
  final ApprovedBy? contractorAddedBy;
  final bool? smsPermissionStatus;
  final bool? smsOptedOut;
  final bool? isBusinessProfile;
  final String? thirdPartyContractorId;
  final bool? canManageGusto;
  final bool? smsConsentStatusBySms;
  final bool? isAgreementAccepted;
  String? contractorType;
  final List<PreferredAirport>? preferredAirports;
  final List<AirportId>? preferredAirportIds;
  final List<AirportId>? additionalAirportIds;
  List<AirportsDetail>? preferredAirportsDetails;
  List<AirportsDetail>? additionalAirportsDetails;

  final List<String>? deviceToken;
  final List<String>? preferredPositions;
  final List<RoleExperience>? roleExperience;
  final List<Certification>? certifications;
  final String? profileImage;
  final String? resume;
  final String? insuranceCertificate;
  final String? createdAt;
  final String? updatedAt;
  final int? v;
  final String? certificatesAccreditations;
  final List<PreferredPieceOfGear>? preferredPiecesOfGear;

  final String? rolesWorked;
  final String? careerHighlights;
  final String? professionalGoals;
  final String? approvedOn;
  final String? gustoApprovedOn;
  final List<String>? matchReason;
  final List<GustoData>? gustoData;
  final ContractorAgreementsModel? contractorAgreementId;
  Contractor(
      {this.approvedBy,
      this.gustoApprovedBy,
      this.emailNotificationPreference,
      this.id,
      this.firstName,
      this.middleName,
      this.lastName,
      this.email,
      this.profileCompleted,
      this.mailingAddress,
      this.mobile,
      this.state,
      this.city,
      this.zipCode,
      this.einNumber,
      this.citiesAbleToWork,
      this.contractorType,
      this.companyName,
      this.userRole,
      this.isActive,
      this.isDeleted,
      this.preferredName,
      this.preferredname,
      this.isApproved,
      this.isGustoApproved,
      this.isTwoFactorAuthentication,
      this.certifications,
      this.otpUsed,
      this.ownCompany,
      this.workIndividual,
      this.isContractorFlagged,
      this.flaggedRemark,
      this.restrictedRemark,
      this.isContractorRestricted,
      this.isOnBoarding,
      this.isContractorFormCompleted,
      this.isPersonalInformationAdded,
      this.isCareerGoalsAdded,
      this.isRoleInformationAdded,
      this.isNewContractor,
      this.deviceToken,
      this.preferredPositions,
      this.roleExperience,
      this.profileImage,
      this.resume,
      this.insuranceCertificate,
      this.createdAt,
      this.updatedAt,
      this.v,
      this.certificatesAccreditations,
      this.preferredPiecesOfGear,
      this.rolesWorked,
      this.careerHighlights,
      this.professionalGoals,
      this.approvedOn,
      this.gustoApprovedOn,
      this.isADPCompleted,
      this.preferredAirports,
      this.preferredAirportIds,
      this.additionalAirportIds,
      this.preferredAirportsDetails,
      this.additionalAirportsDetails,
      this.gustoData,
      this.matchReason,
      this.canPositionEdit,
      this.isAccountDeletedByUser,
      this.userDeletedAccountAt,
      this.userReRegisterAt,
      this.inviteContractor,
      this.contractorAddedBy,
      this.smsPermissionStatus,
      this.smsOptedOut,
      this.isBusinessProfile,
      this.thirdPartyContractorId,
      this.abbreviatedCityName,
      this.abbreviatedStateName,
      this.canManageGusto,
      this.smsConsentStatusBySms,
      this.isAgreementAccepted,
      this.profileId,
      this.age,
      this.dateOfBirth,
      this.emergencyContactName,
      this.emergencyContactNumber,
      this.workBookId,
      this.contractorAgreementId});

  factory Contractor.fromJson(Map<String, dynamic> json) {
    return Contractor(
      approvedBy: json['approvedBy'] != null
          ? ApprovedBy.fromJson(json['approvedBy'])
          : null,
      gustoApprovedBy: json['gustoApprovedBy'] != null
          ? GustoApprovedBy.fromJson(json['gustoApprovedBy'])
          : null,
      emailNotificationPreference: json['emailNotificationPreference'] != null
          ? EmailNotificationPreference.fromJson(
              json['emailNotificationPreference'])
          : null,
      id: json['_id'] as String?,
      firstName: json['firstName'] as String?,
      middleName: json['middleName'] as String?,
      lastName: json['lastName'] as String?,
      email: json['email'] as String?,
      mailingAddress: json['mailingAddress'] as String?,
      mobile: json['mobile'] as String?,
      state: json['state'] as String?,
      preferredName: json['preferredName'] as String?,
      preferredname: json['preferredname'] as String?,
      abbreviatedCityName: json['abbreviatedCityName'],
      abbreviatedStateName: json['abbreviatedStateName'],
      city: json['city'] as String?,
      zipCode: json['zipCode'] as String?,
      einNumber: json['einNumber'] != null ? json['einNumber'].toString() : "",
      citiesAbleToWork:
          (json['citiesAbleToWork'] as List?)?.map((e) => e as String).toList(),
      companyName:
          json.containsKey('companyName') ? json['companyName'] as String? : "",
      userRole: json['userRole'] as String?,
      isActive: json['isActive'] as bool?,
      isDeleted: json['isDeleted'] as bool?,
      isApproved: json['isApproved'] as bool? ?? false,
      profileCompleted: ((json['isContractorFormCompleted'] ?? false) &&
          (json['isPersonalInformationAdded'] ?? false) &&
          (json['isCareerGoalsAdded'] ?? false) &&
          (json['isRoleInformationAdded'] ?? false)),
      isGustoApproved: json['isGustoApproved'] as bool? ?? false,
      isTwoFactorAuthentication: json['isTwoFactorAuthentication'] as bool?,
      otpUsed: json['otpUsed'] as bool?,
      ownCompany: json['ownCompany'] as bool?,
      workIndividual: json['workIndividual'] as bool?,
      isContractorFlagged: json['isContractorFlagged'] as bool?,
      flaggedRemark: json['flaggedRemark'] as String?,
      restrictedRemark: json['restrictedRemark'] as String?,
      isContractorRestricted: json['isContractorRestricted'] as bool? ?? false,
      isADPCompleted: json['isADPCompleted'] as bool? ?? false,
      isOnBoarding: json['isOnBoarding'] as bool?,
      isContractorFormCompleted: json['isContractorFormCompleted'] as bool?,
      isPersonalInformationAdded: json['isPersonalInformationAdded'] as bool?,
      isCareerGoalsAdded: json['isCareerGoalsAdded'] as bool?,
      isRoleInformationAdded: json['isRoleInformationAdded'] as bool?,
      isNewContractor: json['isNewContractor'] as bool?,
      canPositionEdit: json['canPositionEdit'] as bool?,
      isAccountDeletedByUser: json['isAccountDeletedByUser'] as bool?,
      userDeletedAccountAt: json['userDeletedAccountAt'] as String?,
      userReRegisterAt: json['userReRegisterAt'] as String?,
      inviteContractor: json['inviteContractor'] as bool?,
      contractorAddedBy: json['contractorAddedBy'] != null
          ? ApprovedBy.fromJson(json['contractorAddedBy'])
          : null,
      smsPermissionStatus: json['smsPermissionStatus'] as bool?,
      smsOptedOut: json['smsOptedOut'] as bool?,
      isBusinessProfile: json['isBusinessProfile'] as bool?,
      thirdPartyContractorId: json['thirdPartyContractorId'] as String?,
      canManageGusto: json['canManageGusto'] as bool? ?? false,
      smsConsentStatusBySms: json['smsConsentStatusBySms'] as bool?,
      isAgreementAccepted: json['isAgreementAccepted'] as bool?,
      contractorType: json['contractorType'] as String?,
      preferredAirports: json["preferredAirports"] == null
          ? []
          : List<PreferredAirport>.from(json["preferredAirports"]!
              .map((x) => PreferredAirport.fromJson(x))),
      preferredAirportIds: json["preferredAirportIds"] == null
          ? []
          : List<AirportId>.from(
              json["preferredAirportIds"]!.map((x) => AirportId.fromJson(x))),
      additionalAirportIds: json["additionalAirportIds"] == null
          ? []
          : List<AirportId>.from(
              json["additionalAirportIds"]!.map((x) => AirportId.fromJson(x))),
      preferredAirportsDetails: json["preferredAirportsDetails"] == null
          ? []
          : List<AirportsDetail>.from(json["preferredAirportsDetails"]
              .map((x) => AirportsDetail.fromJson(x))),
      additionalAirportsDetails: json["additionalAirportsDetails"] == null
          ? []
          : List<AirportsDetail>.from(json["additionalAirportsDetails"]
              .map((x) => AirportsDetail.fromJson(x))),
      deviceToken:
          (json['deviceToken'] as List?)?.map((e) => e as String).toList(),
      preferredPositions:
          (json['preferredPositions'] as List<dynamic>?)?.map((e) {
                if (e is Map<String, dynamic>) {
                  return e['position'] as String? ?? '';
                }
                return '';
              }).toList() ??
              [],
      roleExperience: (json['roleExperience'] as List?)
          ?.map((e) => RoleExperience.fromJson(e as Map<String, dynamic>))
          .toList(),
      certifications: (json['certifications'] as List?)
          ?.map((e) => Certification.fromJson(e as Map<String, dynamic>))
          .toList(),
      profileImage: json['profileImage'] as String?,
      resume: json['resume'] as String?,
      insuranceCertificate: json['insuranceCertificate'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      v: json['__v'],
      certificatesAccreditations: json['certificatesAccreditations'] as String?,
      preferredPiecesOfGear: () {
        final raw = json['preferredPiecesOfGear'];
        if (raw is String) {
          return [PreferredPieceOfGear(positionName: raw)];
        } else if (raw is List) {
          return raw
              .map((e) => e is Map<String, dynamic>
                  ? PreferredPieceOfGear.fromJson(e)
                  : PreferredPieceOfGear(positionName: e.toString()))
              .toList();
        } else {
          return <PreferredPieceOfGear>[];
        }
      }(),
      rolesWorked: json['rolesWorked'] as String?,
      careerHighlights: json['careerHighlights'] as String?,
      professionalGoals: json['professionalGoals'] as String?,
      approvedOn: json['approvedOn'] as String?,
      gustoApprovedOn: json['gustoApprovedOn'] as String?,
      matchReason: json["matchReason"] == null
          ? []
          : List<String>.from(json["matchReason"]!.map((x) => x)),
      gustoData: json["gustoData"] == null
          ? []
          : List<GustoData>.from(
              json["gustoData"]!.map((x) => GustoData.fromJson(x))),
      profileId: json['profileId'],
      age: json['age'],
      dateOfBirth: json['dateOfBirth'],
      emergencyContactName: json['emergencyContactName'],
      emergencyContactNumber: json['emergencyContactNumber'],
      workBookId: json['workBookId'],
      contractorAgreementId: () {
        final raw = json['contractorAgreementId'];
        if (raw is Map<String, dynamic>) {
          return ContractorAgreementsModel.fromJson(raw);
        } else if (raw is String) {
          return ContractorAgreementsModel(id: raw);
        }
        return null;
      }(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'approvedBy': approvedBy?.toJson(),
      'gustoApprovedBy': gustoApprovedBy?.toJson(),
      'emailNotificationPreference': emailNotificationPreference?.toJson(),
      '_id': id,
      'firstName': firstName,
      'middleName': middleName,
      'lastName': lastName,
      'email': email,
      'mailingAddress': mailingAddress,
      'mobile': mobile,
      'state': state,
      'city': city,
      'zipCode': zipCode,
      'einNumber': einNumber,
      'citiesAbleToWork': citiesAbleToWork,
      'companyName': companyName,
      'userRole': userRole,
      'isActive': isActive,
      'isDeleted': isDeleted,
      'isApproved': isApproved,
      'profileCompleted': profileCompleted,
      'preferredName': preferredName,
      'preferredname': preferredname,
      'abbreviatedCityName': abbreviatedCityName,
      'abbreviatedStateName': abbreviatedStateName,
      'isGustoApproved': isGustoApproved,
      'isTwoFactorAuthentication': isTwoFactorAuthentication,
      'otpUsed': otpUsed,
      'ownCompany': ownCompany,
      'workIndividual': workIndividual,
      'isContractorFlagged': isContractorFlagged,
      'flaggedRemark': flaggedRemark,
      'restrictedRemark': restrictedRemark,
      'isContractorRestricted': isContractorRestricted,
      'isADPCompleted': isADPCompleted,
      'isOnBoarding': isOnBoarding,
      'isContractorFormCompleted': isContractorFormCompleted,
      'isPersonalInformationAdded': isPersonalInformationAdded,
      'isCareerGoalsAdded': isCareerGoalsAdded,
      'isRoleInformationAdded': isRoleInformationAdded,
      'contractorType': contractorType,
      'isNewContractor': isNewContractor,
      'canPositionEdit': canPositionEdit,
      'isAccountDeletedByUser': isAccountDeletedByUser,
      'userDeletedAccountAt': userDeletedAccountAt,
      'userReRegisterAt': userReRegisterAt,
      'inviteContractor': inviteContractor,
      'contractorAddedBy': contractorAddedBy?.toJson(),
      'smsPermissionStatus': smsPermissionStatus,
      'smsOptedOut': smsOptedOut,
      'isBusinessProfile': isBusinessProfile,
      'thirdPartyContractorId': thirdPartyContractorId,
      'canManageGusto': canManageGusto,
      'smsConsentStatusBySms': smsConsentStatusBySms,
      'isAgreementAccepted': isAgreementAccepted,
      'deviceToken': deviceToken,
      'preferredPositions': preferredPositions,
      'roleExperience': roleExperience?.map((e) => e.toJson()).toList(),
      'certifications': certifications?.map((e) => e.toJson()).toList(),
      'profileImage': profileImage,
      'resume': resume,
      'insuranceCertificate': insuranceCertificate,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': v,
      'certificatesAccreditations': certificatesAccreditations,
      'preferredPiecesOfGear':
          preferredPiecesOfGear?.map((e) => e.toJson()).toList(),
      'rolesWorked': rolesWorked,
      'careerHighlights': careerHighlights,
      'professionalGoals': professionalGoals,
      'approvedOn': approvedOn,
      'gustoApprovedOn': gustoApprovedOn,
      "matchReason": matchReason == null
          ? []
          : List<dynamic>.from(matchReason!.map((x) => x)),
      "preferredAirports": preferredAirports == null
          ? []
          : List<dynamic>.from(preferredAirports!.map((x) => x.toJson())),
      "preferredAirportsDetails":
          List<dynamic>.from(preferredAirportsDetails!.map((x) => x.toJson())),
      "additionalAirportsDetails":
          List<dynamic>.from(additionalAirportsDetails!.map((x) => x.toJson())),
      "gustoData": gustoData == null
          ? []
          : List<dynamic>.from(gustoData!.map((x) => x.toJson())),
      'profileId': profileId,
      'age': age,
      'dateOfBirth': dateOfBirth,
      'emergencyContactName': emergencyContactName,
      'emergencyContactNumber': emergencyContactNumber,
      'workBookId': workBookId,
      'contractorAgreementId': contractorAgreementId?.toJson(),
    };
  }
}

class PreferredPieceOfGear {
  final String? id;
  final String? positionName;
  final List<String>? equipments;

  PreferredPieceOfGear({this.id, this.positionName, this.equipments});

  factory PreferredPieceOfGear.fromJson(Map<String, dynamic> json) {
    return PreferredPieceOfGear(
      id: json['id'] as String?,
      positionName: json['positionName'] as String?,
      equipments:
          (json['equipments'] as List?)?.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'positionName': positionName,
      'equipments': equipments,
    };
  }
}

class GustoData {
  final String? gustoApprovedOn;
  final GustoApprovedBy? gustoApprovedBy;
  final String? approveContractorType;
  final String? gustoUnApprovedOn;
  final GustoApprovedBy? gustoUnApprovedBy;
  final String? unApproveContractorType;
  final String? id;

  GustoData({
    this.gustoApprovedOn,
    this.gustoApprovedBy,
    this.approveContractorType,
    this.gustoUnApprovedOn,
    this.gustoUnApprovedBy,
    this.unApproveContractorType,
    this.id,
  });

  factory GustoData.fromJson(Map<String, dynamic> json) {
    return GustoData(
      gustoApprovedOn: json['gustoApprovedOn'] as String?,
      gustoApprovedBy: json['gustoApprovedBy'] != null
          ? GustoApprovedBy.fromJson(json['gustoApprovedBy'])
          : null,
      approveContractorType: json['approveContractorType'] as String?,
      gustoUnApprovedOn: json['gustoUnApprovedOn'] as String?,
      gustoUnApprovedBy: json['gustoUnApprovedBy'] != null
          ? GustoApprovedBy.fromJson(json['gustoUnApprovedBy'])
          : null,
      unApproveContractorType: json['unApproveContractorType'] as String?,
      id: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gustoApprovedOn': gustoApprovedOn,
      'gustoApprovedBy': gustoApprovedBy?.toJson(),
      'approveContractorType': approveContractorType,
      'gustoUnApprovedOn': gustoUnApprovedOn,
      'gustoUnApprovedBy': gustoUnApprovedBy?.toJson(),
      'unApproveContractorType': unApproveContractorType,
      '_id': id,
    };
  }
}

class PreferredAirport {
  final String? value;
  final String? type;
  final String? id;

  PreferredAirport({
    this.value,
    this.type,
    this.id,
  });

  factory PreferredAirport.fromJson(Map<String, dynamic> json) =>
      PreferredAirport(
        value: json["value"],
        type: json["type"],
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "value": value,
        "type": type,
        "_id": id,
      };
}

class AirportId {
  final Id? id;
  final int? radius;
  final String? sId;

  AirportId({
    this.id,
    this.radius,
    this.sId,
  });

  factory AirportId.fromJson(Map<String, dynamic> json) {
    dynamic idValue = json['Id'];
    Id? id;

    if (idValue is Map<String, dynamic>) {
      id = Id.fromJson(idValue);
    } else if (idValue != null) {
      // Handle case where it's just a string ID
      id = Id(id: idValue.toString());
    }

    return AirportId(
      id: id,
      radius: json['radius'],
      sId: json['_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Id': id?.toJson(),
      'radius': radius,
      '_id': sId,
    };
  }
}

class Id {
  AirportLocation? airportLocation;
  String? id;
  String? airportName;
  String? city;
  String? state;
  String? airportCode;
  bool? isDeleted;
  bool? status;
  String? createdAt;
  String? updatedAt;
  int? v;

  Id({
    this.airportLocation,
    this.id,
    this.airportName,
    this.city,
    this.state,
    this.airportCode,
    this.isDeleted,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Id.fromJson(Map<String, dynamic> json) => Id(
        airportLocation: json["airportLocation"] == null
            ? null
            : AirportLocation.fromJson(json["airportLocation"]),
        id: json["_id"],
        airportName: json["airportName"],
        city: json["city"],
        state: json["state"],
        airportCode: json["airportCode"],
        isDeleted: json["isDeleted"],
        status: json["status"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "airportLocation": airportLocation?.toJson(),
        "_id": id,
        "airportName": airportName,
        "city": city,
        "state": state,
        "airportCode": airportCode,
        "isDeleted": isDeleted,
        "status": status,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "__v": v,
      };
}

class AirportsDetail {
  final String id;
  final String airportName;
  final String city;
  final String state;
  final String airportCode;
  final AirportLocation airportLocation;
  final bool isDeleted;
  final bool status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int v;

  AirportsDetail({
    required this.id,
    required this.airportName,
    required this.city,
    required this.state,
    required this.airportCode,
    required this.airportLocation,
    required this.isDeleted,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.v,
  });

  factory AirportsDetail.fromJson(Map<String, dynamic> json) => AirportsDetail(
        id: json["_id"],
        airportName: json["airportName"],
        city: json["city"],
        state: json["state"],
        airportCode: json["airportCode"],
        airportLocation: AirportLocation.fromJson(json["airportLocation"]),
        isDeleted: json["isDeleted"],
        status: json["status"],
        createdAt: DateTime.parse(json["createdAt"]),
        updatedAt: DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "airportName": airportName,
        "city": city,
        "state": state,
        "airportCode": airportCode,
        "airportLocation": airportLocation.toJson(),
        "isDeleted": isDeleted,
        "status": status,
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
        "__v": v,
      };
}

class Certification {
  final String id;
  final CertificationDetail? osha10;
  final CertificationDetail? osha30;
  final CertificationDetail? cts;
  final CertificationDetail? etc;
  final CertificationDetail? aerialScissorLifts;
  final CertificationDetail? forklift;
  final OtherCertificationDetail? other;

  Certification({
    required this.id,
    this.osha10,
    this.osha30,
    this.cts,
    this.etc,
    this.aerialScissorLifts,
    this.forklift,
    this.other,
  });

  factory Certification.fromJson(Map<String, dynamic> json) {
    return Certification(
      id: json["_id"] ?? "",
      osha10: json["OSHA_10"] != null
          ? CertificationDetail.fromJson(json["OSHA_10"])
          : null,
      osha30: json["OSHA_30"] != null
          ? CertificationDetail.fromJson(json["OSHA_30"])
          : null,
      cts: json["CTS"] != null
          ? CertificationDetail.fromJson(json["CTS"])
          : null,
      etc: json["ETC"] != null
          ? CertificationDetail.fromJson(json["ETC"])
          : null,
      aerialScissorLifts: json["Aerial_Scissor_Lifts"] != null
          ? CertificationDetail.fromJson(json["Aerial_Scissor_Lifts"])
          : null,
      forklift: json["Forklift"] != null
          ? CertificationDetail.fromJson(json["Forklift"])
          : null,
      other: json["Other"] != null
          ? OtherCertificationDetail.fromJson(json["Other"])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "OSHA_10": osha10?.toJson(),
      "OSHA_30": osha30?.toJson(),
      "CTS": cts?.toJson(),
      "ETC": etc?.toJson(),
      "Aerial_Scissor_Lifts": aerialScissorLifts?.toJson(),
      "Forklift": forklift?.toJson(),
      "Other": other?.toJson(),
    };
  }
}

class CertificationDetail {
  late final bool status;
  final List<CertificationFile> files;

  CertificationDetail({
    required this.status,
    required this.files,
  });

  factory CertificationDetail.fromJson(Map<String, dynamic> json) {
    return CertificationDetail(
      status: json["status"] ?? false,
      files: (json["files"] as List<dynamic>?)
              ?.map((file) => CertificationFile.fromJson(file))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "status": status,
      "files": files.map((file) => file.toJson()).toList(),
    };
  }
}

class CertificationFile {
  final String url;
  final String key;
  final String fileName;
  final String id;

  CertificationFile({
    required this.url,
    required this.key,
    required this.fileName,
    required this.id,
  });

  factory CertificationFile.fromJson(Map<String, dynamic> json) {
    return CertificationFile(
      url: json["url"] ?? "",
      key: json["key"] ?? "",
      fileName: json["fileName"] ?? "",
      id: json["_id"] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "url": url,
      "key": key,
      "fileName": fileName,
      "_id": id,
    };
  }
}

class OtherCertificationDetail {
  final bool status;
  final List<OtherCertificate> certificates;

  OtherCertificationDetail({
    required this.status,
    required this.certificates,
  });

  factory OtherCertificationDetail.fromJson(Map<String, dynamic> json) {
    return OtherCertificationDetail(
      status: json["status"] ?? false,
      certificates: (json["certificates"] as List<dynamic>?)
              ?.map((cert) => OtherCertificate.fromJson(cert))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "status": status,
      "certificates": certificates.map((cert) => cert.toJson()).toList(),
    };
  }
}

class OtherCertificate {
  final String? otherCertificateName;
  final List<CertificationFile>? files;
  final String? id;

  OtherCertificate({
    this.otherCertificateName,
    this.files,
    this.id,
  });

  factory OtherCertificate.fromJson(Map<String, dynamic> json) {
    return OtherCertificate(
      otherCertificateName: json["otherCertificateName"] ?? "",
      files: (json["files"] as List<dynamic>?)
              ?.map((file) => CertificationFile.fromJson(file))
              .toList() ??
          [],
      id: json["_id"] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "otherCertificateName": otherCertificateName,
      "files": files?.map((file) => file.toJson()).toList(),
      "_id": id,
    };
  }
}

class EmailNotificationPreference {
  final bool? isProfileLogin;
  final bool? isEventAdd;
  final bool? isEventUpdate;
  final bool? isGenerateEstimate;
  final bool? blockAllEmails;

  EmailNotificationPreference({
    this.isProfileLogin,
    this.isEventAdd,
    this.isEventUpdate,
    this.isGenerateEstimate,
    this.blockAllEmails,
  });

  factory EmailNotificationPreference.fromJson(Map<String, dynamic> json) {
    return EmailNotificationPreference(
      isProfileLogin: json['isProfileLogin'] as bool?,
      isEventAdd: json['isEventAdd'] as bool?,
      isEventUpdate: json['isEventUpdate'] as bool?,
      isGenerateEstimate: json['isGenerateEstimate'] as bool?,
      blockAllEmails: json['blockAllEmails'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isProfileLogin': isProfileLogin,
      'isEventAdd': isEventAdd,
      'isEventUpdate': isEventUpdate,
      'isGenerateEstimate': isGenerateEstimate,
      'blockAllEmails': blockAllEmails,
    };
  }
}

class ApprovedBy {
  final String? name;
  final String? userId;

  ApprovedBy({
    this.name,
    this.userId,
  });

  factory ApprovedBy.fromJson(Map<String, dynamic> json) {
    return ApprovedBy(
      name: json['name'] as String?,
      userId: json['userId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'userId': userId,
    };
  }
}

class GustoApprovedBy {
  final String? name;
  final String? userId;

  GustoApprovedBy({
    this.name,
    this.userId,
  });

  factory GustoApprovedBy.fromJson(Map<String, dynamic> json) {
    return GustoApprovedBy(
      name: json['name'] as String?,
      userId: json['userId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'userId': userId,
    };
  }
}

class RoleExperience {
  final String? role;
  int? experience;
  final String? id;
  final List<String>? preferredPieceOfGears;

  RoleExperience(
      {this.preferredPieceOfGears, this.role, this.experience, this.id});

  factory RoleExperience.fromJson(Map<String, dynamic> json) {
    return RoleExperience(
      role: json['role'] as String?,
      experience: json['experience'] as int?,
      id: json['_id'] as String?,
      preferredPieceOfGears: (json['preferredPieceOfGears'] as List?)
          ?.map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'role': role,
      'experience': experience,
      '_id': id,
      'preferredPieceOfGears': preferredPieceOfGears,
    };
  }
}
