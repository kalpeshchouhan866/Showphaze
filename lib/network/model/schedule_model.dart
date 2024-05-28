class ScheduleModel {
  int? eventCount;
  List<EventData>? eventData;

  ScheduleModel({this.eventCount, this.eventData});

  ScheduleModel.fromJson(Map<String, dynamic> json) {
    eventCount = json['eventCount'];
    if (json['eventData'] != null) {
      eventData = <EventData>[];
      json['eventData'].forEach((v) {
        eventData!.add(EventData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['eventCount'] = eventCount;
    if (eventData != null) {
      data['eventData'] = eventData!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class EventData {
  String? eventName;
  String? sessionName;
  String? sessionId;
  String? id;
  String? positionName;
  String? startDate;

  EventData(
      {this.eventName,
        this.sessionName,
        this.sessionId,
        this.id,
        this.positionName,
        this.startDate});

  EventData.fromJson(Map<String, dynamic> json) {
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
