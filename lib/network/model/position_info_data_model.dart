class PositionInfoDataModel {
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
  bool? isGeneratedSow;
  bool? isGeneratedPo;
  String? sId;

  // List<Null>? reportedIssues;
  String? createdAt;
  String? updatedAt;
  bool? isExpand;
   int? defaultRate;
   int? contractorRate;
   int? estimateAppliedRate;

  PositionInfoDataModel(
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
      this.isGeneratedSow,
      this.isGeneratedPo,
      this.sId,
      // this.reportedIssues,
      this.createdAt,
      this.updatedAt,
      this.isExpand,
        this.defaultRate,
        this.contractorRate,
        this.estimateAppliedRate,});

  PositionInfoDataModel.fromJson(Map<String, dynamic> json) {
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
    isGeneratedSow = json['isGeneratedSow'];
    isGeneratedPo = json['isGeneratedPo'];
    sId = json['_id'];
    if (json['reportedIssues'] != null) {
      // reportedIssues = <Null>[];
      // json['reportedIssues'].forEach((v) {
      //   reportedIssues!.add(new Null.fromJson(v));
      // });
    }
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    defaultRate = json['defaultRate'];
    contractorRate = json['contractorRate'];
    estimateAppliedRate = json['estimateAppliedRate'];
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
    data['isGeneratedSow'] = this.isGeneratedSow;
    data['isGeneratedPo'] = this.isGeneratedPo;
    data['_id'] = this.sId;
    // if (this.reportedIssues != null) {
    //   data['reportedIssues'] =
    //       this.reportedIssues!.map((v) => v.toJson()).toList();
    // }
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['defaultRate'] = this.defaultRate;
    data['contractorRate'] = this.contractorRate;
    data['estimateAppliedRate'] = this.estimateAppliedRate;
    return data;
  }
}
