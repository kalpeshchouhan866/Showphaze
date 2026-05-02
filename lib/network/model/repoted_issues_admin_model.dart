class ReportedIssueAdminModel {
  String? id;
  String? positionName;
  String? startDate;
  String? timeIn;
  String? timeOut;
  String? actualStart;
  String? actualEnd;
  String? firstBreak;
  String? afterFirstBreakIn;
  String? secondBreak;
  String? afterSecondBreakIn;
  String? mealPenalty;
  String? oT;
  String? dT;
  String? contractorName;
  String? notes;
  List<ReportedIssuesAdmin>? reportedIssues;

  ReportedIssueAdminModel(
      {this.id,
      this.positionName,
      this.startDate,
      this.timeIn,
      this.timeOut,
      this.actualStart,
      this.actualEnd,
      this.firstBreak,
      this.afterFirstBreakIn,
      this.secondBreak,
      this.afterSecondBreakIn,
      this.mealPenalty,
      this.contractorName,
      this.oT,
      this.dT,
      this.notes,
      this.reportedIssues});

  ReportedIssueAdminModel.fromJson(Map<String, dynamic> json) {
    id = json['Id'];
    notes = json['notes'] ?? '';
    positionName = json['positionName'];
    startDate = json['startDate'] ?? "";
    timeIn = json['timeIn'] ?? "";
    timeOut = json['timeOut'] ?? "";
    actualStart = json['actualStart'] ?? "";
    actualEnd = json['actualEnd'] ?? "";
    oT = json['oT'];
    dT = json['dT'];
    firstBreak = json['firstBreak'];
    afterFirstBreakIn = json['afterFirstBreakIn'];
    secondBreak = json['secondBreak'];
    afterSecondBreakIn = json['afterSecondBreakIn'];
    mealPenalty = json['mealPenalty'];
    contractorName = json['contractorName'];
    if (json['reportedIssue'] != null) {
      reportedIssues = <ReportedIssuesAdmin>[];
      json['reportedIssue'].forEach((v) {
        reportedIssues!.add(ReportedIssuesAdmin.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (reportedIssues != null) {
      data['reportedIssue'] = reportedIssues!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ReportedIssuesAdmin {
  bool? isIssueRaised;
  bool? isIssueResolved;
  List<ResponseMessages>? contractorMessages;
  List<ResponseMessages>? adminResponse;
  String? eventName;

  ReportedIssuesAdmin(
      {this.isIssueRaised,
      this.isIssueResolved,
      this.contractorMessages,
      this.adminResponse,
      this.eventName});

  ReportedIssuesAdmin.fromJson(Map<String, dynamic> json) {
    isIssueRaised = json['isIssueRaised'];
    isIssueResolved = json['isIssueResolved'];
    if (json['contractorMessages'] != null) {
      contractorMessages = <ResponseMessages>[];
      json['contractorMessages'].forEach((v) {
        contractorMessages!.add(ResponseMessages.fromJson(v));
      });
    }
    if (json['adminResponse'] != null) {
      adminResponse = <ResponseMessages>[];
      json['adminResponse'].forEach((v) {
        adminResponse!.add(ResponseMessages.fromJson(v));
      });
    }
    eventName = json['eventName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['isIssueRaised'] = isIssueRaised;
    data['isIssueResolved'] = isIssueResolved;
    if (contractorMessages != null) {
      data['contractorMessages'] =
          contractorMessages!.map((v) => v.toJson()).toList();
    }
    if (adminResponse != null) {
      data['adminResponse'] = adminResponse!.map((v) => v.toJson()).toList();
    }
    data['eventName'] = eventName;
    return data;
  }
}

class ResponseMessages {
  String? message;
  String? raisedAt;
  String? sId;

  ResponseMessages({this.message, this.raisedAt, this.sId});

  ResponseMessages.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    raisedAt = json['raisedAt'];
    sId = json['_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['raisedAt'] = raisedAt;
    data['_id'] = sId;
    return data;
  }
}
