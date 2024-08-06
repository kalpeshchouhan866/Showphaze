class SpecificPosition {
  String? eventName;
  String? sessionName;
  String? sessionId;
  List<PositionData>? positionData;

  SpecificPosition({
    this.eventName,
    this.sessionName,
    this.sessionId,
    this.positionData,
  });

  factory SpecificPosition.fromJson(Map<String, dynamic> json) {
    return SpecificPosition(
      eventName: json['eventName'],
      sessionName: json['sessionName'],
      sessionId: json['sessionId'],
      positionData: json['positionData'] != null
          ? List<PositionData>.from(json['positionData'].map((x) => PositionData.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'eventName': eventName,
      'sessionName': sessionName,
      'sessionId': sessionId,
    };
    if (positionData != null) {
      data['positionData'] = positionData!.map((x) => x.toJson()).toList();
    }
    return data;
  }
}

class PositionData {
  String? sId;
  bool? isExpand;
  final String? positionName;
  final String? startDate;
  final String? timeIn;
  final String? timeOut;
  final int? quantity;
  final String? complexity;
  final String? selectOption;
  final String? attire;
  String? additionalComments;
  final String? positionId;
  final String? positionDescription;
  final String? positionBrief;
  final List<String>? equipmentRequired;
  final List<String>? tag;
  final int? defaultRate;
  final int? contractorRate;
  final int? estimateAppliedRate;
  final String? notes;
  final String? actualStart;
  final String? actualEnd;
  final String? firstBreak;
  final String? afterFirstBreakIn;
  final String? secondBreak;
  final String? afterSecondBreakIn;
  final String? oT;
  final String? dT;
  final String? mealPenalty;
  final Terms terms;

  PositionData({
    this.sId,
    this.isExpand,
    this.positionName,
    this.startDate,
    this.timeIn,
    this.timeOut,
    this.quantity,
    this.complexity,
    this.selectOption,
    this.attire,
    this.additionalComments,
    this.positionId,
    this.positionDescription,
    this.positionBrief,
    this.equipmentRequired,
    this.tag,
    this.defaultRate,
    this.contractorRate,
    this.estimateAppliedRate,
    this.notes,
    this.actualStart,
    this.actualEnd,
    this.firstBreak,
    this.afterFirstBreakIn,
    this.secondBreak,
    this.afterSecondBreakIn,
    this.oT,
    this.dT,
    this.mealPenalty,
    required this.terms,
  });

  factory PositionData.fromJson(Map<String, dynamic> json) {
    return PositionData(
      sId : json['id'],
      positionName: json['positionName'],
      startDate: json['startDate'],
      timeIn: json['timeIn'],
      timeOut: json['timeOut'],
      quantity: json['quantity'] != null ? json['quantity'] : 0,  // Default value for null
      complexity: json['complexity'],
      selectOption: json['selectOption'],
      attire: json['attire'],
      additionalComments : json['additionalComments'],
      positionId: json['positionId'],
      positionDescription: json['positionDescription'],
      positionBrief: json['positionBrief'],
      equipmentRequired: json['equipmentRequired'] != null
          ? List<String>.from(json['equipmentRequired'])
          : [],  // Default to empty list if null
      tag: json['tag'] != null ? List<String>.from(json['tag']) : [],
      defaultRate: json['defaultRate'] != null ? json['defaultRate'] : 0,
      contractorRate: json['contractorRate'] != null ? json['contractorRate'] : 0,
      estimateAppliedRate: json['estimateAppliedRate'] != null ? json['estimateAppliedRate'] : 0,
      notes: json['notes'],
      actualStart: json['actualStart'],
      actualEnd: json['actualEnd'],
      firstBreak: json['firstBreak'],
      afterFirstBreakIn: json['afterFirstBreakIn'],
      secondBreak: json['secondBreak'],
      afterSecondBreakIn: json['afterSecondBreakIn'],
      oT: json['oT'],
      dT: json['dT'],
      mealPenalty: json['mealPenalty'],
      terms: Terms.fromJson(json['terms'] ?? {}),  // Handle null terms
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': sId,
      'positionName': positionName,
      'startDate': startDate,
      'timeIn': timeIn,
      'timeOut': timeOut,
      'quantity': quantity,
      'complexity': complexity,
      'selectOption': selectOption,
      'attire': attire,
      'additionalComments' : this.additionalComments,
      'positionId': positionId,
      'positionDescription': positionDescription,
      'positionBrief': positionBrief,
      'equipmentRequired': equipmentRequired,
      'tag': tag,
      'defaultRate': defaultRate,
      'contractorRate': contractorRate,
      'estimateAppliedRate': estimateAppliedRate,
      'notes': notes,
      'actualStart': actualStart,
      'actualEnd': actualEnd,
      'firstBreak': firstBreak,
      'afterFirstBreakIn': afterFirstBreakIn,
      'secondBreak': secondBreak,
      'afterSecondBreakIn': afterSecondBreakIn,
      'oT': oT,
      'dT': dT,
      'mealPenalty': mealPenalty,
      'terms': terms.toJson(),
    };
  }
}

class Terms {
  final int halfDayHours;
  final int fullDayHours;
  final int overTimeHours;

  Terms({
    required this.halfDayHours,
    required this.fullDayHours,
    required this.overTimeHours,
  });

  factory Terms.fromJson(Map<String, dynamic> json) {
    return Terms(
      halfDayHours: json['halfDayHours'] ?? 0,
      fullDayHours: json['fullDayHours'] ?? 0,
      overTimeHours: json['overTimeHours'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'halfDayHours': halfDayHours,
      'fullDayHours': fullDayHours,
      'overTimeHours': overTimeHours,
    };
  }
}



