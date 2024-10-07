import 'package:showphaze/network/model/position_info_data_model.dart';

class SessionInfoModel {
  String? eventId;
  String? sessionName;
  String? sessionStart;
  String? sessionEnd;
  String? sessionContactPoint;
  String? mobile;
  String? sessionLocation;
  bool? isDeleted;
  String? sId;
  int? positionsCount;
  List<SessionPosition>? position;
  List<PositionInfoDataModel>? positionData;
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
        this.sessionLocation,
        this.isDeleted,
        this.sId,
        this.positionsCount,
        this.position,
        this.createdAt,
        this.updatedAt,
        this.iV});

  SessionInfoModel.fromJson(Map<String, dynamic> json) {
    eventId = json['eventId'];
    sessionName = json['sessionName'];
    sessionStart = json['sessionStart'];
    sessionEnd = json['sessionEnd'];
    sessionContactPoint = json['sessionContactPoint'];
    mobile = json['mobile'];
    sessionLocation = json['sessionLocation'];
    isDeleted = json['isDeleted'];
    positionsCount = json['positionCount'];
    sId = json['_id'];
    if (json['position'] != null) {
      position = <SessionPosition>[];
      json['position'].forEach((v) {
        position!.add(new SessionPosition.fromJson(v));
      });
    }
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['eventId'] = eventId;
    data['sessionName'] = sessionName;
    data['sessionStart'] = sessionStart;
    data['sessionEnd'] = sessionEnd;
    data['sessionContactPoint'] = sessionContactPoint;
    data['mobile'] = mobile;
    data['sessionLocation'] = sessionLocation;
    data['isDeleted'] = isDeleted;
    data['positionCount'] = this.positionsCount;
    data['_id'] = sId;
    if (position != null) {
      data['position'] = position!.map((v) => v.toJson()).toList();
    }
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }
}
class SessionPosition {
  String? positionId;
  List<PositionInfoDataModel>? positionData;
  String? sId;
  String? createdAt;
  String? updatedAt;

  SessionPosition(
      {this.positionId,
        this.positionData,
        this.sId,
        this.createdAt,
        this.updatedAt});

  SessionPosition.fromJson(Map<String, dynamic> json) {
    positionId = json['positionId'];
    if (json['positionData'] != null) {
      positionData = <PositionInfoDataModel>[];
      json['positionData'].forEach((v) {
        positionData!.add(new PositionInfoDataModel.fromJson(v));
      });
    }
    sId = json['_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['positionId'] = this.positionId;
    if (this.positionData != null) {
      data['positionData'] = this.positionData!.map((v) => v.toJson()).toList();
    }
    data['_id'] = this.sId;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    return data;
  }
}