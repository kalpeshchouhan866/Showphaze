import 'package:showphaze/network/model/new_request_details_position_list.dart';

class RequestApprovedPositionData {
  List<PositionsDetails>? positions;
  int? totalPositionsCount;
  String? eventTimezone;
  String? sId;

  RequestApprovedPositionData(
      {this.positions, this.totalPositionsCount, this.eventTimezone, this.sId});

  // Factory constructor to create an instance from JSON
  factory RequestApprovedPositionData.fromJson(Map<String, dynamic> json) {
    return RequestApprovedPositionData(
      positions: json['position'] != null
          ? (json['position'] as List)
              .map((v) => PositionsDetails.fromJson(v))
              .toList()
          : null,
      eventTimezone: json['eventTimezone'],
      sId: json['_id'],
      totalPositionsCount: json['totalPositionsCount'],
    );
  }

  // Converts an instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'positions': positions?.map((v) => v.toJson()).toList(),
      'eventTimezone': eventTimezone,
      '_id': sId,
      'totalPositionsCount': totalPositionsCount,
    };
  }
}
