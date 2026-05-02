// To parse this JSON data, do
//
//     final configuredEstimates = configuredEstimatesFromJson(jsonString);

import 'dart:convert';

ConfiguredEstimatesModel configuredEstimatesFromJson(String str) =>
    ConfiguredEstimatesModel.fromJson(json.decode(str));

String configuredEstimatesToJson(ConfiguredEstimatesModel data) =>
    json.encode(data.toJson());

class ConfiguredEstimatesModel {
  String? message;
  ConfiguredEstimate? data;
  bool? success;
  int? status;

  ConfiguredEstimatesModel({
    this.message,
    this.data,
    this.success,
    this.status,
  });

  ConfiguredEstimatesModel copyWith({
    String? message,
    ConfiguredEstimate? data,
    bool? success,
    int? status,
  }) =>
      ConfiguredEstimatesModel(
        message: message ?? this.message,
        data: data ?? this.data,
        success: success ?? this.success,
        status: status ?? this.status,
      );

  factory ConfiguredEstimatesModel.fromJson(Map<String, dynamic> json) =>
      ConfiguredEstimatesModel(
        message: json["message"],
        data: json["data"] == null
            ? null
            : ConfiguredEstimate.fromJson(json["data"]),
        success: json["success"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
        "success": success,
        "status": status,
      };
}

class ConfiguredEstimate {
  String? id;
  String? eventName;
  String? eventStart;
  String? eventEnd;
  String? venue;
  String? venueAddressLine1;
  String? venueAddressLine2;
  String? venueCity;
  String? venueState;
  String? venueZipCode;
  String? eventTimezone;
  int? jobNumber;
  List<Configuration>? configurations;
  String? createdAt;
  String? updatedAt;
  num? grandTotalEstimate;

  ConfiguredEstimate({
    this.id,
    this.eventName,
    this.eventStart,
    this.eventEnd,
    this.venue,
    this.venueAddressLine1,
    this.venueAddressLine2,
    this.venueCity,
    this.venueState,
    this.venueZipCode,
    this.eventTimezone,
    this.jobNumber,
    this.configurations,
    this.createdAt,
    this.updatedAt,
    this.grandTotalEstimate,
  });

  ConfiguredEstimate copyWith({
    String? id,
    String? eventName,
    String? eventStart,
    String? eventEnd,
    String? venue,
    String? venueAddressLine1,
    String? venueAddressLine2,
    String? venueCity,
    String? venueState,
    String? venueZipCode,
    String? eventTimezone,
    int? jobNumber,
    List<Configuration>? configurations,
    String? createdAt,
    String? updatedAt,
    num? grandTotalEstimate,
  }) =>
      ConfiguredEstimate(
        id: id ?? this.id,
        eventName: eventName ?? this.eventName,
        eventStart: eventStart ?? this.eventStart,
        eventEnd: eventEnd ?? this.eventEnd,
        venue: venue ?? this.venue,
        venueAddressLine1: venueAddressLine1 ?? this.venueAddressLine1,
        venueAddressLine2: venueAddressLine2 ?? this.venueAddressLine2,
        venueCity: venueCity ?? this.venueCity,
        venueState: venueState ?? this.venueState,
        venueZipCode: venueZipCode ?? this.venueZipCode,
        eventTimezone: eventTimezone ?? this.eventTimezone,
        jobNumber: jobNumber ?? this.jobNumber,
        configurations: configurations ?? this.configurations,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        grandTotalEstimate: grandTotalEstimate ?? this.grandTotalEstimate,
      );

  factory ConfiguredEstimate.fromJson(Map<String, dynamic> json) =>
      ConfiguredEstimate(
        id: json["_id"],
        eventName: json["eventName"],
        eventStart: json["eventStart"],
        eventEnd: json["eventEnd"],
        venue: json["venue"],
        venueAddressLine1: json["venueAddressLine1"],
        venueAddressLine2: json["venueAddressLine2"],
        venueCity: json["venueCity"],
        venueState: json["venueState"],
        venueZipCode: json["venueZipCode"],
        eventTimezone: json["eventTimezone"],
        jobNumber: json["jobNumber"],
        configurations: json["configurations"] == null
            ? []
            : List<Configuration>.from(
                json["configurations"]!.map((x) => Configuration.fromJson(x))),
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"] == null ? null : (json["updatedAt"]),
        grandTotalEstimate: json["grandTotalEstimate"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "eventName": eventName,
        "eventStart": eventStart!,
        "eventEnd": eventEnd,
        "venue": venue,
        "venueAddressLine1": venueAddressLine1,
        "venueAddressLine2": venueAddressLine2,
        "venueCity": venueCity,
        "venueState": venueState,
        "venueZipCode": venueZipCode,
        "eventTimezone": eventTimezone,
        "jobNumber": jobNumber,
        "configurations": configurations == null
            ? []
            : List<dynamic>.from(configurations!.map((x) => x.toJson())),
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "grandTotalEstimate": grandTotalEstimate,
      };
}

class Configuration {
  String? id;
  String? PONumber;
  String? estimateName;
  String? estimateNumber;
  String? inVoiceNumber;

  List<String>? sessionId;
  bool? isEstimateSubmitted;
  bool? isEstimateApproved;
  bool? isEstimateRejected;
  bool? isEstimateRevised;
  bool? isDeleted;
  EstimateConfigured? estimateConfigured;
  ConfigSessionData? sessionData;
  EstimateConfigured? invoiceGeneratedBy;
  String? invoiceGeneratedOn;
  String? invoicePONumber;
  bool? isInvoiceGenerated;
  String? invoiceType;

  Configuration({
    this.id,
    this.PONumber,
    this.inVoiceNumber,
    this.estimateNumber,
    this.estimateName,
    this.sessionId,
    this.isEstimateSubmitted,
    this.isEstimateApproved,
    this.isEstimateRejected,
    this.isEstimateRevised,
    this.isDeleted,
    this.estimateConfigured,
    this.sessionData,
    this.invoiceGeneratedBy,
    this.invoiceGeneratedOn,
    this.isInvoiceGenerated,
    this.invoicePONumber,
    this.invoiceType,
  });

  Configuration copyWith({
    String? id,
    String? PONumber,
    String? estimateName,
    String? estimateNumber,
    String? inVoiceNumber,
    List<String>? sessionId,
    bool? isEstimateSubmitted,
    bool? isEstimateApproved,
    bool? isEstimateRejected,
    bool? isEstimateRevised,
    bool? isDeleted,
    EstimateConfigured? estimateConfigured,
    ConfigSessionData? sessionData,
    EstimateConfigured? invoiceGeneratedBy,
    String? invoiceGeneratedOn,
    bool? isInvoiceGenerated,
    String? invoiceType,
    String? invoicePONumber,
  }) =>
      Configuration(
        id: id ?? this.id,
        PONumber: PONumber ?? this.PONumber,
        estimateName: estimateName ?? this.estimateName,
        inVoiceNumber: inVoiceNumber ?? this.inVoiceNumber,
        estimateNumber: estimateNumber ?? this.estimateNumber,
        sessionId: sessionId ?? this.sessionId,
        isEstimateSubmitted: isEstimateSubmitted ?? this.isEstimateSubmitted,
        isEstimateApproved: isEstimateApproved ?? this.isEstimateApproved,
        isEstimateRejected: isEstimateRejected ?? this.isEstimateRejected,
        isEstimateRevised: isEstimateRevised ?? this.isEstimateRevised,
        isDeleted: isDeleted ?? this.isDeleted,
        estimateConfigured: estimateConfigured ?? this.estimateConfigured,
        sessionData: sessionData ?? this.sessionData,
        invoiceGeneratedBy: invoiceGeneratedBy ?? this.invoiceGeneratedBy,
        invoiceGeneratedOn: invoiceGeneratedOn ?? this.invoiceGeneratedOn,
        isInvoiceGenerated: isInvoiceGenerated ?? this.isInvoiceGenerated,
        invoiceType: invoiceType ?? this.invoiceType,
      );

  factory Configuration.fromJson(Map<String, dynamic> json) => Configuration(
        id: json["_id"],
        PONumber: json["PONumber"],
        invoicePONumber: json["invoicePONumber"],
        inVoiceNumber: json["inVoiceNumber"] ?? "",
        estimateName: json["estimateName"],
        estimateNumber: json["estimateNumber"] ?? "",
        sessionId: json["sessionId"] == null
            ? []
            : List<String>.from(json["sessionId"]!.map((x) => x)),
        isEstimateSubmitted: json["isEstimateSubmitted"],
        isEstimateApproved: json["isEstimateApproved"],
        isEstimateRejected: json["isEstimateRejected"],
        isEstimateRevised: json["isEstimateRevised"],
        isDeleted: json["isDeleted"],
        estimateConfigured: json["estimateConfigured"] == null
            ? null
            : EstimateConfigured.fromJson(json["estimateConfigured"]),
        sessionData: json["sessionData"] == null
            ? null
            : ConfigSessionData.fromJson(json["sessionData"]),
        invoiceGeneratedBy: json["invoiceGeneratedBy"] == null
            ? null
            : EstimateConfigured.fromJson(json["invoiceGeneratedBy"]),
        invoiceGeneratedOn: json["invoiceGeneratedOn"],
        isInvoiceGenerated: json["isInvoiceGenerated"],
        invoiceType: json["invoiceType"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "PONumber": PONumber,
        "invoicePONumber": invoicePONumber,
        "inVoiceNumber": inVoiceNumber,
        "estimateNumber": estimateNumber,
        "estimateName": estimateName,
        "sessionId": sessionId == null
            ? []
            : List<dynamic>.from(sessionId!.map((x) => x)),
        "isEstimateSubmitted": isEstimateSubmitted,
        "isEstimateApproved": isEstimateApproved,
        "isEstimateRejected": isEstimateRejected,
        "isEstimateRevised": isEstimateRevised,
        "isDeleted": isDeleted,
        "estimateConfigured": estimateConfigured?.toJson(),
        "sessionData": sessionData?.toJson(),
        "invoiceGeneratedBy": invoiceGeneratedBy?.toJson(),
        "invoiceGeneratedOn": invoiceGeneratedOn,
        "isInvoiceGenerated": isInvoiceGenerated,
        "invoiceType": invoiceType,
        "invoicePONumber": invoicePONumber,
      };
}

class EstimateConfigured {
  String? userId;
  String? userRole;
  String? name;

  EstimateConfigured({
    this.userId,
    this.userRole,
    this.name,
  });

  EstimateConfigured copyWith({
    String? userId,
    String? userRole,
    String? name,
  }) =>
      EstimateConfigured(
        userId: userId ?? this.userId,
        userRole: userRole ?? this.userRole,
        name: name ?? this.name,
      );

  factory EstimateConfigured.fromJson(Map<String, dynamic> json) =>
      EstimateConfigured(
        userId: json["userId"],
        userRole: json["userRole"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "userId": userId,
        "userRole": userRole,
        "name": name,
      };
}

class ConfigSessionData {
  List<ConfigSession>? sessions;
  num? grandEstimate;

  ConfigSessionData({
    this.sessions,
    this.grandEstimate,
  });

  ConfigSessionData copyWith({
    List<ConfigSession>? sessions,
    num? grandEstimate,
  }) =>
      ConfigSessionData(
        sessions: sessions ?? this.sessions,
        grandEstimate: grandEstimate ?? this.grandEstimate,
      );

  factory ConfigSessionData.fromJson(Map<String, dynamic> json) =>
      ConfigSessionData(
        sessions: json["sessions"] == null
            ? []
            : List<ConfigSession>.from(
                json["sessions"]!.map((x) => ConfigSession.fromJson(x))),
        grandEstimate: json["grandEstimate"],
      );

  Map<String, dynamic> toJson() => {
        "sessions": sessions == null
            ? []
            : List<dynamic>.from(sessions!.map((x) => x.toJson())),
        "grandEstimate": grandEstimate,
      };
}

class ConfigSession {
  String? sessionId;
  num? estimateSession;

  ConfigSession({
    this.sessionId,
    this.estimateSession,
  });

  ConfigSession copyWith({
    String? sessionId,
    num? estimateSession,
  }) =>
      ConfigSession(
        sessionId: sessionId ?? this.sessionId,
        estimateSession: estimateSession ?? this.estimateSession,
      );

  factory ConfigSession.fromJson(Map<String, dynamic> json) => ConfigSession(
        sessionId: json["sessionId"],
        estimateSession: json["estimateSession"],
      );

  Map<String, dynamic> toJson() => {
        "sessionId": sessionId,
        "estimateSession": estimateSession,
      };
}
