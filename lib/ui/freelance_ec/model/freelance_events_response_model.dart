// import 'package:showphaze/network/model/freelance_event_model.dart';

import 'freelance_event_model.dart';

/// Response model specifically for Freelance Approved Events API
/// API: /api/v5/getAllApprovedEventsOfFreelance
class FreelanceEventsResponse {
  int? status;
  String? message;
  bool? success;
  List<FreelanceEventModel>? data; // Direct array of freelance events
  int? currentPage;
  int? totalPages;
  int? totalEvents;

  FreelanceEventsResponse({
    this.status,
    this.message,
    this.success,
    this.data,
    this.currentPage,
    this.totalPages,
    this.totalEvents,
  });

  FreelanceEventsResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    success = json['success'];
    
    // Parse data array directly
    if (json['data'] != null && json['data'] is List) {
      data = <FreelanceEventModel>[];
      json['data'].forEach((v) {
        data!.add(FreelanceEventModel.fromJson(v));
      });
    } else {
      data = [];
    }
    
    currentPage = json['currentPage'];
    totalPages = json['totalPages'];
    totalEvents = json['totalEvents'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> jsonData = <String, dynamic>{};
    jsonData['status'] = status;
    jsonData['message'] = message;
    jsonData['success'] = success;
    if (data != null) {
      jsonData['data'] = data!.map((v) => v.toJson()).toList();
    }
    jsonData['currentPage'] = currentPage;
    jsonData['totalPages'] = totalPages;
    jsonData['totalEvents'] = totalEvents;
    return jsonData;
  }
}