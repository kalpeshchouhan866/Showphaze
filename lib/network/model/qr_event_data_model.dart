class QrEventDataModel {
  final List<PositionModel>? positions;
  final String? eventName;
  final String? eventTimezone;
  final String? sessionName;

  QrEventDataModel({
    this.positions,
    this.eventName,
    this.eventTimezone,
    this.sessionName,
  });

  factory QrEventDataModel.fromJson(Map<String, dynamic> json) {
    return QrEventDataModel(
      positions: (json['positions'] as List?)
          ?.map((e) => PositionModel.fromJson(e))
          .toList(),
      eventName: json['eventName'] as String?,
      eventTimezone: json['eventTimezone'] as String?,
      sessionName: json['sessionName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'positions': positions?.map((e) => e.toJson()).toList(),
      'eventName': eventName,
      'eventTimezone': eventTimezone,
      'sessionName': sessionName,
    };
  }
}

class PositionModel {
  final String? id;
  final String? startDate;
  final String? positionName;
  final num? positionOrder;
  final String? actualStart;
  final String? contractorActualStart;
  final String? actualEnd;
  final String? contractorActualEnd;
  final String? afterFirstBreakIn;
  final String? contractorAfterFirstBreakIn;
  final String? firstBreak;
  final String? contractorFirstBreak;
  final String? secondBreak;
  final String? contractorSecondBreak;
  final String? afterSecondBreakIn;
  final String? contractorAfterSecondBreakIn;

  PositionModel({
    this.id,
    this.startDate,
    this.positionName,
    this.positionOrder,
    this.actualStart,
    this.contractorActualStart,
    this.actualEnd,
    this.contractorActualEnd,
    this.afterFirstBreakIn,
    this.contractorAfterFirstBreakIn,
    this.firstBreak,
    this.contractorFirstBreak,
    this.secondBreak,
    this.contractorSecondBreak,
    this.afterSecondBreakIn,
    this.contractorAfterSecondBreakIn,
  });

  factory PositionModel.fromJson(Map<String, dynamic> json) {
    return PositionModel(
      id: json['_id'] as String?,
      startDate: json['startDate'] as String?,
      positionName: json['positionName'] as String?,
      positionOrder: json['positionOrder'] is String
          ? num.tryParse(json['positionOrder']) ?? 0
          : json['positionOrder'] ?? 0,
      actualStart: json['actualStart'] as String?,
      contractorActualStart: json['contractor_actualStart'] as String?,
      actualEnd: json['actualEnd'] as String?,
      contractorActualEnd: json['contractor_actualEnd'] as String?,
      afterFirstBreakIn: json['afterFirstBreakIn'] as String?,
      contractorAfterFirstBreakIn:
          json['contractor_afterFirstBreakIn'] as String?,
      firstBreak: json['firstBreak'] as String?,
      contractorFirstBreak: json['contractor_firstBreak'] as String?,
      secondBreak: json['secondBreak'] as String?,
      contractorSecondBreak: json['contractor_secondBreak'] as String?,
      afterSecondBreakIn: json['afterSecondBreakIn'] as String?,
      contractorAfterSecondBreakIn:
          json['contractor_afterSecondBreakIn'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'startDate': startDate,
      'positionName': positionName,
      'positionOrder': positionOrder,
      'actualStart': actualStart,
      'contractor_actualStart': contractorActualStart,
      'actualEnd': actualEnd,
      'contractor_actualEnd': contractorActualEnd,
      'afterFirstBreakIn': afterFirstBreakIn,
      'contractor_afterFirstBreakIn': contractorAfterFirstBreakIn,
      'firstBreak': firstBreak,
      'contractor_firstBreak': contractorFirstBreak,
      'secondBreak': secondBreak,
      'contractor_secondBreak': contractorSecondBreak,
      'afterSecondBreakIn': afterSecondBreakIn,
      'contractor_afterSecondBreakIn': contractorAfterSecondBreakIn,
    };
  }
}
