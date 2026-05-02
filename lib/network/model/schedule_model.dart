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
  String? meetingLocation;
  String? eventId;
  String? sessionId;
  String? id;
  String? positionName;
  String? timeIn;
  String? timeOut;
  String? eventTimeZone;
  String? startDate;
  String? startTime;
  String? endTime;
  int? numberOfHours;
  String? location;
  int? positionOrder;

  EventData({
    this.eventName,
    this.eventVenue,
    this.sessionName,
    this.meetingLocation,
    this.eventId,
    this.sessionId,
    this.id,
    this.eventTimeZone,
    this.positionName,
    this.startDate,
    this.startTime,
    this.endTime,
    this.location,
    this.timeOut,
    this.timeIn,
    this.numberOfHours,
    this.positionOrder,
  });

  EventData.fromJson(Map<String, dynamic> json) {
    eventName = json['eventName'];
    eventVenue = json['eventVenue'];
    sessionName = json['sessionName'];
    meetingLocation = json['meetingLocation'];
    eventId = json['eventId'];
    sessionId = json['sessionId'];
    id = json['id'];
    positionName = json['positionName'];
    eventTimeZone = json['eventTimeZone'];
    timeIn = json['timeIn'];
    timeOut = json['timeOut'];
    startDate = json['startDate'];
    startTime = json['startTime'];
    endTime = json['endTime'];
    numberOfHours = json['numberOfHours'];
    location = json['location'] ?? json["meetingLocation"];
    if (json['positionOrder'] is String) {
      positionOrder = int.tryParse(json['positionOrder']);
    } else {
      positionOrder = json['positionOrder'];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['eventName'] = eventName;
    data['eventVenue'] = eventVenue;
    data['sessionName'] = sessionName;
    data['meetingLocation'] = meetingLocation;
    data['eventId'] = eventId;
    data['sessionId'] = sessionId;
    data['id'] = id;
    data['positionName'] = positionName;
    data['eventTimeZone'] = eventTimeZone;
    data['startDate'] = startDate;
    data['startTime'] = startTime;
    data['endTime'] = endTime;
    data['location'] = location;
    data['timeOut'] = timeOut;
    data['numberOfHours'] = numberOfHours;
    data['timeIn'] = timeIn;
    data['positionOrder'] = positionOrder;
    return data;
  }
}
