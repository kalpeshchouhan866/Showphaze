// To parse this JSON data, do
//
//     final airportModal = airportModalFromJson(jsonString);

import 'dart:convert';

AirportModal airportModalFromJson(String str) =>
    AirportModal.fromJson(json.decode(str));

String airportModalToJson(AirportModal data) => json.encode(data.toJson());

class AirportModal {
  String? message;
  List<Airport>? data;
  int? totalCount;
  int? currentPage;
  int? limit;
  int? totalPages;
  bool? success;
  int? status;

  AirportModal({
    this.message,
    this.data,
    this.totalCount,
    this.currentPage,
    this.limit,
    this.totalPages,
    this.success,
    this.status,
  });

  factory AirportModal.fromJson(Map<String, dynamic> json) => AirportModal(
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<Airport>.from(json["data"]!.map((x) => Airport.fromJson(x))),
        totalCount: json["totalCount"],
        currentPage: json["currentPage"],
        limit: json["limit"],
        totalPages: json["totalPages"],
        success: json["success"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "totalCount": totalCount,
        "currentPage": currentPage,
        "limit": limit,
        "totalPages": totalPages,
        "success": success,
        "status": status,
      };

  AirportModal copyWith({
    String? message,
    List<Airport>? data,
    int? totalCount,
    int? currentPage,
    int? limit,
    int? totalPages,
    bool? success,
    int? status,
  }) {
    return AirportModal(
      message: message ?? this.message,
      data: data ?? this.data,
      totalCount: totalCount ?? this.totalCount,
      currentPage: currentPage ?? this.currentPage,
      limit: limit ?? this.limit,
      totalPages: totalPages ?? this.totalPages,
      success: success ?? this.success,
      status: status ?? this.status,
    );
  }
}

class Airport {
  String? id;
  String? airportName;
  String? city;
  String? state;
  String? airportCode;
  AirportLocation? airportLocation;
  bool? isDeleted;
  bool? status;
  String? createdAt;
  String? updatedAt;
  int radius;

  Airport({
    this.id,
    this.airportName,
    this.city,
    this.state,
    this.airportCode,
    this.airportLocation,
    this.isDeleted,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.radius = 50, // Default radius value
  });

  factory Airport.fromJson(Map<String, dynamic> json) => Airport(
        id: json["_id"],
        airportName: json["airportName"],
        city: json["city"],
        state: json["state"],
        airportCode: json["airportCode"],
        airportLocation: json["airportLocation"] == null
            ? null
            : AirportLocation.fromJson(json["airportLocation"]),
        isDeleted: json["isDeleted"],
        status: json["status"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        radius: 50, // Default value from JSON parsing
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "airportName": airportName,
        "city": city,
        "state": state,
        "airportCode": airportCode,
        "airportLocation": airportLocation?.toJson(),
        "isDeleted": isDeleted,
        "status": status,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "radius": radius
      };

// Add to Airport class
  Airport copyWith({
    String? id,
    String? airportName,
    String? city,
    String? state,
    String? airportCode,
    AirportLocation? airportLocation,
    bool? isDeleted,
    bool? status,
    String? createdAt,
    String? updatedAt,
    int? radius, // Added radius parameter
  }) {
    return Airport(
      id: id ?? this.id,
      airportName: airportName ?? this.airportName,
      city: city ?? this.city,
      state: state ?? this.state,
      airportCode: airportCode ?? this.airportCode,
      airportLocation: airportLocation ?? this.airportLocation,
      isDeleted: isDeleted ?? this.isDeleted,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      radius: radius ?? this.radius, // Include radius in copy
    );
  }
}

class AirportLocation {
  Coordinates? coordinates;
  String? location;

  AirportLocation({
    this.coordinates,
    this.location,
  });

  factory AirportLocation.fromJson(Map<String, dynamic> json) =>
      AirportLocation(
        coordinates: json["coordinates"] == null
            ? null
            : Coordinates.fromJson(json["coordinates"]),
        location: json["location"],
      );

  Map<String, dynamic> toJson() => {
        "coordinates": coordinates?.toJson(),
        "location": location,
      };

  // Add to AirportLocation class
  AirportLocation copyWith({
    Coordinates? coordinates,
    String? location,
  }) {
    return AirportLocation(
      coordinates: coordinates ?? this.coordinates,
      location: location ?? this.location,
    );
  }
}

class Coordinates {
  String? latitude;
  String? longitude;

  Coordinates({
    this.latitude,
    this.longitude,
  });

  factory Coordinates.fromJson(Map<String, dynamic> json) => Coordinates(
        latitude: json["latitude"] ?? "",
        longitude: json["longitude"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "latitude": latitude,
        "longitude": longitude,
      };

// Add to Coordinates class
  Coordinates copyWith({
    String? latitude,
    String? longitude,
  }) {
    return Coordinates(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
