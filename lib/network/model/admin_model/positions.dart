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
          ? (json['positions'] as List).map((e) => Position.fromJson(e)).toList()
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

class Position {
  final String? id;
  final String? positionName;
  final String? positionDescription;
  final String? positionBrief;
  final List<String>? equipmentRequired;
  final List<String>? tag;
  final int? defaultRate;
  final int? contractorRate;
  final int? contractorCount;
  final bool? isActive;
  final String? createdAt;
  final String? updatedAt;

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
    this.createdAt,
    this.updatedAt,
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
      defaultRate: json['defaultRate'] as int?,
      contractorRate: json['contractorRate'] as int?,
      contractorCount: json['contractorCount'] as int?,
      isActive: json['isActive'] as bool?,
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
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
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
