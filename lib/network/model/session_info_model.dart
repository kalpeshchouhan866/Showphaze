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
  List<PositionInfoDataModel>? position;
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
    sId = json['_id'];
    if (json['position'] != null) {
      position = <PositionInfoDataModel>[];
      json['position'].forEach((v) {
        position!.add(new PositionInfoDataModel.fromJson(v));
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
