import 'package:showphaze/network/model/position_info_data_model.dart';

class PositionsInfoModel {
  String? message;
  Session? session;

  PositionsInfoModel({this.message, this.session});

  PositionsInfoModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    session =
    json['Session'] != null ? new Session.fromJson(json['Session']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.session != null) {
      data['Session'] = this.session!.toJson();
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
  String? sessionLocation;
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
        this.sessionLocation,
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
    sessionLocation = json['sessionLocation'];
    isDeleted = json['isDeleted'];
    if (json['position'] != null) {
      position = <Position>[];
      json['position'].forEach((v) {
        position!.add(new Position.fromJson(v));
      });
    }
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['eventId'] = this.eventId;
    data['sessionName'] = this.sessionName;
    data['sessionStart'] = this.sessionStart;
    data['sessionEnd'] = this.sessionEnd;
    data['sessionContactPoint'] = this.sessionContactPoint;
    data['mobile'] = this.mobile;
    data['sessionLocation'] = this.sessionLocation;
    data['isDeleted'] = this.isDeleted;
    if (this.position != null) {
      data['position'] = this.position!.map((v) => v.toJson()).toList();
    }
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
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


