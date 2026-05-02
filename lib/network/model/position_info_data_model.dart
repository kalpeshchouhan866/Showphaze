class PositionInfoDataModel {
  String? positionId;
  String? positionName;
  String? startDate;
  String? timeIn;
  String? timeOut;
  int? quantity;
  num? positionOrder;
  String? complexity;
  String? selectOption;
  String? additionalComments;
  String? attire;
  bool? overNightShift;
  bool? isBackupPosition;

  bool? isDeleted;
  bool? isGeneratedSow;
  bool? isGeneratedPo;
  String? sId;
  num? numberOfHours;
  // List<Null>? reportedIssues;
  String? createdAt;
  String? updatedAt;
  bool? isExpand;
  num? defaultRate;
  num? contractorRate;
  num? estimateAppliedRate;

  PositionInfoDataModel({
    this.positionId,
    this.positionName,
    this.startDate,
    this.timeIn,
    this.timeOut,
    this.quantity,
    this.positionOrder,
    this.complexity,
    this.selectOption,
    this.additionalComments,
    this.isBackupPosition,
    this.attire,
    this.isDeleted,
    this.isGeneratedSow,
    this.isGeneratedPo,
    this.sId,
    this.numberOfHours,
    this.overNightShift,
    // this.reportedIssues,
    this.createdAt,
    this.updatedAt,
    this.isExpand,
    this.defaultRate,
    this.contractorRate,
    this.estimateAppliedRate,
  });

  PositionInfoDataModel.fromJson(Map<String, dynamic> json) {
    positionId = json['positionId'];
    positionName = json['positionName'];
    startDate = json['startDate'];
    timeIn = json['timeIn'];
    timeOut = json['timeOut'];
    overNightShift = json['overNightShift'];
    quantity = json['quantity'];
    positionOrder = json['positionOrder'];
    complexity = json['complexity'];
    selectOption = json['selectOption'];
    additionalComments = json['additionalComments'];
    attire = json['attire'];
    numberOfHours = json['numberOfHours'];
    isDeleted = json['isDeleted'];
    isGeneratedSow = json['isGeneratedSow'];
    isGeneratedPo = json['isGeneratedPo'];
    sId = json['_id'];
    isBackupPosition = json['isBackupPosition'];
    if (json['reportedIssues'] != null) {
      // reportedIssues = <Null>[];
      // json['reportedIssues'].forEach((v) {
      //   reportedIssues!.add(new Null.fromJson(v));
      // });
    }
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    defaultRate = json['defaultRate'] ?? 0;
    contractorRate = json['contractorRate'];
    estimateAppliedRate = json['estimateAppliedRate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['positionId'] = positionId;
    data['positionName'] = positionName;
    data['startDate'] = startDate;
    data['timeIn'] = timeIn;
    data['timeOut'] = timeOut;
    data['quantity'] = quantity;
    data['positionOrder'] = positionOrder;
    data['complexity'] = complexity;
    data['selectOption'] = selectOption;
    data['additionalComments'] = additionalComments;
    data['attire'] = attire;
    data['numberOfHours'] = numberOfHours;
    data['overNightShift'] = overNightShift;
    data['isDeleted'] = isDeleted;
    data['isGeneratedSow'] = isGeneratedSow;
    data['isGeneratedPo'] = isGeneratedPo;
    data['_id'] = sId;
    data['isBackupPosition'] = isBackupPosition;
    // if (this.reportedIssues != null) {
    //   data['reportedIssues'] =
    //       this.reportedIssues!.map((v) => v.toJson()).toList();
    // }
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['defaultRate'] = defaultRate;
    data['contractorRate'] = contractorRate;
    data['estimateAppliedRate'] = estimateAppliedRate;
    return data;
  }
}
