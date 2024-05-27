class ScheduleModel {
  String? eventName;
  String? sessionName;
  String? sessionId;
  String? id;
  String? positionName;
  String? startDate;

  ScheduleModel(
      {this.eventName,
        this.sessionName,
        this.sessionId,
        this.id,
        this.positionName,
        this.startDate});

  ScheduleModel.fromJson(Map<String, dynamic> json) {
    eventName = json['eventName'];
    sessionName = json['sessionName'];
    sessionId = json['sessionId'];
    id = json['id'];
    positionName = json['positionName'];
    startDate = json['startDate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['eventName'] = eventName;
    data['sessionName'] = sessionName;
    data['sessionId'] = sessionId;
    data['id'] = id;
    data['positionName'] = positionName;
    data['startDate'] = startDate;
    return data;
  }
}
