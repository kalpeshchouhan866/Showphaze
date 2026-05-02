// To parse this JSON data, do
//
//     final updatePosition = updatePositionFromJson(jsonString);

import 'dart:convert';

UpdatePosition updatePositionFromJson(String str) =>
    UpdatePosition.fromJson(json.decode(str));

String updatePositionToJson(UpdatePosition data) => json.encode(data.toJson());

class UpdatePosition {
  final String? id;
  final String? positionName;
  final String? positionDescription;
  final String? positionBrief;
  final List<String>? equipmentRequired;
  final List<String>? tag;
  final num? defaultRate;
  final num? contractorRate;
  final num? contractorCount;
  final bool? isActive;
  final bool? isDeleted;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? v;
  final bool? isTeamLead;
  final List<String>? contractorId;
  final List<dynamic>? eventIds;
  final DateTime? lastAssignedOn;

  UpdatePosition({
    this.id,
    this.positionName,
    this.positionDescription,
    this.positionBrief,
    this.equipmentRequired,
    this.tag,
    this.defaultRate,
    this.contractorRate,
    this.contractorCount,
    this.isActive,
    this.isDeleted,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.isTeamLead,
    this.contractorId,
    this.eventIds,
    this.lastAssignedOn,
  });

  factory UpdatePosition.fromJson(Map<String, dynamic> json) => UpdatePosition(
        id: json["_id"],
        positionName: json["positionName"],
        positionDescription: json["positionDescription"],
        positionBrief: json["positionBrief"],
        equipmentRequired: json["equipmentRequired"] == null
            ? []
            : List<String>.from(json["equipmentRequired"]!.map((x) => x)),
        tag: json["tag"] == null
            ? []
            : List<String>.from(json["tag"]!.map((x) => x)),
        defaultRate: json["defaultRate"],
        contractorRate: json["contractorRate"],
        contractorCount: json["contractorCount"],
        isActive: json["isActive"],
        isDeleted: json["isDeleted"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
        isTeamLead: json["isTeamLead"],
        contractorId: json["contractorId"] == null
            ? []
            : List<String>.from(json["contractorId"]!.map((x) => x)),
        eventIds: json["eventIds"] == null
            ? []
            : List<dynamic>.from(json["eventIds"]!.map((x) => x)),
        lastAssignedOn: json["lastAssignedOn"] == null
            ? null
            : DateTime.parse(json["lastAssignedOn"]),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "positionName": positionName,
        "positionDescription": positionDescription,
        "positionBrief": positionBrief,
        "equipmentRequired": equipmentRequired == null
            ? []
            : List<dynamic>.from(equipmentRequired!.map((x) => x)),
        "tag": tag == null ? [] : List<dynamic>.from(tag!.map((x) => x)),
        "defaultRate": defaultRate,
        "contractorRate": contractorRate,
        "contractorCount": contractorCount,
        "isActive": isActive,
        "isDeleted": isDeleted,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
        "isTeamLead": isTeamLead,
        "contractorId": contractorId == null
            ? []
            : List<dynamic>.from(contractorId!.map((x) => x)),
        "eventIds":
            eventIds == null ? [] : List<dynamic>.from(eventIds!.map((x) => x)),
        "lastAssignedOn": lastAssignedOn?.toIso8601String(),
      };
}
