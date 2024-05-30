class ReportedIssueModel {
  List<ReportedIssues>? reportedIssues;

  ReportedIssueModel({this.reportedIssues});

  ReportedIssueModel.fromJson(Map<String, dynamic> json) {
    if (json['reportedIssues'] != null) {
      reportedIssues = <ReportedIssues>[];
      json['reportedIssues'].forEach((v) {
        reportedIssues!.add(ReportedIssues.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (reportedIssues != null) {
      data['reportedIssues'] =
          reportedIssues!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ReportedIssues {
  bool? isIssueRaised;
  bool? isIssueResolved;
  List<ResponseMessages>? contractorMessages;
  List<ResponseMessages>? adminResponse;
  String? eventName;

  ReportedIssues(
      {this.isIssueRaised,
        this.isIssueResolved,
        this.contractorMessages,
        this.adminResponse,
        this.eventName});

  ReportedIssues.fromJson(Map<String, dynamic> json) {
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
      data['adminResponse'] =
          adminResponse!.map((v) => v.toJson()).toList();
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
