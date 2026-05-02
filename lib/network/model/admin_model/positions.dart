class PositionData {
  final List<Position>? positions;
  final int? totalPages;
  final int? currentPage;
  final int? totalPositions;

  PositionData({
    this.positions,
    this.totalPages,
    this.currentPage,
    this.totalPositions,
  });

  factory PositionData.fromJson(Map<String, dynamic> json) {
    return PositionData(
      positions: json['positions'] != null
          ? (json['positions'] as List)
              .map((e) => Position.fromJson(e))
              .toList()
          : null,
      totalPages: json['totalPages'] as int?,
      currentPage: json['currentPage'] as int?,
      totalPositions: json['totalPositions'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'positions': positions?.map((e) => e.toJson()).toList(),
      'totalPages': totalPages,
      'currentPage': currentPage,
      'totalPositions': totalPositions,
    };
  }
}

class PositionContractor {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? mobile;

  PositionContractor({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.mobile,
  });

  factory PositionContractor.fromJson(Map<String, dynamic> json) {
    return PositionContractor(
      id: json['_id'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      email: json['email'] as String?,
      mobile: json['mobile'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'mobile': mobile,
    };
  }
}

class PositionEventId {
  final String? eventId;
  final String? contractorId;
  final String? id;

  PositionEventId({
    this.eventId,
    this.contractorId,
    this.id,
  });

  factory PositionEventId.fromJson(Map<String, dynamic> json) {
    return PositionEventId(
      eventId: json['eventId'] as String?,
      contractorId: json['contractorId'] as String?,
      id: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'eventId': eventId,
      'contractorId': contractorId,
      '_id': id,
    };
  }
}

class Position {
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
  final bool? isFullDay;
  final bool? isTeamLead;
  final bool? isBackupPosition;
  final bool? showContractorNumberToClient;
  final String? category;
  final String? abbreviation;
  final int? orderInRateSheet;
  final String? lastAssignedOn;
  final String? createdAt;
  final String? updatedAt;
  final List<PositionContractor>? contractorId;
  final List<PositionEventId>? eventIds;

  Position({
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
    this.isFullDay,
    this.isTeamLead,
    this.isBackupPosition,
    this.showContractorNumberToClient,
    this.category,
    this.abbreviation,
    this.orderInRateSheet,
    this.lastAssignedOn,
    this.createdAt,
    this.updatedAt,
    this.contractorId,
    this.eventIds,
  });

  factory Position.fromJson(Map<String, dynamic> json) {
    return Position(
      id: json['_id'] as String?,
      positionName: json['positionName'] as String?,
      positionDescription: json['positionDescription'] as String?,
      positionBrief: json['positionBrief'] as String?,
      equipmentRequired: json['equipmentRequired'] != null
          ? List<String>.from(json['equipmentRequired'])
          : null,
      tag: json['tag'] != null ? List<String>.from(json['tag']) : null,
      defaultRate: json['defaultRate'],
      contractorRate: json['contractorRate'],
      contractorCount: json['contractorCount'],
      isActive: json['isActive'] as bool?,
      isFullDay: json['isFullDay'] as bool?,
      isTeamLead: json['isTeamLead'] as bool?,
      isBackupPosition: json['isBackupPosition'] as bool?,
      showContractorNumberToClient:
          json['showContractorNumberToClient'] as bool?,
      category: json['category'] as String?,
      abbreviation: json['abbreviation'] as String?,
      orderInRateSheet: json['orderInRateSheet'] as int?,
      lastAssignedOn: json['lastAssignedOn'] as String?,
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      contractorId: json['contractorId'] != null
          ? (json['contractorId'] as List)
              .map((i) => PositionContractor.fromJson(i))
              .toList()
          : null,
      eventIds: json['eventIds'] != null
          ? (json['eventIds'] as List)
              .map((i) => PositionEventId.fromJson(i))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'positionName': positionName,
      'positionDescription': positionDescription,
      'positionBrief': positionBrief,
      'equipmentRequired': equipmentRequired,
      'tag': tag,
      'defaultRate': defaultRate,
      'contractorRate': contractorRate,
      'contractorCount': contractorCount,
      'isActive': isActive,
      'isFullDay': isFullDay,
      'isTeamLead': isTeamLead,
      'isBackupPosition': isBackupPosition,
      'showContractorNumberToClient': showContractorNumberToClient,
      'category': category,
      'abbreviation': abbreviation,
      'orderInRateSheet': orderInRateSheet,
      'lastAssignedOn': lastAssignedOn,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'contractorId':
          contractorId?.map((contractor) => contractor.toJson()).toList(),
      'eventIds': eventIds?.map((event) => event.toJson()).toList(),
    };
  }
}
