import 'package:showphaze/network/model/new_request_details_position_list.dart';
import 'package:showphaze/network/model/position_info_data_model.dart';

class SessionInfoModel {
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

  List<PositionsDetails>? positionDataUniqe;

  List<SessionPosition>? position;
  List<PositionsDetails>? positionData;
  String? createdAt;
  String? updatedAt;
  int? iV;

  SessionInfoModel(
      {this.eventId,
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
      this.position,
      this.createdAt,
      this.poNumber,
      this.updatedAt,
      this.positionData,
      this.positionDataUniqe,
      this.shiftCount,
      this.iV});

  factory SessionInfoModel.fromJson(Map<String, dynamic> json) {
    return SessionInfoModel(
      eventId: json['eventId'] ?? '',
      sessionName: json['sessionName'] ?? '',
      sessionStart: json['sessionStart'] ?? '',
      sessionEnd: json['sessionEnd'] ?? '',
      sessionContactPoint: json['sessionContactPoint'] ?? '',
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
      sId: json['_id'] ?? '',
      positionDataUniqe: (json['position'] != null)
          ? List<PositionsDetails>.from(
              json['position'].map((v) => PositionsDetails.fromJson(v)))
          : [],
      position: (json['position'] != null)
          ? List<SessionPosition>.from(
              json['position'].map((v) => SessionPosition.fromJson(v)))
          : [],
      positionData: (json['positions'] != null)
          ? List<PositionsDetails>.from(
              json['positions'].map((v) => PositionsDetails.fromJson(v)))
          : [],
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      iV: json['__v'] ?? 0,
    );
  }

  Map<String, dynamic> toJsonForCalculation() {
    return {
      'eventId': eventId,
      'sessionName': sessionName,
      'sessionStart': sessionStart,
      'sessionEnd': sessionEnd,
      // 'sessionContactPoint': sessionContactPoint,
      // 'mobile': mobile,
      // 'meetingLocation': meetingLocation,
      // "venue": venue,
      // "venueAddressLine1": venueAddressLine1,
      // "venueAddressLine2": venueAddressLine2,
      // "venueCity": venueCity,
      // "poNumber": poNumber,
      // "venueState": venueState,
      // "venueZipCode": venueZipCode,
      // "sameLocAsEvent": sameLocAsEvent,
      // 'isDeleted': isDeleted,
      'positionCount': positionsCount,
      'shiftCount': shiftCount,
      '_id': sId,
      // 'createdAt': createdAt,
      // 'updatedAt': updatedAt,
      // '__v': iV,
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
      '_id': sId,
      'positionDataUniqe': positionDataUniqe!.map((v) => v.toJson()).toList(),
      'position': position!.map((v) => v.toJson()).toList(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': iV,
      'shiftCount': shiftCount,
    };
  }
}

class SessionPosition {
  String positionId;
  List<PositionInfoDataModel> positionData;
  String sId;
  String createdAt;
  String updatedAt;

  SessionPosition({
    required this.positionId,
    required this.positionData,
    required this.sId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SessionPosition.fromJson(Map<String, dynamic> json) {
    return SessionPosition(
      positionId: json['positionId'] ?? '',
      positionData: (json['positionData'] != null)
          ? List<PositionInfoDataModel>.from(json['positionData']
              .map((v) => PositionInfoDataModel.fromJson(v)))
          : [],
      sId: json['_id'] ?? '',
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'positionId': positionId,
      'positionData': positionData.map((v) => v.toJson()).toList(),
      '_id': sId,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
