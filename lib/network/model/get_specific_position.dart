class SpecificPosition {
  String? eventName;
  String? sessionName;
  String? eventTimeZone;
  String? sessionId;
  String? eventVenue;
  String? venueCity;
  String? venueState;
  List<PositionData>? positionData;

  SpecificPosition({
    this.eventName,
    this.sessionName,
    this.eventTimeZone,
    this.sessionId,
    this.positionData,
    this.eventVenue,
    this.venueCity,
    this.venueState,
  });

  factory SpecificPosition.fromJson(Map<String, dynamic> json) {
    return SpecificPosition(
        eventName: json['eventName'],
        sessionName: json['sessionName'],
        eventTimeZone: json['eventTimeZone'],
        sessionId: json['sessionId'],
        positionData: json['positionData'] != null
            ? List<PositionData>.from(
                json['positionData'].map((x) => PositionData.fromJson(x)))
            : [],
        eventVenue: json["eventVenue"],
        venueCity: json["venueCity"],
        venueState: json["venueState"]);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'eventName': eventName,
      'sessionName': sessionName,
      'eventTimeZone': eventTimeZone,
      'sessionId': sessionId,
      'eventVenue': eventVenue,
      'venueCity': venueCity,
      'venueState': venueState,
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
  bool? isClientApproved;
  bool? isClientReApproved;
  String? positionName;
  String? startDate;
  String? timeIn;
  String? timeOut;
  num? numberOfHours;

  num? quantity;
  String? complexity;
  String? selectOption;
  String? attire;
  String? additionalComments;
  String? positionId;
  String? positionDescription;
  String? positionBrief;
  List<String>? equipmentRequired;
  List<String>? tag;
  num? defaultRate;
  num? contractorRate;
  num? estimateAppliedRate;
  num? previousAppliedRate;
  String? notes;
  String? actualStart;
  String? actualEnd;
  String? firstBreak;
  String? afterFirstBreakIn;
  String? secondBreak;
  String? afterSecondBreakIn;
  String? oT;
  String? dT;
  Terms terms;
  String? mealPenalty;

  PositionData({
    this.sId,
    this.isExpand,
    this.positionName,
    this.startDate,
    this.timeIn,
    this.timeOut,
    this.numberOfHours,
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
    this.isClientApproved,
    this.isClientReApproved,
    this.afterSecondBreakIn,
    this.oT,
    this.dT,
    this.previousAppliedRate,
    this.mealPenalty,
    required this.terms,
  });

  factory PositionData.fromJson(Map<String, dynamic> json) {
    return PositionData(
      sId: json['id'],
      positionName: json['positionName'],
      startDate: json['startDate'],
      timeIn: json['timeIn'],
      timeOut: json['timeOut'],
      numberOfHours: json['numberOfHours'],

      quantity: json['quantity'] ?? 0, // Default value for null
      complexity: json['complexity'],
      selectOption: json['selectOption'],
      attire: json['attire'],
      additionalComments: json['additionalComments'],
      positionId: json['positionId'],
      positionDescription: json['positionDescription'],
      positionBrief: json['positionBrief'],
      equipmentRequired: json['equipmentRequired'] != null
          ? List<String>.from(json['equipmentRequired'])
          : [], // Default to empty list if null
      tag: json['tag'] != null ? List<String>.from(json['tag']) : [],
      defaultRate: json['defaultRate'] ?? 0,
      contractorRate: json['contractorRate'] ?? 0,
      estimateAppliedRate: json['estimateAppliedRate'] ?? 0,
      previousAppliedRate: json['estimateAppliedRate'] ?? 0,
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
      isClientApproved: json['isClientApproved'] ?? false,
      isClientReApproved: json['isClientReApproved'] ?? false,
      terms: Terms.fromJson(json['terms'] ?? {}), // Handle null terms
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': sId,
      'positionName': positionName,
      'startDate': startDate,
      'timeIn': timeIn,
      'timeOut': timeOut,
      "numberOfHours": numberOfHours,
      'quantity': quantity,
      'complexity': complexity,
      'selectOption': selectOption,
      'attire': attire,
      'additionalComments': additionalComments,
      'positionId': positionId,
      'positionDescription': positionDescription,
      'positionBrief': positionBrief,
      'equipmentRequired': equipmentRequired,
      'tag': tag,
      'defaultRate': defaultRate,
      'contractorRate': contractorRate,
      'estimateAppliedRate': estimateAppliedRate,
      'previousAppliedRate': previousAppliedRate,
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
