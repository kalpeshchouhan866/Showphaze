class EventLogsData {
  String? sId;
  List<EventLogsModel>? logsData;
  String? createdAt;
  String? updatedAt;
  int? v;

  EventLogsData({this.sId, this.logsData, this.createdAt, this.updatedAt, this.v});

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
  });

  EventLogsModel.fromJson(Map<String, dynamic> json) {
    actionById = json['actionById'];
    description = json['description'];
    positionId = json['positionId'];
    sessionId = json['sessionId'];
    previousValues = json['previousValues'] != null
        ? PreviousValues.fromJson(json['previousValues'])
        : null;
    updatedValues = json['updatedValues'] != null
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
    return data;
  }
}

class PreviousValues {
  String? comments;

  PreviousValues({this.comments});

  PreviousValues.fromJson(Map<String, dynamic> json) {
    comments = json['comments'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['comments'] = comments;
    return data;
  }
}