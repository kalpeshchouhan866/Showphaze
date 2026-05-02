class AdminDownloadSigninSheetModel {
  final String? id;
  final String? eventId;
  final String? eventName;
  final String? eventTimezone;
  final String? sessionName;
  final String? sessionStart;
  final String? sessionEnd;
  final String? sessionContactPoint;
  final String? mobile;
  final dynamic meetingLocation;
  final bool? isDeleted;
  final String? venue;
  final String? venueAddressLine1;
  final String? venueAddressLine2;
  final String? venueCity;
  final String? venueState;
  final String? venueZipCode;
  final bool? sameLocAsEvent;
  final Location? location;
  final String? poNumber;
  final List<Coordinator>? coordinators;
  final List<Position>? positions;

  AdminDownloadSigninSheetModel({
    this.id,
    this.eventId,
    this.eventName,
    this.eventTimezone,
    this.sessionName,
    this.sessionStart,
    this.sessionEnd,
    this.sessionContactPoint,
    this.mobile,
    this.meetingLocation,
    this.isDeleted,
    this.venue,
    this.venueAddressLine1,
    this.venueAddressLine2,
    this.venueCity,
    this.venueState,
    this.venueZipCode,
    this.sameLocAsEvent,
    this.location,
    this.poNumber,
    this.coordinators,
    this.positions,
  });

  factory AdminDownloadSigninSheetModel.fromJson(Map<String, dynamic> json) {
    return AdminDownloadSigninSheetModel(
      id: json['_id'] as String?,
      eventId: json['eventId'] as String?,
      eventName: json['eventName'] as String?,
      eventTimezone: json['eventTimezone'] as String?,
      sessionName: json['sessionName'] as String?,
      sessionStart: json['sessionStart'] as String?,
      sessionEnd: json['sessionEnd'] as String?,
      sessionContactPoint: json['sessionContactPoint'] as String?,
      mobile: json['mobile'] as String?,
      meetingLocation: json['meetingLocation'],
      isDeleted: json['isDeleted'] as bool?,
      venue: json['venue'] as String?,
      venueAddressLine1: json['venueAddressLine1'] as String?,
      venueAddressLine2: json['venueAddressLine2'] as String?,
      venueCity: json['venueCity'] as String?,
      venueState: json['venueState'] as String?,
      venueZipCode: json['venueZipCode'] as String?,
      sameLocAsEvent: json['sameLocAsEvent'] as bool?,
      location: json['location'] == null
          ? null
          : Location.fromJson(json['location'] as Map<String, dynamic>),
      poNumber: json['poNumber'] as String?,
      coordinators: (json['coordinators'] as List<dynamic>?)
          ?.map((e) => Coordinator.fromJson(e as Map<String, dynamic>))
          .toList(),
      positions: (json['positions'] as List<dynamic>?)
          ?.map((e) => Position.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'eventId': eventId,
      'eventName': eventName,
      'eventTimezone': eventTimezone,
      'sessionName': sessionName,
      'sessionStart': sessionStart,
      'sessionEnd': sessionEnd,
      'sessionContactPoint': sessionContactPoint,
      'mobile': mobile,
      'meetingLocation': meetingLocation,
      'isDeleted': isDeleted,
      'venue': venue,
      'venueAddressLine1': venueAddressLine1,
      'venueAddressLine2': venueAddressLine2,
      'venueCity': venueCity,
      'venueState': venueState,
      'venueZipCode': venueZipCode,
      'sameLocAsEvent': sameLocAsEvent,
      'location': location?.toJson(),
      'poNumber': poNumber,
      'coordinators': coordinators?.map((e) => e.toJson()).toList(),
      'positions': positions?.map((e) => e.toJson()).toList(),
    };
  }
}

// Nested models

class Coordinator {
  final String? name;
  final String? mobile;

  Coordinator({this.name, this.mobile});

  factory Coordinator.fromJson(Map<String, dynamic> json) {
    return Coordinator(
      name: json['name'] as String?,
      mobile: json['mobile'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'mobile': mobile,
    };
  }
}

class Location {
  final String? latitude;
  final String? longitude;

  Location({this.latitude, this.longitude});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      latitude: json['latitude'] as String?,
      longitude: json['longitude'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class Position {
  final String? positionId;
  final String? positionName;
  final String? startDate;
  final String? timeIn; // can be ISO string or "TBD"
  final String? timeOut; // can be ISO string or "TBD"
  final String? tactualStart; // actual start time (can be null)
  final String? actualEnd; // actual end time (can be null)
  final num? numberOfHours;
  final String? contractorName;
  final String? email;
  final String? mobile;
  final String? preferredName;

  Position({
    this.positionId,
    this.positionName,
    this.startDate,
    this.timeIn,
    this.timeOut,
    this.tactualStart,
    this.actualEnd,
    this.numberOfHours,
    this.contractorName,
    this.email,
    this.mobile,
    this.preferredName,
  });

  factory Position.fromJson(Map<String, dynamic> json) {
    return Position(
      positionId: json['positionId'] as String?,
      positionName: json['positionName'] as String?,
      startDate: json['startDate'] as String?,
      timeIn: json['timeIn'] as String?,
      timeOut: json['timeOut'] as String?,
      tactualStart: json['tactualStart'] as String?,
      actualEnd: json['actualEnd'] as String?,
      numberOfHours: json['numberOfHours'] as num?,
      contractorName: json['contractorName'] as String?,
      email: json['email'] as String?,
      mobile: json['mobile'] as String?,
      preferredName: json['preferredName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'positionId': positionId,
      'positionName': positionName,
      'startDate': startDate,
      'timeIn': timeIn,
      'timeOut': timeOut,
      'tactualStart': tactualStart,
      'actualEnd': actualEnd,
      'numberOfHours': numberOfHours,
      'contractorName': contractorName,
      'email': email,
      'mobile': mobile,
      'preferredName': preferredName,
    };
  }
}
