// To parse this JSON data, do
//
//     final notes = notesFromJson(jsonString);

import 'dart:convert';

import 'package:showphaze/network/model/reimbursement_amount_model.dart';

NotesModal notesFromJson(String str) => NotesModal.fromJson(json.decode(str));

String notesToJson(NotesModal data) => json.encode(data.toJson());

class NotesModal {
  final int? status;
  final bool? success;
  final List<Notes>? data;
  final Meta? meta;

  NotesModal({
    this.status,
    this.success,
    this.data,
    this.meta,
  });

  factory NotesModal.fromJson(Map<String, dynamic> json) => NotesModal(
        status: json["status"],
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<Notes>.from(json["data"]!.map((x) => Notes.fromJson(x))),
        meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "success": success,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "meta": meta?.toJson(),
      };
}

class Notes {
  final String? eventId;
  final String? eventTimezone;
  final String? chatId;
  final dynamic positionIds;
  final String? eventName;
  final bool? approved;
  final bool? isEstimateGenerated;
  int? unreadMsgCount;
  String? userId;
  int? newAssigneeNoteCount;
  final String? lastActivityAt;

  Notes({
    this.eventId,
    this.eventTimezone,
    this.chatId,
    this.positionIds,
    this.eventName,
    this.approved,
    this.isEstimateGenerated,
    this.unreadMsgCount,
    this.newAssigneeNoteCount,
    this.lastActivityAt,
    this.userId,
  });

  factory Notes.fromJson(Map<String, dynamic> json) => Notes(
        eventId: json["eventId"],
        eventTimezone: json["eventTimezone"],
        chatId: json["chatId"],
        userId: json["userId"],
        positionIds: json["positionIds"] == null
            ? null
            : json['positionIds'] is List
                ? (json['positionIds'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList()
                : PositionIds.fromJson(json["positionIds"]),
        eventName: json["eventName"],
        approved: json["approved"],
        isEstimateGenerated: json["isEstimateGenerated"],
        unreadMsgCount: json["unreadMsgCount"],
        newAssigneeNoteCount: json["newAssigneeNoteCount"] ?? 0,
        lastActivityAt:
            json["lastActivityAt"],
      );

  Map<String, dynamic> toJson() => {
        "eventId": eventId,
        "eventTimezone": eventTimezone,
        "chatId": chatId,
        "userId": userId,
        "positionIds": positionIds,
        "eventName": eventName,
        "approved": approved,
        "isEstimateGenerated": isEstimateGenerated,
        "unreadMsgCount": unreadMsgCount,
        "newAssigneeNoteCount": newAssigneeNoteCount,
        "lastActivityAt": lastActivityAt,
      };
}

class PositionIds {
  final String? eventName;
  final String? eventVenue;
  final String? eventVenueAddressLine1;
  final String? eventVenueAddressLine2;
  final String? eventVenueCity;
  final String? eventVenueState;
  final String? eventVenueZipCode;
  final String? eventTimeZone;
  final EventLocation? eventLocation;
  final String? clientName;
  final List<String>? coordinators;
  final List<Position>? positions;

  PositionIds({
    this.eventName,
    this.eventVenue,
    this.eventVenueAddressLine1,
    this.eventVenueAddressLine2,
    this.eventVenueCity,
    this.eventVenueState,
    this.eventVenueZipCode,
    this.eventTimeZone,
    this.eventLocation,
    this.clientName,
    this.coordinators,
    this.positions,
  });

  factory PositionIds.fromJson(Map<String, dynamic> json) => PositionIds(
        eventName: json["eventName"],
        eventVenue: json["eventVenue"],
        eventVenueAddressLine1: json["eventVenueAddressLine1"],
        eventVenueAddressLine2: json["eventVenueAddressLine2"],
        eventVenueCity: json["eventVenueCity"],
        eventVenueState: json["eventVenueState"],
        eventVenueZipCode: json["eventVenueZipCode"],
        eventTimeZone: json["eventTimeZone"],
        eventLocation: json["eventLocation"] == null
            ? null
            : EventLocation.fromJson(json["eventLocation"]),
        clientName: json["clientName"],
        coordinators: json["coordinators"] == null
            ? []
            : List<String>.from(json["coordinators"]!.map((x) => x)),
        positions: json["positions"] == null
            ? []
            : List<Position>.from(
                json["positions"]!.map((x) => Position.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "eventName": eventName,
        "eventVenue": eventVenue,
        "eventVenueAddressLine1": eventVenueAddressLine1,
        "eventVenueAddressLine2": eventVenueAddressLine2,
        "eventVenueCity": eventVenueCity,
        "eventVenueState": eventVenueState,
        "eventVenueZipCode": eventVenueZipCode,
        "eventTimeZone": eventTimeZone,
        "eventLocation": eventLocation?.toJson(),
        "clientName": clientName,
        "coordinators": coordinators == null
            ? []
            : List<dynamic>.from(coordinators!.map((x) => x)),
        "positions": positions == null
            ? []
            : List<dynamic>.from(positions!.map((x) => x.toJson())),
      };
}

class EventLocation {
  final String? latitude;
  final String? longitude;

  EventLocation({
    this.latitude,
    this.longitude,
  });

  factory EventLocation.fromJson(Map<String, dynamic> json) => EventLocation(
        latitude: json["latitude"],
        longitude: json["longitude"],
      );

  Map<String, dynamic> toJson() => {
        "latitude": latitude,
        "longitude": longitude,
      };
}

class Position {
  final String? id;
  final String? positionId;
  final String? positionName;
  final String? date;
  final String? timeIn;
  final String? timeOut;
  final String? complexity;
  final String? attire;
  final bool? isGeneratedSow;
  final bool? isGeneratedPo;
  final int? numberOfHours;
  final List<Reimbursement>? reimbursement;
  final String? sessionId;
  final String? sessionName;
  final String? sessionVenueAddressLine1;
  final String? sessionVenueAddressLine2;
  final String? sessionVenueCity;
  final String? sessionVenueState;
  final String? sessionVenueZipCode;
  final dynamic sessionLocation;
  final DateTime? actualStart;
  final DateTime? actualEnd;
  final dynamic firstBreak;
  final dynamic secondBreak;
  final dynamic afterFirstBreakIn;
  final dynamic afterSecondBreakIn;

  Position({
    this.id,
    this.positionId,
    this.positionName,
    this.date,
    this.timeIn,
    this.timeOut,
    this.complexity,
    this.attire,
    this.isGeneratedSow,
    this.isGeneratedPo,
    this.numberOfHours,
    this.reimbursement,
    this.sessionId,
    this.sessionName,
    this.sessionVenueAddressLine1,
    this.sessionVenueAddressLine2,
    this.sessionVenueCity,
    this.sessionVenueState,
    this.sessionVenueZipCode,
    this.sessionLocation,
    this.actualStart,
    this.actualEnd,
    this.firstBreak,
    this.secondBreak,
    this.afterFirstBreakIn,
    this.afterSecondBreakIn,
  });

  factory Position.fromJson(Map<String, dynamic> json) => Position(
        id: json["id"],
        positionId: json["positionId"],
        positionName: json["positionName"],
        date: json["date"],
        timeIn: json["timeIn"],
        timeOut: json["timeOut"],
        complexity: json["complexity"],
        attire: json["attire"],
        isGeneratedSow: json["isGeneratedSow"],
        isGeneratedPo: json["isGeneratedPo"],
        numberOfHours: json["numberOfHours"],
        reimbursement: json["reimbursement"] == null
            ? []
            : List<Reimbursement>.from(
                json["reimbursement"]!.map((x) => Reimbursement.fromJson(x))),
        sessionId: json["sessionId"],
        sessionName: json["sessionName"],
        sessionVenueAddressLine1: json["sessionVenueAddressLine1"],
        sessionVenueAddressLine2: json["sessionVenueAddressLine2"],
        sessionVenueCity: json["sessionVenueCity"],
        sessionVenueState: json["sessionVenueState"],
        sessionVenueZipCode: json["sessionVenueZipCode"],
        sessionLocation: (() {
          final loc = json["sessionLocation"];
          if (loc == null) return null;
          if (loc is String) return loc;
          if (loc is Map<String, dynamic> &&
              loc.containsKey("latitude") &&
              loc.containsKey("longitude")) {
            return SessionLocation.fromJson(loc);
          }
          return loc.toString();
        })(),
        actualStart: json["actualStart"] == null
            ? null
            : DateTime.parse(json["actualStart"]),
        actualEnd: json["actualEnd"] == null
            ? null
            : DateTime.parse(json["actualEnd"]),
        firstBreak: json["firstBreak"],
        secondBreak: json["secondBreak"],
        afterFirstBreakIn: json["afterFirstBreakIn"],
        afterSecondBreakIn: json["afterSecondBreakIn"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "positionId": positionId,
        "positionName": positionName,
        "date": date,
        "timeIn": timeIn,
        "timeOut": timeOut,
        "complexity": complexity,
        "attire": attire,
        "isGeneratedSow": isGeneratedSow,
        "isGeneratedPo": isGeneratedPo,
        "numberOfHours": numberOfHours,
        "reimbursement": reimbursement == null
            ? []
            : List<dynamic>.from(reimbursement!.map((x) => x.toJson())),
        "sessionId": sessionId,
        "sessionName": sessionName,
        "sessionVenueAddressLine1": sessionVenueAddressLine1,
        "sessionVenueAddressLine2": sessionVenueAddressLine2,
        "sessionVenueCity": sessionVenueCity,
        "sessionVenueState": sessionVenueState,
        "sessionVenueZipCode": sessionVenueZipCode,
        "sessionLocation": sessionLocation is SessionLocation
            ? (sessionLocation as SessionLocation).toJson()
            : sessionLocation,
        "actualStart": actualStart?.toIso8601String(),
        "actualEnd": actualEnd?.toIso8601String(),
        "firstBreak": firstBreak,
        "secondBreak": secondBreak,
        "afterFirstBreakIn": afterFirstBreakIn,
        "afterSecondBreakIn": afterSecondBreakIn,
      };
}

class SessionLocation {
  final double? latitude;
  final double? longitude;

  SessionLocation({this.latitude, this.longitude});

  factory SessionLocation.fromJson(Map<String, dynamic> json) =>
      SessionLocation(
        latitude: json["latitude"] is num
            ? (json["latitude"] as num).toDouble()
            : null,
        longitude: json["longitude"] is num
            ? (json["longitude"] as num).toDouble()
            : null,
      );

  Map<String, dynamic> toJson() => {
        "latitude": latitude,
        "longitude": longitude,
      };

  @override
  String toString() {
    if (latitude != null && longitude != null) {
      return "$latitude,$longitude";
    }
    return "";
  }
}

class Meta {
  final int? totalCount;
  final int? page;
  final int? limit;
  final int? totalPages;

  Meta({
    this.totalCount,
    this.page,
    this.limit,
    this.totalPages,
  });

  factory Meta.fromJson(Map<String, dynamic> json) => Meta(
        totalCount: json["totalCount"],
        page: json["page"],
        limit: json["limit"],
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
        "totalCount": totalCount,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
      };
}
