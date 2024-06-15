class ScheduleDetailModel {
  String? eventId;
  String? eventName;
  String? eventVenue;
  String? positionName;
  String? eventLocation;
  String? startDate;
  String? timeIn;
  String? timeOut;
  String? complexity;
  String? info;
  String? attire;
  String? comments;
  String? actualStart;
  String? actualEnd;
  String? firstBreak;
  String? afterFirstBreakIn;
  String? secondBreak;
  String? afterSecondBreakIn;
  String? oT;
  String? dT;
  String? mealPenalty;
  String? notes;
  String? location;
  String? clientName;
  String? coordinatorName;
  String? lat;
  String? long;

  ScheduleDetailModel(
      {this.eventId,
        this.eventName,
      this.eventVenue,
      this.positionName,
        this.eventLocation,
      this.startDate,
      this.timeIn,
      this.timeOut,
      this.complexity,
      this.info,
      this.attire,
      this.comments,
      this.actualStart,
      this.actualEnd,
      this.firstBreak,
      this.afterFirstBreakIn,
      this.secondBreak,
      this.afterSecondBreakIn,
      this.oT,
      this.dT,
      this.mealPenalty,
      this.notes,
      this.location,
      this.clientName,
      this.coordinatorName,
      this.lat,
      this.long});

  ScheduleDetailModel.fromJson(Map<String, dynamic> json) {
    eventId = json['eventId'];
    eventName = json['eventName'];
    eventVenue = json['eventVenue'];
    positionName = json['positionName'];
    eventLocation = json['eventLocation'];
    startDate = json['startDate'];
    timeIn = json['timeIn'];
    timeOut = json['timeOut'];
    complexity = json['complexity'];
    info = json['info'];
    attire = json['attire'];
    comments = json['comments'];
    actualStart = json['actualStart'];
    actualEnd = json['actualEnd'];
    firstBreak = json['firstBreak'];
    afterFirstBreakIn = json['afterFirstBreakIn'];
    secondBreak = json['secondBreak'];
    afterSecondBreakIn = json['afterSecondBreakIn'];
    oT = json['oT'];
    dT = json['dT'];
    mealPenalty = json['mealPenalty'];
    notes = json['notes'];
    location = json['location'];
    clientName = json['clientName'];
    coordinatorName = json['coordinatorName'];
    lat = json['lat'];
    long = json['long'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['eventId'] = eventId;
    data['eventName'] = eventName;
    data['eventVenue'] = eventVenue;
    data['positionName'] = positionName;
    data['eventLocation'] = eventLocation;
    data['startDate'] = startDate;
    data['timeIn'] = timeIn;
    data['timeOut'] = timeOut;
    data['complexity'] = complexity;
    data['info'] = info;
    data['attire'] = attire;
    data['comments'] = comments;
    data['actualStart'] = actualStart;
    data['actualEnd'] = actualEnd;
    data['firstBreak'] = firstBreak;
    data['afterFirstBreakIn'] = afterFirstBreakIn;
    data['secondBreak'] = secondBreak;
    data['afterSecondBreakIn'] = afterSecondBreakIn;
    data['oT'] = oT;
    data['dT'] = dT;
    data['mealPenalty'] = mealPenalty;
    data['notes'] = notes;
    data['location'] = location;
    data['clientName'] = clientName;
    data['coordinatorName'] = coordinatorName;
    data['lat'] = lat;
    data['long'] = long;
    return data;
  }
}
