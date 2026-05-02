import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/position_info_data_model.dart';

class SessionPositionsNewModel {
  String? eventId;
  String? sessionName;
  String? sessionStart;
  String? sessionEnd;
  String? sessionContactPoint;
  String? mobile;
  String? meetingLocation;
  bool? isDeleted;
  String? sId;
  bool? sameLocAsEvent;
  String? venue;
  String? venueAddressLine1;
  String? venueAddressLine2;
  String? venueCity;
  String? venueState;
  String? venueZipCode;
  String? poNumber;
  int? positionsCount;
  int? shiftCount;
  int? shiftCountWithoutBackup;
  int? totalPositionsCountWithoutBackup;
  List<PositionsDetails>? positions;

  List<PositionsDetails>? positionDataUniqe;
  String? createdAt;
  String? updatedAt;
  int? iV;
  String? eventName; // NEW FIELD
  String? eventTimezone; // NEW FIELD

  bool? hasActivePositions;

  SessionPositionsNewModel({
    this.eventId,
    this.sessionName,
    this.sessionStart,
    this.sessionEnd,
    this.sessionContactPoint,
    this.mobile,
    this.meetingLocation,
    this.venue,
    this.venueAddressLine1,
    this.venueAddressLine2,
    this.venueCity,
    this.venueState,
    this.venueZipCode,
    this.sameLocAsEvent,
    this.isDeleted,
    this.sId,
    this.positionsCount,
    this.shiftCount,
    this.shiftCountWithoutBackup,
    this.totalPositionsCountWithoutBackup,
    this.createdAt,
    this.poNumber,
    this.updatedAt,
    this.positionDataUniqe,
    this.iV,
    this.eventName, // NEW FIELD
    this.eventTimezone, // NEW FIELD
    this.positions,
    this.hasActivePositions,
  });

  factory SessionPositionsNewModel.fromJson(Map<String, dynamic> json) {
    List<PositionsDetails> positionDataUniqe = [];

    // First try to get positions from 'position' field
    if (json['position'] != null) {
      var positionData = json['position'];

      // Handle different data structures that might be returned by the API
      if (positionData is List) {
        // Case 1: position is a list of items
        for (var item in positionData) {
          if (item is List) {
            // Handle nested list
            for (var position in item) {
              if (position != null) {
                try {
                  Map<String, dynamic> positionMap =
                      Map<String, dynamic>.from(position);
                  positionDataUniqe.add(PositionsDetails.fromJson(positionMap));
                } catch (e) {}
              }
            }
          } else if (item != null) {
            // Handle direct position object
            try {
              Map<String, dynamic> positionMap =
                  Map<String, dynamic>.from(item);
              positionDataUniqe.add(PositionsDetails.fromJson(positionMap));
            } catch (e) {}
          }
        }
      } else if (positionData is Map) {
        // Case 2: position is a map with position items
        positionData.forEach((key, value) {
          if (value is List) {
            for (var position in value) {
              if (position != null) {
                try {
                  Map<String, dynamic> positionMap =
                      Map<String, dynamic>.from(position);
                  positionDataUniqe.add(PositionsDetails.fromJson(positionMap));
                } catch (e) {}
              }
            }
          } else if (value != null) {
            try {
              Map<String, dynamic> positionMap =
                  Map<String, dynamic>.from(value);
              positionDataUniqe.add(PositionsDetails.fromJson(positionMap));
            } catch (e) {}
          }
        });
      }
    }

    // Then check for positionDataUniqe directly in the JSON if we haven't found positions yet
    if (json['positionDataUniqe'] != null && positionDataUniqe.isEmpty) {
      var positions = json['positionDataUniqe'];
      if (positions is List) {
        try {
          final parsedPositions =
              positions.map((item) => PositionsDetails.fromJson(item)).toList();
          positionDataUniqe.addAll(parsedPositions);
        } catch (e) {}
      }
    }

    return SessionPositionsNewModel(
      eventId: json['eventId'] ?? '',
      sessionName: json['sessionName'] ?? '',
      sessionStart: json['sessionStart'] ?? '',
      sessionEnd: json['sessionEnd'] ?? '',
      sessionContactPoint: json['sessionContactPoint'] ?? '',
      positions: json['positions'] != null
          ? (json['positions'] as List)
              .map((v) => PositionsDetails.fromJson(v))
              .toList()
          : null,
      mobile: json['mobile'] ?? '',
      venue: json["venue"],
      poNumber: json["poNumber"],
      meetingLocation: json['meetingLocation'] ?? '',
      venueAddressLine1: json["venueAddressLine1"],
      venueAddressLine2: json["venueAddressLine2"],
      venueCity: json["venueCity"],
      venueState: json["venueState"],
      venueZipCode: json["venueZipCode"],
      sameLocAsEvent: json["sameLocAsEvent"],
      isDeleted: json['isDeleted'] ?? false,
      positionsCount: json['positionCount'] ?? 0,
      shiftCount: json['shiftCount'] ?? 0,
      shiftCountWithoutBackup: json['shiftCountWithoutBackup'] ?? 0,
      totalPositionsCountWithoutBackup:
          json["totalPositionsCountWithoutBackup"] ?? 0,
      sId: json['_id'] ?? '',
      positionDataUniqe: positionDataUniqe,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      iV: json['__v'] ?? 0,
      eventName: json['eventName'] ?? '', // NEW FIELD
      eventTimezone: json['eventTimezone'] ?? '', // NEW FIELD

      hasActivePositions: json['hasActivePositions'] ?? false,
    );
  }

  Map<String, dynamic> toJsonForCalculation() {
    return {
      'eventId': eventId,
      'sessionName': sessionName,
      'sessionStart': sessionStart,
      'sessionEnd': sessionEnd,
      '_id': sId,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'eventId': eventId,
      'sessionName': sessionName,
      'sessionStart': sessionStart,
      'sessionEnd': sessionEnd,
      'sessionContactPoint': sessionContactPoint,
      'mobile': mobile,
      'meetingLocation': meetingLocation,
      'positions': positions?.map((v) => v.toJson()).toList(),
      "venue": venue,
      "venueAddressLine1": venueAddressLine1,
      "venueAddressLine2": venueAddressLine2,
      "venueCity": venueCity,
      "poNumber": poNumber,
      "venueState": venueState,
      "venueZipCode": venueZipCode,
      "sameLocAsEvent": sameLocAsEvent,
      'isDeleted': isDeleted,
      'positionCount': positionsCount,
      'shiftCount': shiftCount,
      'shiftCountWithoutBackup': shiftCountWithoutBackup,
      'totalPositionsCountWithoutBackup': totalPositionsCountWithoutBackup,
      '_id': sId,
      'positionDataUniqe': positionDataUniqe!.map((v) => v.toJson()).toList(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': iV,
      'eventName': eventName, // NEW FIELD
      'eventTimezone': eventTimezone, // NEW FIELD

      'hasActivePositions': hasActivePositions,
    };
  }
}
