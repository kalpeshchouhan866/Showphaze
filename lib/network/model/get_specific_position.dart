class SpecificPosition {
  String? eventName;
  String? sessionName;
  List<PositionData>? positionData;

  SpecificPosition({
    this.eventName,
    this.sessionName,
    this.positionData,
  });

  factory SpecificPosition.fromJson(Map<String, dynamic> json) {
    return SpecificPosition(
      eventName: json['eventName'],
      sessionName: json['sessionName'],
      positionData: json['positionData'] != null
          ? List<PositionData>.from(json['positionData'].map((x) => PositionData.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'eventName': eventName,
      'sessionName': sessionName,
    };
    if (positionData != null) {
      data['positionData'] = positionData!.map((x) => x.toJson()).toList();
    }
    return data;
  }
}

class PositionData {
  bool? isExpand;
  final String positionName;
  final String startDate;
  final String timeIn;
  final String timeOut;
  final int quantity;
  final String complexity;
  final String selectOption;
  final String attire;
  final String positionId;
  final String positionDescription;
  final String positionBrief;
  final List<String> equipmentRequired;
  final List<String> tag;
  final int defaultRate;
  final int contractorRate;
  final String? notes;
  final String? actualStart;
  final String? actualEnd;
  final String? firstBreak;
  final String? afterFirstBreakIn;
  final String? secondBreak;
  final String? afterSecondBreakIn;
  final String? oT;
  final String? dT;

  PositionData({
    this.isExpand,
    required this.positionName,
    required this.startDate,
    required this.timeIn,
    required this.timeOut,
    required this.quantity,
    required this.complexity,
    required this.selectOption,
    required this.attire,
    required this.positionId,
    required this.positionDescription,
    required this.positionBrief,
    required this.equipmentRequired,
    required this.tag,
    required this.defaultRate,
    required this.contractorRate,
    this.notes,
    this.actualStart,
    this.actualEnd,
    this.firstBreak,
    this.afterFirstBreakIn,
    this.secondBreak,
    this.afterSecondBreakIn,
    this.oT,
    this.dT,
  });

  factory PositionData.fromJson(Map<String, dynamic> json) {
    return PositionData(
      positionName: json['positionName'],
      startDate: json['startDate'],
      timeIn: json['timeIn'],
      timeOut: json['timeOut'],
      quantity: json['quantity'],
      complexity: json['complexity'],
      selectOption: json['selectOption'],
      attire: json['attire'],
      positionId: json['positionId'],
      positionDescription: json['positionDescription'],
      positionBrief: json['positionBrief'],
      equipmentRequired: List<String>.from(json['equipmentRequired']),
      tag: List<String>.from(json['tag']),
      defaultRate: json['defaultRate'],
      contractorRate: json['contractorRate'],
      notes: json['notes'],
      actualStart: json['actualStart'],
      actualEnd: json['actualEnd'],
      firstBreak: json['firstBreak'],
      afterFirstBreakIn: json['afterFirstBreakIn'],
      secondBreak: json['secondBreak'],
      afterSecondBreakIn: json['afterSecondBreakIn'],
      oT: json['oT'],
      dT: json['dT'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'positionName': positionName,
      'startDate': startDate,
      'timeIn': timeIn,
      'timeOut': timeOut,
      'quantity': quantity,
      'complexity': complexity,
      'selectOption': selectOption,
      'attire': attire,
      'positionId': positionId,
      'positionDescription': positionDescription,
      'positionBrief': positionBrief,
      'equipmentRequired': equipmentRequired,
      'tag': tag,
      'defaultRate': defaultRate,
      'contractorRate': contractorRate,
      'notes': notes,
      'actualStart': actualStart,
      'actualEnd': actualEnd,
      'firstBreak': firstBreak,
      'afterFirstBreakIn': afterFirstBreakIn,
      'secondBreak': secondBreak,
      'afterSecondBreakIn': afterSecondBreakIn,
      'oT': oT,
      'dT': dT,
    };
  }
}

