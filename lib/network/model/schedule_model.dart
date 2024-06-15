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
  String? eventVenue;
  String? sessionName;
  String? sessionLocation;
  String? eventId;
  String? sessionId;
  String? id;
  String? positionName;
  String? startDate;
  String? startTime;
  String? endTime;
  String? location;

  EventData(
      {this.eventName,
        this.eventVenue,
        this.sessionName,
        this.sessionLocation,
        this.eventId,
        this.sessionId,
        this.id,
        this.positionName,
        this.startDate,
        this.startTime,
        this.endTime,
        this.location,
      });

  EventData.fromJson(Map<String, dynamic> json) {
    eventName = json['eventName'];
    eventVenue = json['eventVenue'];
    sessionName = json['sessionName'];
    sessionLocation = json['sessionLocation'];
    eventId = json['eventId'];
    sessionId = json['sessionId'];
    id = json['id'];
    positionName = json['positionName'];
    startDate = json['startDate'];
    startTime = json['startTime'];
    endTime = json['endTime'];
    location = json['location']??json["sessionLocation"];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['eventName'] = eventName;
    data['eventVenue'] = eventVenue;
    data['sessionName'] = sessionName;
    data['sessionLocation'] = sessionLocation;
    data['eventId'] = eventId;
    data['sessionId'] = sessionId;
    data['id'] = id;
    data['positionName'] = positionName;
    data['startDate'] = startDate;
    data['startTime'] = startTime;
    data['endTime'] = endTime;
    data['location'] = location;
    return data;
  }
}
