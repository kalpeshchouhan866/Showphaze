class NewOpportunitiesModel {
  final List<OpportunitiesEventDataModel> data;
  final int currentPage;
  final int limit;
  final int total;
  final int totalPages;

  NewOpportunitiesModel({
    required this.data,
    required this.currentPage,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory NewOpportunitiesModel.fromJson(Map<String, dynamic> json) {
    return NewOpportunitiesModel(
      data: (json['data'] as List)
          .map((item) => OpportunitiesEventDataModel.fromJson(item))
          .toList(),
      currentPage: json['currentPage'],
      limit: json['limit'],
      total: json['total'],
      totalPages: json['totalPages'],
    );
  }
}

class OpportunitiesEventDataModel {
  String? eventId;
  String? eventName;
  String? eventStart;
  String? eventEnd;
  String? eventTimezone;
  String? venue;
  String? venueAddressLine1;
  String? venueCity;
  String? venueState;
  String? venueZipCode;
  String? lat;
  String? long;
  String? sessionId;
  String? sessionStart;
  String? sessionEnd;
  String? location;
  String? sessionVenueAddressLine1;
  String? sessionVenueCity;
  String? sessionVenueState;
  String? sessionVenueZipCode;
  List<Position>? positions;
  String? opportunityStatus;

  OpportunitiesEventDataModel({
    this.eventId,
    this.eventName,
    this.eventStart,
    this.eventEnd,
    this.eventTimezone,
    this.venue,
    this.venueAddressLine1,
    this.venueCity,
    this.venueState,
    this.venueZipCode,
    this.lat,
    this.long,
    this.sessionId,
    this.sessionStart,
    this.sessionEnd,
    this.location,
    this.sessionVenueAddressLine1,
    this.sessionVenueCity,
    this.sessionVenueState,
    this.sessionVenueZipCode,
    this.positions,
    this.opportunityStatus,
  });

  factory OpportunitiesEventDataModel.fromJson(Map<String, dynamic> json) {
    return OpportunitiesEventDataModel(
      eventId: json['eventId'],
      eventName: json['eventName'],
      eventStart: json['eventStart'],
      eventEnd: json['eventEnd'],
      eventTimezone: json['eventTimezone'],
      venue: json['venue'],
      venueAddressLine1: json['venueAddressLine1'],
      venueCity: json['venueCity'],
      venueState: json['venueState'],
      venueZipCode: json['venueZipCode'],
      lat: json['lat'],
      long: json['long'],
      sessionId: json['sessionId'],
      sessionStart: json['sessionStart'],
      sessionEnd: json['sessionEnd'],
      location: json['location'],
      sessionVenueAddressLine1: json['sessionVenueAddressLine1'],
      sessionVenueCity: json['sessionVenueCity'],
      sessionVenueState: json['sessionVenueState'],
      sessionVenueZipCode: json['sessionVenueZipCode'],
      positions: (json['positions'] as List<dynamic>?)
          ?.map((e) => Position.fromJson(e as Map<String, dynamic>))
          .toList(),
      opportunityStatus: json['opportunityStatus'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'eventId': eventId,
      'eventName': eventName,
      'eventStart': eventStart,
      'eventEnd': eventEnd,
      'eventTimezone': eventTimezone,
      'venue': venue,
      'venueAddressLine1': venueAddressLine1,
      'venueCity': venueCity,
      'venueState': venueState,
      'venueZipCode': venueZipCode,
      'lat': lat,
      'long': long,
      'sessionId': sessionId,
      'sessionStart': sessionStart,
      'sessionEnd': sessionEnd,
      'location': location,
      'sessionVenueAddressLine1': sessionVenueAddressLine1,
      'sessionVenueCity': sessionVenueCity,
      'sessionVenueState': sessionVenueState,
      'sessionVenueZipCode': sessionVenueZipCode,
      'positions': positions?.map((e) => e.toJson()).toList(),
      'opportunityStatus': opportunityStatus,
    };
  }
}

class Position {
  String? opportunityId;
  String? id;
  String? positionName;
  String? startDate;
  String? timeIn;
  String? timeOut;
  bool? overNightShift;
  String? updatedDate;
  int? positionOrder;
  Response? response;

  Position({
    this.opportunityId,
    this.id,
    this.positionName,
    this.startDate,
    this.timeIn,
    this.timeOut,
    this.overNightShift,
    this.updatedDate,
    this.positionOrder,
    this.response,
  });

  factory Position.fromJson(Map<String, dynamic> json) {
    return Position(
      opportunityId: json['opportunityId'],
      id: json['id'],
      positionName: json['positionName'],
      startDate: json['startDate'],
      timeIn: json['timeIn'],
      timeOut: json['timeOut'],
      overNightShift: json['overNightShift'],
      updatedDate: json['updatedDate'],
      positionOrder: json['positionOrder'] is String
          ? int.tryParse(json['positionOrder'])
          : json['positionOrder'],
      response: json['response'] != null
          ? Response.fromJson(json['response'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'opportunityId': opportunityId,
      'id': id,
      'positionName': positionName,
      'startDate': startDate,
      'timeIn': timeIn,
      'timeOut': timeOut,
      'overNightShift': overNightShift,
      'updatedDate': updatedDate,
      'positionOrder': positionOrder,
      'response': response?.toJson(),
    };
  }
}

class Response {
  bool? pending;
  bool? applied;
  bool? declined;

  Response({this.pending, this.applied, this.declined});

  factory Response.fromJson(Map<String, dynamic> json) {
    return Response(
      pending: json['pending'],
      applied: json['applied'],
      declined: json['declined'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pending': pending,
      'applied': applied,
      'declined': declined,
    };
  }
}
