class EventLogsData {
  String? sId;
  List<EventLogsModel>? logsData;
  String? createdAt;
  String? updatedAt;
  int? v;

  EventLogsData(
      {this.sId, this.logsData, this.createdAt, this.updatedAt, this.v});

  EventLogsData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    if (json['logsData'] != null) {
      logsData = <EventLogsModel>[];
      json['logsData'].forEach((v) {
        logsData!.add(EventLogsModel.fromJson(v));
      });
    }
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    v = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    if (logsData != null) {
      data['logsData'] = logsData!.map((v) => v.toJson()).toList();
    }
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = v;
    return data;
  }
}

class EventLogsModel {
  String? actionById;
  String? description;
  String? positionId;
  String? sessionId;
  PreviousValues? previousValues;
  PreviousValues? updatedValues;
  String? activityTime;
  String? sId;
  String? actionByUserName;
  String? positionName;
  String? sessionName;
  String? userName;
  String? userRole;
  String? eventName;
  String? eventTimeZone;

  EventLogsModel({
    this.actionById,
    this.description,
    this.positionId,
    this.sessionId,
    this.previousValues,
    this.updatedValues,
    this.activityTime,
    this.sId,
    this.actionByUserName,
    this.positionName,
    this.sessionName,
    this.userName,
    this.userRole,
    this.eventName,
    this.eventTimeZone,
  });

  EventLogsModel.fromJson(Map<String, dynamic> json) {
    actionById = json['actionById'];
    description = json['description'];
    positionId = json['positionId'];
    sessionId = json['sessionId'];
    previousValues =
        json['previousValues'] != null && json['previousValues'] is Map
            ? PreviousValues.fromJson(json['previousValues'])
            : null;
    updatedValues =
        json['updatedValues'] != null && json['updatedValues'] is Map
            ? PreviousValues.fromJson(json['updatedValues'])
            : null;
    activityTime = json['activityTime'];
    sId = json['_id'];
    actionByUserName = json['actionByUserName'];
    positionName = json['positionName'];
    sessionName = json['sessionName'];
    userName = json['userName'];
    userRole = json['userRole'];
    eventName = json['eventName'];
    eventTimeZone = json['eventTimeZone'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['actionById'] = actionById;
    data['description'] = description;
    data['positionId'] = positionId;
    data['sessionId'] = sessionId;
    if (previousValues != null) {
      data['previousValues'] = previousValues!.toJson();
    }
    if (updatedValues != null) {
      data['updatedValues'] = updatedValues!.toJson();
    }
    data['activityTime'] = activityTime;
    data['_id'] = sId;
    data['actionByUserName'] = actionByUserName;
    data['positionName'] = positionName;
    data['sessionName'] = sessionName;
    data['userName'] = userName;
    data['userRole'] = userRole;
    data['eventName'] = eventName;
    data['eventTimeZone'] = eventTimeZone;
    return data;
  }
}

class PreviousValues {
  String? comments;
  String? timeIn;
  String? timeOut;
  String? actualStart;
  String? actualEnd;
  String? contractorActualStart;
  String? contractorActualEnd;
  String? oT;
  String? dT;
  String? contractorOT;
  String? contractorDT;
  String? actualMidnightOT;
  String? contractorActualMidnightOT;
  String? mealPenalty;
  String? mealPenaltyHours;
  String? contractorMealPenalty;
  String? contractorMealPenaltyHours;
  String? name;
  dynamic profit;
  dynamic grandTotalEstimate;

  PreviousValues({
    this.comments,
    this.timeIn,
    this.timeOut,
    this.actualStart,
    this.actualEnd,
    this.contractorActualStart,
    this.contractorActualEnd,
    this.oT,
    this.dT,
    this.contractorOT,
    this.contractorDT,
    this.actualMidnightOT,
    this.contractorActualMidnightOT,
    this.mealPenalty,
    this.mealPenaltyHours,
    this.contractorMealPenalty,
    this.contractorMealPenaltyHours,
    this.name,
    this.profit,
    this.grandTotalEstimate,
  });

  PreviousValues.fromJson(Map<String, dynamic> json) {
    comments = json['comments'];
    timeIn = json['timeIn'];
    timeOut = json['timeOut'];
    actualStart = json['actualStart'];
    actualEnd = json['actualEnd'];
    contractorActualStart = json['contractorActualStart'];
    contractorActualEnd = json['contractorActualEnd'];
    oT = json['oT']?.toString();
    dT = json['dT']?.toString();
    contractorOT = json['contractorOT']?.toString();
    contractorDT = json['contractorDT']?.toString();
    actualMidnightOT = json['actualMidnightOT']?.toString();
    contractorActualMidnightOT = json['contractorActualMidnightOT']?.toString();
    mealPenalty = json['mealPenalty'];
    mealPenaltyHours = json['mealPenaltyHours']?.toString();
    contractorMealPenalty = json['contractorMealPenalty'];
    contractorMealPenaltyHours = json['contractorMealPenaltyHours']?.toString();
    name = json['name'];
    profit = json['profit'];
    grandTotalEstimate = json['grandTotalEstimate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['comments'] = comments;
    data['timeIn'] = timeIn;
    data['timeOut'] = timeOut;
    data['actualStart'] = actualStart;
    data['actualEnd'] = actualEnd;
    data['contractorActualStart'] = contractorActualStart;
    data['contractorActualEnd'] = contractorActualEnd;
    data['oT'] = oT;
    data['dT'] = dT;
    data['contractorOT'] = contractorOT;
    data['contractorDT'] = contractorDT;
    data['actualMidnightOT'] = actualMidnightOT;
    data['contractorActualMidnightOT'] = contractorActualMidnightOT;
    data['mealPenalty'] = mealPenalty;
    data['mealPenaltyHours'] = mealPenaltyHours;
    data['contractorMealPenalty'] = contractorMealPenalty;
    data['contractorMealPenaltyHours'] = contractorMealPenaltyHours;
    data['name'] = name;
    data['profit'] = profit;
    data['grandTotalEstimate'] = grandTotalEstimate;
    return data;
  }
}
