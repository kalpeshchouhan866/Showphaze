// To parse this JSON data, do
//
//     final reimbursementAmount = reimbursementAmountFromJson(jsonString);

import 'dart:convert';

List<ReimbursementAmount> reimbursementAmountFromJson(String str) =>
    List<ReimbursementAmount>.from(
        json.decode(str).map((x) => ReimbursementAmount.fromJson(x)));

String reimbursementAmountToJson(List<ReimbursementAmount> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ReimbursementAmount {
  final List<Reimbursement>? reimbursements;
  final String? sessionId;
  final String? sessionName;

  ReimbursementAmount({
    this.reimbursements,
    this.sessionId,
    this.sessionName,
  });

  factory ReimbursementAmount.fromJson(Map<String, dynamic> json) =>
      ReimbursementAmount(
        reimbursements: json["reimbursements"] == null
            ? []
            : List<Reimbursement>.from(
                json["reimbursements"]!.map((x) => Reimbursement.fromJson(x))),
        sessionId: json["sessionId"],
        sessionName: json["sessionName"],
      );

  Map<String, dynamic> toJson() => {
        "reimbursements": reimbursements == null
            ? []
            : List<dynamic>.from(reimbursements!.map((x) => x.toJson())),
        "sessionId": sessionId,
        "sessionName": sessionName,
      };
}

class Reimbursement {
  final String? reImbursementCategoryType;
  final int? totalApprovedAmount;

  Reimbursement({
    this.reImbursementCategoryType,
    this.totalApprovedAmount,
  });

  factory Reimbursement.fromJson(Map<String, dynamic> json) => Reimbursement(
        reImbursementCategoryType: json["reImbursementCategoryType"],
        totalApprovedAmount: json["totalApprovedAmount"],
      );

  Map<String, dynamic> toJson() => {
        "reImbursementCategoryType": reImbursementCategoryType,
        "totalApprovedAmount": totalApprovedAmount,
      };
}
