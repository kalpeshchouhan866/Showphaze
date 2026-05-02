class PositionsModel {
  List<Positions>? positions;
  int? totalPages;
  int? currentPage;
  int? totalPositions;

  PositionsModel(
      {this.positions, this.totalPages, this.currentPage, this.totalPositions});

  PositionsModel.fromJson(Map<String, dynamic> json) {
    if (json['positions'] != null) {
      positions = <Positions>[];
      json['positions'].forEach((v) {
        positions!.add(Positions.fromJson(v));
      });
    }
    totalPages = json['totalPages'];
    currentPage = json['currentPage'];
    totalPositions = json['totalPositions'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (positions != null) {
      data['positions'] = positions!.map((v) => v.toJson()).toList();
    }
    data['totalPages'] = totalPages;
    data['currentPage'] = currentPage;
    data['totalPositions'] = totalPositions;
    return data;
  }
}

class Positions {
  String? sId;
  String? positionName;
  String? positionDescription;
  String? positionBrief;
  List<String>? equipmentRequired;
  List<String>? tag;
  num? defaultRate;
  num? contractorRate;
  num? contractorCount;
  bool? isActive;
  bool? isFullDay;
  bool? isBackupPosition;
  bool? isDeleted;
  List<UpdatedPositionData>? updatedPositionData;
  String? createdAt;
  String? updatedAt;
  int? iV;
  int? experience;
  bool? isAddOption;

  Positions(
      {this.sId,
      this.positionName,
      this.positionDescription,
      this.positionBrief,
      this.equipmentRequired,
      this.tag,
      this.isAddOption,
      this.defaultRate,
      this.contractorRate,
      this.contractorCount,
      this.isActive,
      this.isFullDay,
      this.isBackupPosition,
      this.isDeleted,
      this.updatedPositionData,
      this.createdAt,
      this.updatedAt,
      this.iV,
      this.experience});

  Positions.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    positionName = json['positionName'];
    positionDescription = json['positionDescription'];
    positionBrief = json['positionBrief'];
    equipmentRequired = json['equipmentRequired'].cast<String>();
    tag = json['tag'].cast<String>();
    defaultRate = json['defaultRate'];
    isAddOption = json['isAddOption'];
    contractorRate = json['contractorRate'];
    contractorCount = json['contractorCount'];
    isActive = json['isActive'];
    isFullDay = json['isFullDay'];
    isBackupPosition = json['isBackupPosition'];
    isDeleted = json['isDeleted'];
    if (json['updatedPositionData'] != null) {
      updatedPositionData = <UpdatedPositionData>[];
      json['updatedPositionData'].forEach((v) {
        updatedPositionData!.add(UpdatedPositionData.fromJson(v));
      });
    }
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['positionName'] = positionName;
    data['positionDescription'] = positionDescription;
    data['positionBrief'] = positionBrief;
    data['equipmentRequired'] = equipmentRequired;
    data['tag'] = tag;
    data['defaultRate'] = defaultRate;
    data['contractorRate'] = contractorRate;
    data['contractorCount'] = contractorCount;
    data['isActive'] = isActive;
    data['isFullDay'] = isFullDay;
    data['isBackupPosition'] = isBackupPosition;
    data['isAddOption'] = isAddOption;
    data['isDeleted'] = isDeleted;
    if (updatedPositionData != null) {
      data['updatedPositionData'] =
          updatedPositionData!.map((v) => v.toJson()).toList();
    }
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }

  bool userFilterByCreationDate(String filter) {
    return createdAt.toString().contains(filter);
  }

  String userAsString() {
    return '$positionName';
  }
}

class UpdatedPositionData {
  String? sessionId;
  num? estimateAppliedRate;
  String? sId;
  String? createdAt;
  String? updatedAt;
  String? contractorId;

  UpdatedPositionData(
      {this.sessionId,
      this.estimateAppliedRate,
      this.sId,
      this.createdAt,
      this.updatedAt,
      this.contractorId});

  UpdatedPositionData.fromJson(Map<String, dynamic> json) {
    sessionId = json['sessionId'];
    estimateAppliedRate = json['estimateAppliedRate'];
    sId = json['_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    contractorId = json['contractorId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['sessionId'] = sessionId;
    data['estimateAppliedRate'] = estimateAppliedRate;
    data['_id'] = sId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['contractorId'] = contractorId;
    return data;
  }
}
