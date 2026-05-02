class OpportunityConflictModel {
  final bool? isConflict;
  final int? totalCount;
  final OpportunityWarning? opportunityWarnings;
  final List<OpportunityConflict>? opportunityConflicts;
  final HoldDownAndScheduleBooking? holdDownBooking;
  final HoldDownAndScheduleBooking? scheduledConflict;

  OpportunityConflictModel({
    this.isConflict,
    this.totalCount,
    this.opportunityWarnings,
    this.opportunityConflicts,
    this.holdDownBooking,
    this.scheduledConflict,
  });

  factory OpportunityConflictModel.fromJson(Map<String, dynamic> json) {
    return OpportunityConflictModel(
      isConflict: json['isConflict'],
      totalCount: json['totalCount'],
      opportunityWarnings: json['warnings'] != null
          ? OpportunityWarning.fromJson(json['warnings'])
          : null,
      opportunityConflicts: (json['conflicts'] as List<dynamic>)
          .map((e) => OpportunityConflict.fromJson(e))
          .toList(),
      holdDownBooking: json['holdDownContractors'] != null
          ? HoldDownAndScheduleBooking.fromJson(
              json['holdDownContractors'] as Map<String, dynamic>)
          : null,
      scheduledConflict: json['scheduledConflict'] != null
          ? HoldDownAndScheduleBooking.fromJson(
              json['scheduledConflict'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isConflict': isConflict,
      'totalCount': totalCount,
      'warnings': opportunityWarnings?.toJson(),
      'conflicts': opportunityConflicts?.map((e) => e.toJson()).toList(),
      'holdDownContractors': holdDownBooking?.toJson(),
      'scheduledConflict': scheduledConflict?.toJson(),
    };
  }
}

class WarningContractor {
  final String? id;
  final String? name;
  final String? positionId;
  final String? positionName;
  final String? preferredName;
  final String? startDate;

  WarningContractor({
    this.id,
    this.name,
    this.preferredName,
    this.positionId,
    this.positionName,
    this.startDate,
  });

  factory WarningContractor.fromJson(Map<String, dynamic> json) {
    return WarningContractor(
      id: json['id'] as String?,
      name: json['name'] as String?,
      preferredName: json['preferredName'] as String?,
      positionId: json['Id'] as String?,
      positionName: json['positionName'] as String?,
      startDate: json['startDate'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'preferredName': preferredName,
      'Id': positionId,
      'positionName': positionName,
      'startDate': startDate,
    };
  }
}

class OpportunityWarning {
  final String? message;
  final List<WarningContractor>? contractors;

  OpportunityWarning({
    this.message,
    this.contractors,
  });

  factory OpportunityWarning.fromJson(Map<String, dynamic> json) {
    return OpportunityWarning(
      message: json['message'] as String?,
      contractors: json['contractors'] is List
          ? (json['contractors'] as List)
              .map((e) => WarningContractor.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'contractors': contractors?.map((e) => e.toJson()).toList(),
    };
  }
}

class HoldDownAndScheduleContractor {
  final String? id;
  final String? positionId;
  final String? name;
  final String? positionName;
  final String? eventName;
  final String? sessionName;
  final String? contractorName;
  final String? preferredName;
  final String? date;
  final String? email;
  final String? mobile;
  final String? restrictedRemark;
  final RestrictedBy? restrictedBy;

  final List<AssignedRole>? assignedRoles;

  HoldDownAndScheduleContractor(
      {this.id,
      this.positionId,
      this.name,
      this.positionName,
      this.eventName,
      this.sessionName,
      this.contractorName,
      this.preferredName,
      this.date,
      this.email,
      this.mobile,
      this.restrictedRemark,
      this.restrictedBy,
      this.assignedRoles});

  factory HoldDownAndScheduleContractor.fromJson(Map<String, dynamic> json) {
    return HoldDownAndScheduleContractor(
      id: json['id'] as String?,
      positionId: json['Id'] as String?,
      name: json['name'] as String?,
      preferredName: json['preferredName'] as String?,
      sessionName: json['sessionName'] as String?,
      eventName: json['eventName'] as String?,
      positionName: json['positionName'] as String?,
      contractorName: json['contractorName'] as String?,
      email: json['email'] as String?,
      mobile: json['mobile'] as String?,
      date: json['Date'] as String? ?? json['startDate'] as String?,
      restrictedRemark: json['restrictedRemark'] as String?,
      restrictedBy: json['restrictedBy'] != null
          ? RestrictedBy.fromJson(json['restrictedBy'] as Map<String, dynamic>)
          : null,
      assignedRoles: (json['assignedRoles'] as List<dynamic>?)
          ?.map((e) => AssignedRole.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<dynamic, dynamic> toJson() {
    return {
      'id': id,
      'Id': positionId,
      'name': name,
      'positionName': positionName,
      'eventName': eventName,
      'sessionName': sessionName,
      'preferredName': preferredName,
      'contractorName': contractorName,
      'email': email,
      'mobile': mobile,
      'Date': date,
      'restrictedRemark': restrictedRemark,
      'restrictedBy': restrictedBy?.toJson(),
      'assignedRoles': assignedRoles?.map((e) => e.toJson()).toList(),
    };
  }
}

class RestrictedBy {
  final String? userId;
  final String? name;
  final String? userRole;

  RestrictedBy({this.userId, this.name, this.userRole});

  factory RestrictedBy.fromJson(Map<String, dynamic> json) {
    return RestrictedBy(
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

class AssignedRole {
  final String? id;
  final String? eventId;
  final String? eventName;
  final String? sessionId;
  final String? sessionName;
  final String? positionId;
  final String? assignedPositionId;
  final String? assignedPositionName;
  final String? startDate;
  final String? timeIn;
  final String? timeOut;

  AssignedRole({
    this.id,
    this.eventId,
    this.eventName,
    this.sessionId,
    this.sessionName,
    this.positionId,
    this.assignedPositionId,
    this.assignedPositionName,
    this.startDate,
    this.timeIn,
    this.timeOut,
  });

  factory AssignedRole.fromJson(Map<String, dynamic> json) {
    return AssignedRole(
      id: json['_id'] as String?,
      eventId: json['eventId'] as String?,
      eventName: json['eventName'] as String?,
      sessionId: json['sessionId'] as String?,
      sessionName: json['sessionName'] as String?,
      positionId: json['positionId'] as String?,
      assignedPositionId: json['assignedPositionId'] as String?,
      assignedPositionName: json['assignedPositionName'] as String?,
      startDate: json['startDate'] as String?,
      timeIn: json['timeIn'] as String?,
      timeOut: json['timeOut'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'eventId': eventId,
      'eventName': eventName,
      'sessionId': sessionId,
      'sessionName': sessionName,
      'positionId': positionId,
      'assignedPositionId': assignedPositionId,
      'assignedPositionName': assignedPositionName,
      'startDate': startDate,
      'timeIn': timeIn,
      'timeOut': timeOut,
    };
  }
}

class HoldDownAndScheduleBooking {
  final String? message;
  final List<HoldDownAndScheduleContractor>? contractors;

  HoldDownAndScheduleBooking({
    this.message,
    this.contractors,
  });

  // Factory method to create an instance from JSON
  factory HoldDownAndScheduleBooking.fromJson(Map<String, dynamic> json) {
    List<dynamic>? contractorsList;
    if (json['contractors'] is List) {
      contractorsList = json['contractors'] as List<dynamic>;
    } else if (json['reimbursementAttachedPositions'] is List) {
      contractorsList = json['reimbursementAttachedPositions'] as List<dynamic>;
    } else if (json['reimbursementAttachedToContractors'] is List) {
      contractorsList =
          json['reimbursementAttachedToContractors'] as List<dynamic>;
    }
    return HoldDownAndScheduleBooking(
      message: json['message'],
      contractors: contractorsList
          ?.map((e) =>
              HoldDownAndScheduleContractor.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  // Method to convert an instance to JSON
  Map<dynamic, dynamic> toJson() {
    return {
      'message': message,
      'contractors': contractors?.map((e) => e.toJson()).toList(),
    };
  }
}

class OpportunityConflict {
  final String? id;
  final String? positionId;
  final String? name;
  final String? preferredName;
  final String? positionName;
  final String? startDate;

  OpportunityConflict({
    this.id,
    this.positionId,
    this.name,
    this.preferredName,
    this.positionName,
    this.startDate,
  });

  factory OpportunityConflict.fromJson(Map<String, dynamic> json) {
    return OpportunityConflict(
      id: json['id'],
      positionId: json['positionId'],
      name: json['name'],
      preferredName: json['preferredName'],
      positionName: json['positionName'],
      startDate: json['startDate'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'positionId': positionId,
      'name': name,
      'preferredName': preferredName,
      'positionName': positionName,
      'startDate': startDate,
    };
  }
}
