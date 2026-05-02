class SessionLogsModel {
  final String? id;
  final List<LogsData>? logsData;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SessionLogsModel({
    this.id,
    this.logsData,
    this.createdAt,
    this.updatedAt,
  });

  factory SessionLogsModel.fromJson(Map<String, dynamic> json) {
    return SessionLogsModel(
      id: json['_id'] as String?,
      logsData: (json['logsData'] as List<dynamic>?)
          ?.map((e) => LogsData.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'logsData': logsData?.map((e) => e.toJson()).toList(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

class LogsData {
  final String? actionById;
  final String? positionId;
  final String? description;
  final PreviousValues? previousValues;
  final UpdatedValues? updatedValues;
  final DateTime? activityTime;
  final String? id;
  final String? actionByName;
  final String? sessionId;
  final String? userId;
  final ExtraValues? extraValues;

  LogsData({
    this.actionById,
    this.positionId,
    this.description,
    this.previousValues,
    this.updatedValues,
    this.activityTime,
    this.id,
    this.actionByName,
    this.sessionId,
    this.userId,
    this.extraValues,
  });

  factory LogsData.fromJson(Map<String, dynamic> json) {
    return LogsData(
      actionById: json['actionById'] as String?,
      positionId: json['positionId'] as String?,
      description: json['description'] as String?,
      previousValues: json['previousValues'] == null
          ? null
          : PreviousValues.fromJson(
              json['previousValues'] as Map<String, dynamic>),
      updatedValues: json['updatedValues'] == null
          ? null
          : UpdatedValues.fromJson(
              json['updatedValues'] as Map<String, dynamic>),
      activityTime: json['activityTime'] == null
          ? null
          : DateTime.parse(json['activityTime'] as String),
      id: json['_id'] as String?,
      actionByName: json['actionByName'] as String?,
      sessionId: json['sessionId'] as String?,
      userId: json['userId'] as String?,
      extraValues: json['extraValues'] == null
          ? null
          : ExtraValues.fromJson(json['extraValues'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'actionById': actionById,
      'positionId': positionId,
      'description': description,
      'previousValues': previousValues?.toJson(),
      'updatedValues': updatedValues?.toJson(),
      'activityTime': activityTime?.toIso8601String(),
      '_id': id,
      'actionByName': actionByName,
      'sessionId': sessionId,
      'userId': userId,
      'extraValues': extraValues?.toJson(),
    };
  }
}

class PreviousValues {
  final String? afterSecondBreakIn;
  final String? afterFirstBreakIn;
  final String? secondBreak;
  final String? actualEnd;
  final String? actualStart;
  final String? firstBreak;
  final String? mealBreak;
  final String? mealBreakIn;
  final String? secondBreakIn;
  final String? secondBreakOut;

  final String? sessionId;
  final String? id;
  final String? name;
  final dynamic oT;
  final dynamic dT;

  PreviousValues({
    this.afterSecondBreakIn,
    this.afterFirstBreakIn,
    this.secondBreak,
    this.actualEnd,
    this.actualStart,
    this.sessionId,
    this.firstBreak,
    this.mealBreak,
    this.mealBreakIn,
    this.secondBreakIn,
    this.secondBreakOut,
    this.id,
    this.name,
    this.oT,
    this.dT,
  });

  factory PreviousValues.fromJson(Map<String, dynamic> json) {
    return PreviousValues(
      afterSecondBreakIn: json['afterSecondBreakIn'] as String?,
      secondBreak: json['secondBreak'] as String?,
      actualEnd: json['actualEnd'] as String?,
      afterFirstBreakIn: json['afterFirstBreakIn'] as String?,
      actualStart: json['actualStart'] as String?,
      sessionId: json['sessionId'] as String?,
      id: json['id'] as String?,
      name: json['name'] as String?,
      oT: json['oT'],
      dT: json['dT'],
      firstBreak: json['firstBreak'] as String?,
      mealBreak: json['mealBreak'] as String?,
      mealBreakIn: json['mealBreakIn'] as String?,
      secondBreakIn: json['secondBreakIn'] as String?,
      secondBreakOut: json['secondBreakOut'] as String?,

    );
  }

  Map<String, dynamic> toJson() {
    return {
      'afterSecondBreakIn': afterSecondBreakIn,
      'secondBreak': secondBreak,
      'actualEnd': actualEnd,
      'afterFirstBreakIn': afterFirstBreakIn,
      'actualStart': actualStart,
      'sessionId': sessionId,
      'id': id,
      'name': name,
      'oT': oT,
      'dT': dT,
      'firstBreak': firstBreak,
      'mealBreak': mealBreak,
      'mealBreakIn': mealBreakIn,
      'secondBreakIn': secondBreakIn,
      'secondBreakOut': secondBreakOut,   
    };
  }
}

class UpdatedValues {
  final String? afterFirstBreakIn;
  final bool? qrGeneratedTime;
  final String? secondBreak;
  final String? actualEnd;
  final String? actualStart;
  final String? firstBreak;



  final String? mealBreakOut;
  final String? mealBreakIn;
  final String? secondBreakIn;
  final String? secondBreakOut;
  final String? mealPenalty;
  final String? mealPenaltyHours;
  final String? oT;
  final String? dT;

  UpdatedValues({
    this.afterFirstBreakIn,
    this.qrGeneratedTime,
    this.firstBreak,
    this.secondBreak,
    this.actualEnd,
    this.actualStart,
    this.mealBreakOut,
    this.mealBreakIn,
    this.secondBreakIn,
    this.secondBreakOut,  
    
    this.mealPenalty,
    this.mealPenaltyHours,
    this.oT,
    this.dT,
  });

  factory UpdatedValues.fromJson(Map<String, dynamic> json) {
    return UpdatedValues(
      afterFirstBreakIn: json['afterFirstBreakIn'] as String?,
      qrGeneratedTime: json['qrGeneratedTime'] as bool?,
      secondBreak: json['secondBreak'] as String?,
      actualEnd: json['actualEnd'] as String?,
      firstBreak: json['firstBreak'] as String?,
      actualStart: json['actualStart'] as String?,
      
      mealPenalty: json['mealPenalty'] as String?,
      mealPenaltyHours: json['mealPenaltyHours'] as String?,
      oT: json['oT'] as String?,
      dT: json['dT'] as String?,
      mealBreakOut: json['mealBreakOut'] as String?,
      mealBreakIn: json['mealBreakIn'] as String?,
      secondBreakIn: json['secondBreakIn'] as String?,
      secondBreakOut: json['secondBreakOut'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'afterFirstBreakIn': afterFirstBreakIn,
      'qrGeneratedTime': qrGeneratedTime,
      'secondBreak': secondBreak,
      'actualEnd': actualEnd,
      'actualStart': actualStart,
      'mealBreakOut': mealBreakOut,
      'mealBreakIn': mealBreakIn,
      'secondBreakIn': secondBreakIn,
      'firstBreak': firstBreak,
      'secondBreakOut': secondBreakOut, 
      'mealPenalty': mealPenalty,
      'mealPenaltyHours': mealPenaltyHours,
      'oT': oT,
      'dT': dT,
    };
  }
}

class ExtraValues {
  // Add fields here if you find any in the actual response
  // Currently the sample response shows extraValues as null

  ExtraValues();

  factory ExtraValues.fromJson(Map<String, dynamic> json) {
    return ExtraValues();
  }

  Map<String, dynamic> toJson() {
    return {};
  }
}