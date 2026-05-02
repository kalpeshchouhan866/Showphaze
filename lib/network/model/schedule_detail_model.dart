class ScheduleDetailModel {
  String? eventId;
  String? eventName;
  String? lat;
  String? long;
  String? eventVenue;
  String? positionName;
  String? eventLocation;
  String? startDate;
  String? timeIn;
  String? timeOut;
  String? complexity;
  String? info;
  String? attire;
  String? comments;
  String? actualStart;
  String? eventTimeZone;
  String? actualEnd;
  String? firstBreak;
  String? afterFirstBreakIn;
  String? secondBreak;
  String? afterSecondBreakIn;
  String? contractorActualStart;
  String? contractorActualEnd;
  String? contractorFirstBreak;
  String? contractorAfterFirstBreakIn;
  String? contractorSecondBreak;
  String? contractorAfterSecondBreakIn;
  String? contractorOT;
  String? contractorDT;
  String? contractorActualMidnightOT;
  String? contractorActualMealPenalty;
  String? contractorActualMealPenaltyHours;
  String? oT;
  String? dT;
  String? mealPenalty;
  String? notes;
  String? location;
  String? clientName;
  String? coordinatorName;
  bool? isPoAccepted;
  bool? isPoRejected;
  bool? isBackupPosition;
  int? numberOfHours;
  String? sessionName;
  int? positionOrder;
  List<ReImbursement>? reImbursement;

  ScheduleDetailModel(
      {this.eventId,
      this.eventName,
      this.lat,
      this.long,
      this.eventTimeZone,
      this.eventVenue,
      this.positionName,
      this.eventLocation,
      this.startDate,
      this.timeIn,
      this.timeOut,
      this.complexity,
      this.info,
      this.attire,
      this.comments,
      this.actualStart,
      this.actualEnd,
      this.firstBreak,
      this.afterFirstBreakIn,
      this.secondBreak,
      this.afterSecondBreakIn,
      this.contractorActualStart,
      this.contractorActualEnd,
      this.contractorFirstBreak,
      this.contractorAfterFirstBreakIn,
      this.contractorSecondBreak,
      this.contractorAfterSecondBreakIn,
      this.oT,
      this.dT,
      this.mealPenalty,
      this.notes,
      this.location,
      this.clientName,
      this.coordinatorName,
      this.reImbursement,
      this.isBackupPosition,
      this.numberOfHours,
      this.positionOrder,
      this.sessionName});

  ScheduleDetailModel.fromJson(Map<String, dynamic> json) {
    eventId = json['eventId'];
    eventName = json['eventName'];
    lat = json['lat'];
    long = json['long'];
    eventVenue = json['eventVenue'];
    positionName = json['positionName'];
    eventLocation = json['eventLocation'];
    eventTimeZone = json['eventTimeZone'];
    startDate = json['startDate'];
    timeIn = json['timeIn'];
    timeOut = json['timeOut'];
    complexity = json['complexity'];
    info = json['info'];
    attire = json['attire'];
    comments = json['comments'];
    actualStart = json['actualStart'];
    actualEnd = json['actualEnd'];
    firstBreak = json['firstBreak'];
    afterFirstBreakIn = json['afterFirstBreakIn'];
    secondBreak = json['secondBreak'];
    afterSecondBreakIn = json['afterSecondBreakIn'];
    contractorActualStart = json['contractorActualStart'];
    contractorActualEnd = json['contractorActualEnd'];
    contractorFirstBreak = json['contractorFirstBreak'];
    contractorAfterFirstBreakIn = json['contractorAfterFirstBreakIn'];
    contractorSecondBreak = json['contractorSecondBreak'];
    contractorAfterSecondBreakIn = json['contractorAfterSecondBreakIn'];
    contractorOT = json['contractorOT'];
    contractorDT = json['contractorDT'];
    contractorActualMidnightOT = json['contractorActualMidnightOT'];
    contractorActualMealPenalty = json['contractorActualMealPenalty'];
    contractorActualMealPenaltyHours = json['contractorActualMealPenaltyHours'];
    oT = json['oT'];
    dT = json['dT'];
    mealPenalty = json['mealPenalty'];
    notes = json['notes'];
    location = json['location'];
    clientName = json['clientName'];
    coordinatorName = json['coordinatorName'];
    isBackupPosition = json['isBackupPosition'];
    numberOfHours = json['numberOfHours'];
    positionOrder = json['positionOrder'] is String
        ? int.tryParse(json['positionOrder'])
        : json['positionOrder'];
    sessionName = json['sessionName'];
    reImbursement = json["reImbursement"] == null
        ? []
        : List<ReImbursement>.from(
            json["reImbursement"]!.map((x) => ReImbursement.fromJson(x)));
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['eventId'] = eventId;
    data['eventName'] = eventName;
    data['lat'] = lat;
    data['long'] = long;
    data['eventVenue'] = eventVenue;
    data['positionName'] = positionName;
    data['eventLocation'] = eventLocation;
    data['startDate'] = startDate;
    data['timeIn'] = timeIn;
    data['timeOut'] = timeOut;
    data['eventTimeZone'] = eventTimeZone;
    data['complexity'] = complexity;
    data['info'] = info;
    data['attire'] = attire;
    data['comments'] = comments;
    data['actualStart'] = actualStart;
    data['actualEnd'] = actualEnd;
    data['firstBreak'] = firstBreak;
    data['afterFirstBreakIn'] = afterFirstBreakIn;
    data['secondBreak'] = secondBreak;
    data['afterSecondBreakIn'] = afterSecondBreakIn;
    data['contractorActualStart'] = contractorActualStart;
    data['contractorActualEnd'] = contractorActualEnd;
    data['contractorFirstBreak'] = contractorFirstBreak;
    data['contractorAfterFirstBreakIn'] = contractorAfterFirstBreakIn;
    data['contractorSecondBreak'] = contractorSecondBreak;
    data['contractorAfterSecondBreakIn'] = contractorAfterSecondBreakIn;
    data['contractorOT'] = contractorOT;
    data['contractorDT'] = contractorDT;
    data['contractorActualMidnightOT'] = contractorActualMidnightOT;
    data['contractorActualMealPenalty'] = contractorActualMealPenalty;
    data['contractorActualMealPenaltyHours'] = contractorActualMealPenaltyHours;

    data['oT'] = oT;
    data['dT'] = dT;
    data['mealPenalty'] = mealPenalty;
    data['notes'] = notes;
    data['location'] = location;
    data['clientName'] = clientName;
    data['coordinatorName'] = coordinatorName;
    data['isBackupPosition'] = isBackupPosition;
    data['numberOfHours'] = numberOfHours;
    data['positionOrder'] = positionOrder;
    data['sessionName'] = sessionName;
    return data;
  }
}

class ReImbursement {
  String? reImbursementStatus;
  String? reImbursementType;
  String? reImbursementCategoryType;
  String? expanseDate;
  int? claimAmount;
  String? notes;
  List<ParkingImage>? parkingImage;
  String? gearDescription;
  String? explanation;
  String? positionId;
  String? id;
  String? createdAt;
  String? updatedAt;
  int? approvedAmount;
  String? rejectReason;
  bool? isReimbursementAttachedToPosition;

  ReImbursement(
      {this.reImbursementStatus,
      this.reImbursementType,
      this.reImbursementCategoryType,
      this.expanseDate,
      this.claimAmount,
      this.notes,
      this.parkingImage,
      this.gearDescription,
      this.explanation,
      this.positionId,
      this.id,
      this.createdAt,
      this.updatedAt,
      this.approvedAmount,
      this.rejectReason,
      this.isReimbursementAttachedToPosition});

  ReImbursement copyWith({
    String? reImbursementStatus,
    String? reImbursementType,
    String? reImbursementCategoryType,
    String? expanseDate,
    int? claimAmount,
    String? notes,
    List<ParkingImage>? parkingImage,
    String? gearDescription,
    String? explanation,
    String? positionId,
    String? id,
    String? createdAt,
    String? updatedAt,
    int? approvedAmount,
    String? rejectReason,
    bool? isReimbursementAttachedToPosition,
  }) =>
      ReImbursement(
        reImbursementStatus: reImbursementStatus ?? this.reImbursementStatus,
        reImbursementType: reImbursementType ?? this.reImbursementType,
        reImbursementCategoryType:
            reImbursementCategoryType ?? this.reImbursementCategoryType,
        expanseDate: expanseDate ?? this.expanseDate,
        claimAmount: claimAmount ?? this.claimAmount,
        notes: notes ?? this.notes,
        parkingImage: parkingImage ?? this.parkingImage,
        gearDescription: gearDescription ?? this.gearDescription,
        explanation: explanation ?? this.explanation,
        positionId: positionId ?? this.positionId,
        id: id ?? this.id,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        approvedAmount: approvedAmount ?? this.approvedAmount,
        rejectReason: rejectReason ?? this.rejectReason,
        isReimbursementAttachedToPosition: isReimbursementAttachedToPosition ??
            this.isReimbursementAttachedToPosition,
      );

  factory ReImbursement.fromJson(Map<String, dynamic> json) => ReImbursement(
        reImbursementStatus: json["reImbursementStatus"],
        reImbursementType: json["reImbursementType"],
        reImbursementCategoryType: json["reImbursementCategoryType"],
        expanseDate: json["expanseDate"],
        claimAmount: json["claimAmount"] ?? 0,
        notes: json["notes"],
        parkingImage: json["parkingImage"] == null
            ? []
            : List<ParkingImage>.from(
                json["parkingImage"]!.map((x) => ParkingImage.fromJson(x))),
        gearDescription: json["gearDescription"],
        explanation: json["explanation"],
        positionId: json["positionId"],
        id: json["_id"],
        createdAt: json["createdAt"],
        updatedAt: json["updatedAt"],
        approvedAmount: json["approvedAmount"],
        rejectReason: json["rejectReason"],
        isReimbursementAttachedToPosition:
            json["isReimbursementAttachedToPosition"],
      );

  Map<String, dynamic> toJson() => {
        "reImbursementStatus": reImbursementStatus,
        "reImbursementType": reImbursementType,
        "reImbursementCategoryType": reImbursementCategoryType,
        "expanseDate": expanseDate,
        "claimAmount": claimAmount,
        "notes": notes,
        "parkingImage": parkingImage == null
            ? []
            : List<dynamic>.from(parkingImage!.map((x) => x.toJson())),
        "gearDescription": gearDescription,
        "explanation": explanation,
        "positionId": positionId,
        "_id": id,
        "createdAt": createdAt,
        "updatedAt": updatedAt,
        "approvedAmount": approvedAmount,
        "rejectReason": rejectReason,
        "isReimbursementAttachedToPosition": isReimbursementAttachedToPosition,
      };
}

class ParkingImage {
  String? url;
  String? key;
  String? fileName;
  String? id;

  ParkingImage({
    this.url,
    this.key,
    this.fileName,
    this.id,
  });

  ParkingImage copyWith({
    String? url,
    String? key,
    String? fileName,
    String? id,
  }) =>
      ParkingImage(
        url: url ?? this.url,
        key: key ?? this.key,
        fileName: fileName ?? this.fileName,
        id: id ?? this.id,
      );

  factory ParkingImage.fromJson(Map<String, dynamic> json) => ParkingImage(
        url: json["url"],
        key: json["key"],
        fileName: json["fileName"],
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "url": url,
        "key": key,
        "fileName": fileName,
        "_id": id,
      };
}
