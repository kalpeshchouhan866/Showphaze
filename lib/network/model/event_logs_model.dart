class EventLogsModel {
  String? actionById;
  String? description;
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
  String? eventTimezone;
  String? createdAt;
  String? updatedAt;

  EventLogsModel(
      {this.actionById,
        this.description,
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
        this.eventTimezone,
        this.createdAt,
        this.updatedAt});

  EventLogsModel.fromJson(Map<String, dynamic> json) {
    actionById = json['actionById'];
    description = json['description'];
    previousValues = json['previousValues'] != null
        ? new PreviousValues.fromJson(json['previousValues'])
        : null;
    updatedValues = json['updatedValues'] != null
        ? new PreviousValues.fromJson(json['updatedValues'])
        : null;
    activityTime = json['activityTime'];
    sId = json['_id'];
    actionByUserName = json['actionByUserName'];
    positionName = json['positionName'];
    sessionName = json['sessionName'];
    userName = json['userName'];
    userRole = json['userRole'];
    eventName = json['eventName'];
    eventTimezone = json['eventTimezone'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['actionById'] = actionById;
    data['description'] = description;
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
    data['eventTimezone'] = eventTimezone;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}

class PreviousValues {
  String? email;

  PreviousValues({this.email});

  PreviousValues.fromJson(Map<String, dynamic> json) {
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['email'] = email;
    return data;
  }
}
