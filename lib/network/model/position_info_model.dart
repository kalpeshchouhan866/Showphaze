import 'package:showphaze/network/model/position_info_data_model.dart';

class PositionsInfoModel {
  String? message;
  Session? session;

  PositionsInfoModel({this.message, this.session});

  PositionsInfoModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    session =
        json['Session'] != null ? Session.fromJson(json['Session']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (session != null) {
      data['Session'] = session!.toJson();
    }
    return data;
  }
}

class Session {
  String? sId;
  String? eventId;
  String? sessionName;
  String? sessionStart;
  String? sessionEnd;
  String? sessionContactPoint;
  String? mobile;
  String? meetingLocation;
  bool? isDeleted;
  List<Position>? position;
  String? createdAt;
  String? updatedAt;
  int? iV;

  Session(
      {this.sId,
      this.eventId,
      this.sessionName,
      this.sessionStart,
      this.sessionEnd,
      this.sessionContactPoint,
      this.mobile,
      this.meetingLocation,
      this.isDeleted,
      this.position,
      this.createdAt,
      this.updatedAt,
      this.iV});

  Session.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    eventId = json['eventId'];
    sessionName = json['sessionName'];
    sessionStart = json['sessionStart'];
    sessionEnd = json['sessionEnd'];
    sessionContactPoint = json['sessionContactPoint'];
    mobile = json['mobile'];
    meetingLocation = json['meetingLocation'];
    isDeleted = json['isDeleted'];
    if (json['position'] != null) {
      position = <Position>[];
      json['position'].forEach((v) {
        position!.add(Position.fromJson(v));
      });
    }
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['eventId'] = eventId;
    data['sessionName'] = sessionName;
    data['sessionStart'] = sessionStart;
    data['sessionEnd'] = sessionEnd;
    data['sessionContactPoint'] = sessionContactPoint;
    data['mobile'] = mobile;
    data['meetingLocation'] = meetingLocation;
    data['isDeleted'] = isDeleted;
    if (position != null) {
      data['position'] = position!.map((v) => v.toJson()).toList();
    }
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }
}

class Position {
  String? positionId;
  List<PositionInfoDataModel>? positionData;
  String? sId;
  String? createdAt;
  String? updatedAt;

  Position(
      {this.positionId,
      this.positionData,
      this.sId,
      this.createdAt,
      this.updatedAt});

  Position.fromJson(Map<String, dynamic> json) {
    positionId = json['positionId'];
    if (json['positionData'] != null) {
      positionData = <PositionInfoDataModel>[];
      json['positionData'].forEach((v) {
        positionData!.add(PositionInfoDataModel.fromJson(v));
      });
    }
    sId = json['_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['positionId'] = positionId;
    if (positionData != null) {
      data['positionData'] = positionData!.map((v) => v.toJson()).toList();
    }
    data['_id'] = sId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}
