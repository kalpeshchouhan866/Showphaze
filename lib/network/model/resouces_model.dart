class ResourcesModel {
  String? eventId;
  String? eventName;
  String? eventStart;
  String? eventEnd;
  String? venue;
  String? positionName;

  ResourcesModel(
      {this.eventId,
        this.eventName,
        this.eventStart,
        this.eventEnd,
        this.venue,
        this.positionName});

  ResourcesModel.fromJson(Map<String, dynamic> json) {
    eventId = json['eventId'];
    eventName = json['eventName'];
    eventStart = json['eventStart'];
    eventEnd = json['eventEnd'];
    venue = json['venue'];
    positionName = json['positionName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['eventId'] = eventId;
    data['eventName'] = eventName;
    data['eventStart'] = eventStart;
    data['eventEnd'] = eventEnd;
    data['venue'] = venue;
    data['positionName'] = positionName;
    return data;
  }
}
