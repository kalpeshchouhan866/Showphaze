import 'dart:convert';

PositionNotesResponse positionNotesResponseFromJson(String str) =>
    PositionNotesResponse.fromJson(json.decode(str));

String positionNotesResponseToJson(PositionNotesResponse data) =>
    json.encode(data.toJson());

class PositionNotesResponse {
  final List<PositionNote>? positions;
  final bool? success;
  final int? status;

  PositionNotesResponse({
    this.positions,
    this.success,
    this.status,
  });

  factory PositionNotesResponse.fromJson(Map<String, dynamic> json) =>
      PositionNotesResponse(
        positions: json["positions"] == null
            ? []
            : List<PositionNote>.from(
                json["positions"]!.map((x) => PositionNote.fromJson(x))),
        success: json["success"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "positions": positions == null
            ? []
            : List<dynamic>.from(positions!.map((x) => x.toJson())),
        "success": success,
        "status": status,
      };
}

class PositionNote {
  final String? eventId;
  final String? noteId;
  final String? id;
  final String? sessionId;
  final String? positionName;
  final String? startDate;
  final int? unreadMsgCount;
  final int? unreadAssignMsgCount;
  final String? lastActivityAt;

  PositionNote({
    this.eventId,
    this.noteId,
    this.id,
    this.sessionId,
    this.positionName,
    this.startDate,
    this.unreadMsgCount,
    this.unreadAssignMsgCount,
    this.lastActivityAt,
  });

  factory PositionNote.fromJson(Map<String, dynamic> json) => PositionNote(
        eventId: json["eventId"],
        noteId: json["noteId"],
        id: json["Id"],
        sessionId: json["sessionId"],
        positionName: json["positionName"],
        startDate: json["startDate"],
        unreadMsgCount: json["unreadMsgCount"],
        unreadAssignMsgCount: json["unreadAssignMsgCount"],
        lastActivityAt: json["lastActivityAt"],
      );

  Map<String, dynamic> toJson() => {
        "eventId": eventId,
        "noteId": noteId,
        "Id": id,
        "sessionId": sessionId,
        "positionName": positionName,
        "startDate": startDate,
        "unreadMsgCount": unreadMsgCount,
        "unreadAssignMsgCount": unreadAssignMsgCount,
        "lastActivityAt": lastActivityAt,
      };
}
