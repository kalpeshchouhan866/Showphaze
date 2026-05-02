class EventFreelancerModel {
  String? id;
  String? name;
  String? email;
  String? mobile;
  dynamic extraCompensation;
  dynamic totalAmount;
  String? freelanceEcPoUrl;
  List<PositionDetail>? positionDetails;

  EventFreelancerModel({
    this.id,
    this.name,
    this.email,
    this.mobile,
    this.extraCompensation,
    this.totalAmount,
    this.freelanceEcPoUrl,
    this.positionDetails,
  });

  factory EventFreelancerModel.fromJson(Map<String, dynamic> json) {
    return EventFreelancerModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      mobile: json['mobile'],
      extraCompensation: json['extraCompensation'],
      totalAmount: json['totalAmount'],
      freelanceEcPoUrl: json['freelanceEcPoUrl'],
      positionDetails: json['positionDetails'] != null
          ? (json['positionDetails'] as List)
              .map((e) => PositionDetail.fromJson(e))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'mobile': mobile,
      'extraCompensation': extraCompensation,
      'totalAmount': totalAmount,
      'freelanceEcPoUrl': freelanceEcPoUrl,
      'positionDetails': positionDetails?.map((e) => e.toJson()).toList(),
    };
  }
}

class PositionDetail {
  String? id;
  String? positionName;
  num? positionOrder;
  num? freelanceEcRate;
  String? startDate;
  String? timeIn;
  String? timeOut;
  String? actualStart;
  String? actualEnd;
  String? freelanceEcPOStatus;
  List<Map<String, dynamic>>? freelanceEcPOStatusTimestamps;
  AssignedContractor? assignedContractor;
  String? contractorPOUrl;
  String? contractorSOWUrl;

  PositionDetail({
    this.id,
    this.positionName,
    this.positionOrder,
    this.freelanceEcRate,
    this.startDate,
    this.timeIn,
    this.timeOut,
    this.actualStart,
    this.actualEnd,
    this.freelanceEcPOStatus,
    this.freelanceEcPOStatusTimestamps,
    this.assignedContractor,
    this.contractorPOUrl,
    this.contractorSOWUrl,
  });

  factory PositionDetail.fromJson(Map<String, dynamic> json) {
    return PositionDetail(
      id: json['Id'],
      positionName: json['positionName'],
      positionOrder: json['positionOrder'],
      freelanceEcRate: json['freelanceEcRate'],
      startDate: json['startDate'],
      timeIn: json['timeIn'],
      timeOut: json['timeOut'],
      actualStart: json['actualStart'],
      actualEnd: json['actualEnd'],
      freelanceEcPOStatus: json['freelanceEcPOStatus'],
      freelanceEcPOStatusTimestamps:
          json['freelanceEcPOStatusTimestamps'] != null // Add this block
              ? List<Map<String, dynamic>>.from(
                  json['freelanceEcPOStatusTimestamps']
                      .map((x) => Map<String, dynamic>.from(x)))
              : null,
      assignedContractor: json['assignedContractor'] != null
          ? AssignedContractor.fromJson(json['assignedContractor'])
          : null,
      contractorPOUrl: json['contractorPOUrl'],
      contractorSOWUrl: json['contractorSOWUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'positionName': positionName,
      'positionOrder': positionOrder,
      'freelanceEcRate': freelanceEcRate,
      'startDate': startDate,
      'timeIn': timeIn,
      'timeOut': timeOut,
      'actualStart': actualStart,
      'actualEnd': actualEnd,
      'freelanceEcPOStatus': freelanceEcPOStatus,
      'freelanceEcPOStatusTimestamps': freelanceEcPOStatusTimestamps,
      'assignedContractor': assignedContractor?.toJson(),
      'contractorPOUrl': contractorPOUrl,
      'contractorSOWUrl': contractorSOWUrl,
    };
  }
}

class AssignedContractor {
  String? id;
  String? firstName;
  String? middleName;
  String? lastName;
  String? email;
  String? mobile;
  bool? isApproved;
  ApprovedBy? approvedBy;
  String? approvedOn;
  bool? isGustoApproved;
  ApprovedBy? gustoApprovedBy;
  String? gustoApprovedOn;
  String? contractorType;
  bool? smsPermissionStatus;
  bool? smsConsentStatusBySms;
  String? preferredName;
  String? profileId;
  String? workBookId;

  AssignedContractor({
    this.id,
    this.firstName,
    this.middleName,
    this.lastName,
    this.email,
    this.mobile,
    this.isApproved,
    this.approvedBy,
    this.approvedOn,
    this.isGustoApproved,
    this.gustoApprovedBy,
    this.gustoApprovedOn,
    this.contractorType,
    this.smsPermissionStatus,
    this.smsConsentStatusBySms,
    this.preferredName,
    this.profileId,
    this.workBookId,
  });

  factory AssignedContractor.fromJson(Map<String, dynamic> json) {
    return AssignedContractor(
      id: json['id'],
      firstName: json['firstName'],
      middleName: json['middleName'],
      lastName: json['lastName'],
      email: json['email'],
      mobile: json['mobile'],
      isApproved: json['isApproved'],
      approvedBy: json['approvedBy'] != null
          ? ApprovedBy.fromJson(json['approvedBy'])
          : null,
      approvedOn: json['approvedOn'],
      isGustoApproved: json['isGustoApproved'],
      gustoApprovedBy: json['gustoApprovedBy'] != null
          ? ApprovedBy.fromJson(json['gustoApprovedBy'])
          : null,
      gustoApprovedOn: json['gustoApprovedOn'],
      contractorType: json['contractorType'],
      smsPermissionStatus: json['smsPermissionStatus'],
      smsConsentStatusBySms: json['smsConsentStatusBySms'],
      preferredName: json['preferredName'],
      profileId: json['profileId'],
      workBookId: json['workBookId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'middleName': middleName,
      'lastName': lastName,
      'email': email,
      'mobile': mobile,
      'isApproved': isApproved,
      'approvedBy': approvedBy?.toJson(),
      'approvedOn': approvedOn,
      'isGustoApproved': isGustoApproved,
      'gustoApprovedBy': gustoApprovedBy?.toJson(),
      'gustoApprovedOn': gustoApprovedOn,
      'contractorType': contractorType,
      'smsPermissionStatus': smsPermissionStatus,
      'smsConsentStatusBySms': smsConsentStatusBySms,
      'preferredName': preferredName,
      'profileId': profileId,
      'workBookId': workBookId,
    };
  }
}

class ApprovedBy {
  String? name;
  String? userId;

  ApprovedBy({this.name, this.userId});

  factory ApprovedBy.fromJson(Map<String, dynamic> json) {
    return ApprovedBy(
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
