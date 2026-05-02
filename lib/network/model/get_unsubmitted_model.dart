class GetUnSubmittedEditedPositionsModel {
  int? status;
  String? message;
  bool? success;
  List<String>? newAddedPositions;
  List<String>? editedPositions;
  List<String>? deletedPositions;
  List<DeletedPositionDetail>? deletedPositionsDetails;

  GetUnSubmittedEditedPositionsModel({
    this.status,
    this.message,
    this.success,
    this.newAddedPositions,
    this.editedPositions,
    this.deletedPositions,
    this.deletedPositionsDetails,
  });

  factory GetUnSubmittedEditedPositionsModel.fromJson(
      Map<String, dynamic> json) =>
      GetUnSubmittedEditedPositionsModel(
        status: json["status"],
        message: json["message"],
        success: json["success"],
        newAddedPositions: json["newAddedPositions"] == null
            ? []
            : List<String>.from(json["newAddedPositions"].map((x) => x)),
        editedPositions: json["editedPositions"] == null
            ? []
            : List<String>.from(json["editedPositions"].map((x) => x)),
        deletedPositions: json["deletedPositions"] == null
            ? []
            : List<String>.from(json["deletedPositions"].map((x) => x)),
        deletedPositionsDetails: json["deletedPositionsDetails"] == null
            ? []
            : List<DeletedPositionDetail>.from(json["deletedPositionsDetails"]
            .map((x) => DeletedPositionDetail.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "success": success,
    "newAddedPositions": newAddedPositions ?? [],
    "editedPositions": editedPositions ?? [],
    "deletedPositions": deletedPositions ?? [],
    "deletedPositionsDetails": deletedPositionsDetails == null
        ? []
        : List<dynamic>.from(
        deletedPositionsDetails!.map((x) => x.toJson())),
  };
}
class DeletedPositionDetail {
  String? sessionId;
  String? id;
  String? positionName;
  String? startDate;
  String? timeIn;
  String? timeOut;
  num? defaultRate;
  num? contractorRate;
  String? firstBreak;
  String? afterFirstBreakIn;
  String? secondBreak;
  String? afterSecondBreakIn;
  bool? isDeleted;

  DeletedPositionDetail({
    this.sessionId,
    this.id,
    this.positionName,
    this.startDate,
    this.timeIn,
    this.timeOut,
    this.defaultRate,
    this.contractorRate,
    this.firstBreak,
    this.afterFirstBreakIn,
    this.secondBreak,
    this.afterSecondBreakIn,
    this.isDeleted,
  });

  factory DeletedPositionDetail.fromJson(Map<String, dynamic> json) =>
      DeletedPositionDetail(
        sessionId: json["sessionId"],
        id: json["id"],
        positionName: json["positionName"],
        startDate: json["startDate"],
        timeIn: json["timeIn"],
        timeOut: json["timeOut"],
        defaultRate: json["defaultRate"],
        contractorRate: json["contractorRate"],
        firstBreak: json["firstBreak"],
        afterFirstBreakIn: json["afterFirstBreakIn"],
        secondBreak: json["secondBreak"],
        afterSecondBreakIn: json["afterSecondBreakIn"],
        isDeleted: json["isDeleted"],
      );

  Map<String, dynamic> toJson() => {
    "sessionId": sessionId,
    "id": id,
    "positionName": positionName,
    "startDate": startDate,
    "timeIn": timeIn,
    "timeOut": timeOut,
    "defaultRate": defaultRate,
    "contractorRate": contractorRate,
    "firstBreak": firstBreak,
    "afterFirstBreakIn": afterFirstBreakIn,
    "secondBreak": secondBreak,
    "afterSecondBreakIn": afterSecondBreakIn,
    "isDeleted": isDeleted,
  };
}
