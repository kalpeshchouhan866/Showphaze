class RequestPositionData {
  List<PositionsDetails>? positions;
  int? totalPositionsCount;

  RequestPositionData({this.positions, this.totalPositionsCount});

  RequestPositionData.fromJson(Map<String, dynamic> json) {
    if (json['positions'] != null) {
      positions = <PositionsDetails>[];
      json['positions'].forEach((v) {
        positions!.add(new PositionsDetails.fromJson(v));
      });
    }
    totalPositionsCount = json['totalPositionsCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.positions != null) {
      data['positions'] = this.positions!.map((v) => v.toJson()).toList();
    }
    data['totalPositionsCount'] = this.totalPositionsCount;
    return data;
  }
}

class PositionsDetails {
  String? positionId;
  String? positionName;
  String? startDate;
  String? timeIn;
  String? timeOut;
  int? quantity;
  String? complexity;
  String? selectOption;
  String? additionalComments;
  String? attire;
  bool? isDeleted;
  String? sId;
  String? createdAt;
  String? updatedAt;
  String? actualEnd;
  String? actualStart;
  String? afterFirstBreakIn;
  String? afterSecondBreakIn;
  String? dT;
  String? firstBreak;
  String? mealPenalty;
  String? notes;
  String? oT;
  String? secondBreak;
  PositionDataList? positionData;

  PositionsDetails(
      {this.positionId,
        this.positionName,
        this.startDate,
        this.timeIn,
        this.timeOut,
        this.quantity,
        this.complexity,
        this.selectOption,
        this.additionalComments,
        this.attire,
        this.isDeleted,
        this.sId,
        this.createdAt,
        this.updatedAt,
        this.actualEnd,
        this.actualStart,
        this.afterFirstBreakIn,
        this.afterSecondBreakIn,
        this.dT,
        this.firstBreak,
        this.mealPenalty,
        this.notes,
        this.oT,
        this.secondBreak,
        this.positionData});

  PositionsDetails.fromJson(Map<String, dynamic> json) {
    positionId = json['positionId'];
    positionName = json['positionName'];
    startDate = json['startDate'];
    timeIn = json['timeIn'];
    timeOut = json['timeOut'];
    quantity = json['quantity'];
    complexity = json['complexity'];
    selectOption = json['selectOption'];
    additionalComments = json['additionalComments'];
    attire = json['attire'];
    isDeleted = json['isDeleted'];
    sId = json['_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    actualEnd = json['actualEnd'];
    actualStart = json['actualStart'];
    afterFirstBreakIn = json['afterFirstBreakIn'];
    afterSecondBreakIn = json['afterSecondBreakIn'];
    dT = json['dT'];
    firstBreak = json['firstBreak'];
    mealPenalty = json['mealPenalty'];
    notes = json['notes'];
    oT = json['oT'];
    secondBreak = json['secondBreak'];
    positionData = json['positionData'] != null
        ? new PositionDataList.fromJson(json['positionData'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['positionId'] = this.positionId;
    data['positionName'] = this.positionName;
    data['startDate'] = this.startDate;
    data['timeIn'] = this.timeIn;
    data['timeOut'] = this.timeOut;
    data['quantity'] = this.quantity;
    data['complexity'] = this.complexity;
    data['selectOption'] = this.selectOption;
    data['additionalComments'] = this.additionalComments;
    data['attire'] = this.attire;
    data['isDeleted'] = this.isDeleted;
    data['_id'] = this.sId;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['actualEnd'] = this.actualEnd;
    data['actualStart'] = this.actualStart;
    data['afterFirstBreakIn'] = this.afterFirstBreakIn;
    data['afterSecondBreakIn'] = this.afterSecondBreakIn;
    data['dT'] = this.dT;
    data['firstBreak'] = this.firstBreak;
    data['mealPenalty'] = this.mealPenalty;
    data['notes'] = this.notes;
    data['oT'] = this.oT;
    data['secondBreak'] = this.secondBreak;
    if (this.positionData != null) {
      data['positionData'] = this.positionData!.toJson();
    }
    return data;
  }
}

class PositionDataList {
  String? id;
  String? sessionId;
  String? positionName;
  String? positionDescription;
  String? positionBrief;
  int? defaultRate;
  int? contractorRate;
  String? estimateAppliedRate;
  List<String>? equipmentRequired;
  List<String>? tag;
  bool? isActive;
  bool? isDeleted;

  PositionDataList(
      {this.id,
        this.sessionId,
        this.positionName,
        this.positionDescription,
        this.positionBrief,
        this.defaultRate,
        this.contractorRate,
        this.estimateAppliedRate,
        this.equipmentRequired,
        this.tag,
        this.isActive,
        this.isDeleted});

  PositionDataList.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    sessionId = json['sessionId'];
    positionName = json['positionName'];
    positionDescription = json['positionDescription'];
    positionBrief = json['positionBrief'];
    defaultRate = json['defaultRate'];
    contractorRate = json['contractorRate'];
    estimateAppliedRate = json['estimateAppliedRate'];
    equipmentRequired = json['equipmentRequired'].cast<String>();
    tag = json['tag'].cast<String>();
    isActive = json['isActive'];
    isDeleted = json['isDeleted'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['sessionId'] = this.sessionId;
    data['positionName'] = this.positionName;
    data['positionDescription'] = this.positionDescription;
    data['positionBrief'] = this.positionBrief;
    data['defaultRate'] = this.defaultRate;
    data['contractorRate'] = this.contractorRate;
    data['estimateAppliedRate'] = this.estimateAppliedRate;
    data['equipmentRequired'] = this.equipmentRequired;
    data['tag'] = this.tag;
    data['isActive'] = this.isActive;
    data['isDeleted'] = this.isDeleted;
    return data;
  }
}