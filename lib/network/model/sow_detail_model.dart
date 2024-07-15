class SowDetailModel {
  ContractorDetails? contractorDetails;
  EventDetails? eventDetails;
  //SessionDetails? sessionDetails;
  List<PositionDataModel>? positionData;
  String? clientName;

  SowDetailModel(
      {this.contractorDetails,
        this.eventDetails,
        //this.sessionDetails,
        this.positionData,
        this.clientName});

  SowDetailModel.fromJson(Map<String, dynamic> json) {
    contractorDetails = json['contractorDetails'] != null
        ? ContractorDetails.fromJson(json['contractorDetails'])
        : null;
    eventDetails = json['eventDetails'] != null
        ? EventDetails.fromJson(json['eventDetails'])
        : null;
   /* sessionDetails = json['sessionDetails'] != null
        ? SessionDetails.fromJson(json['sessionDetails'])
        : null;*/
    if (json['positions'] != null) {
      positionData = <PositionDataModel>[];
      json['positions'].forEach((v) {
        positionData!.add(PositionDataModel.fromJson(v));
      });
    }
    clientName = json['clientName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (contractorDetails != null) {
      data['contractorDetails'] = contractorDetails!.toJson();
    }
    if (eventDetails != null) {
      data['eventDetails'] = eventDetails!.toJson();
    }
   /* if (sessionDetails != null) {
      data['sessionDetails'] = sessionDetails!.toJson();
    }*/
    if (positionData != null) {
      data['positionData'] = positionData!.map((v) => v.toJson()).toList();
    }
    data['clientName'] = clientName;
    return data;
  }
}

class ContractorDetails {
  String? contractorName;
  String? email;
  String? mobile;
  List<String>? coordinatorName;

  ContractorDetails(
      {this.contractorName, this.email, this.mobile});

  ContractorDetails.fromJson(Map<String, dynamic> json) {
    contractorName = json['contractorName'];
    email = json['email'];
    mobile = json['mobile'];
    coordinatorName = json['coordinatorName'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['contractorName'] = contractorName;
    data['email'] = email;
    data['mobile'] = mobile;
    data['coordinatorName'] = coordinatorName;
    return data;
  }
}

class EventDetails {
  String? eventName;
  String? eventVenue;
  String? eventLocation;
  String? eventStart;
  String? eventEnd;
  String? eventTimeZone;
  Terms? terms;

  EventDetails(
      {this.eventName,
        this.eventVenue,
        this.eventLocation,
        this.eventStart,
        this.eventEnd,
        this.eventTimeZone,
        this.terms});

  EventDetails.fromJson(Map<String, dynamic> json) {
    eventName = json['eventName'];
    eventVenue = json['eventVenue'];
    eventLocation = json['eventLocation'];
    eventStart = json['eventStart'];
    eventEnd = json['eventEnd'];
    eventTimeZone = json['eventTimeZone'];
    terms = json['terms'] != null ? Terms.fromJson(json['terms']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['eventName'] = eventName;
    data['eventVenue'] = eventVenue;
    data['eventLocation'] = eventLocation;
    data['eventStart'] = eventStart;
    data['eventEnd'] = eventEnd;
    data['eventTimeZone'] = eventTimeZone;
    if (terms != null) {
      data['terms'] = terms!.toJson();
    }
    return data;
  }
}

class Terms {
  int? halfDayHours;
  int? fullDayHours;
  int? overTimeHours;

  Terms({this.halfDayHours, this.fullDayHours, this.overTimeHours});

  Terms.fromJson(Map<String, dynamic> json) {
    halfDayHours = json['halfDayHours'];
    fullDayHours = json['fullDayHours'];
    overTimeHours = json['overTimeHours'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['halfDayHours'] = halfDayHours;
    data['fullDayHours'] = fullDayHours;
    data['overTimeHours'] = overTimeHours;
    return data;
  }
}


class PositionData {
  String? positionId;
  List<PositionDataModel>? positionData;
  String? sId;
  String? createdAt;
  String? updatedAt;

  PositionData(
      {this.positionId,
        this.positionData,
        this.sId,
        this.createdAt,
        this.updatedAt});

  PositionData.fromJson(Map<String, dynamic> json) {
    positionId = json['positionId'];
    if (json['positionData'] != null) {
      positionData = <PositionDataModel>[];
      json['positionData'].forEach((v) {
        positionData!.add(PositionDataModel.fromJson(v));
      });
    }
    sId = json['_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['positionId'] = positionId;
    if (positionData != null) {
      data['positionData'] = positionData!.map((v) => v.toJson()).toList();
    }
    data['_id'] = sId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    return data;
  }
}

class PositionDataModel {
  String? sId;
  String? positionName;
  String? startDate;
  String? timeIn;
  String? timeOut;
  int? quantity;
  String? complexity;
  String? selectOption;
  String? additionalComments;
  String? attire;
  String? positionId;
  String? positionDescription;
  String? positionBrief;
  List<String>? equipmentRequired;
  List<String>? tag;
  int? defaultRate;
  int? contractorRate;
  int? estimateAppliedRate;
  int? updatedContractorRate;
  int? totalAmount;
  String? sessionName;
  String? sessionStart;
  String? sessionEnd;
  String? sessionContactPoint;
  String? sessionLocation;
  String? mobile;
  String? actualStart;
  String? actualEnd;
  String? firstBreak;
  String? afterFirstBreakIn;
  String? secondBreak;
  String? afterSecondBreakIn;
  String? oT;
  String? dT;
  String? notes;
  Terms? terms;

  PositionDataModel({
    this.sId,
    this.positionName,
    this.startDate,
    this.timeIn,
    this.timeOut,
    this.quantity,
    this.complexity,
    this.selectOption,
    this.additionalComments,
    this.attire,
    this.positionId,
    this.positionDescription,
    this.positionBrief,
    this.equipmentRequired,
    this.tag,
    this.defaultRate,
    this.contractorRate,
    this.estimateAppliedRate,
    this.updatedContractorRate,
    this.totalAmount,
    this.sessionName,
    this.sessionStart,
    this.sessionEnd,
    this.sessionContactPoint,
    this.sessionLocation,
    this.mobile,
    this.actualStart,
    this.actualEnd,
    this.firstBreak,
    this.afterFirstBreakIn,
    this.secondBreak,
    this.afterSecondBreakIn,
    this.oT,
    this.dT,
    this.notes,
    this.terms
  });

  PositionDataModel.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    positionName = json['positionName'];
    startDate = json['startDate'];
    timeIn = json['timeIn'];
    timeOut = json['timeOut'];
    quantity = json['quantity'];
    complexity = json['complexity'];
    selectOption = json['selectOption'];
    additionalComments = json['additionalComments'];
    attire = json['attire'];
    positionId = json['positionId'];
    positionDescription = json['positionDescription'];
    positionBrief = json['positionBrief'];
    equipmentRequired = json['equipmentRequired'].cast<String>();
    tag = json['tag'].cast<String>();
    defaultRate = json['defaultRate'];
    contractorRate = json['contractorRate'];
    estimateAppliedRate = json['estimateAppliedRate'];
    updatedContractorRate = json['updatedContractorRate'];
    totalAmount = json['totalAmount'];
    sessionName = json['sessionName'];
    sessionStart = json['sessionStart'];
    sessionEnd = json['sessionEnd'];
    sessionContactPoint = json['sessionContactPoint'];
    sessionLocation = json['sessionLocation'];
    mobile = json['mobile'];
    actualStart = json['actualStart'];
    actualEnd = json['actualEnd'];
    firstBreak = json['firstBreak'];
    afterFirstBreakIn = json['afterFirstBreakIn'];
    secondBreak = json['secondBreak'];
    afterSecondBreakIn = json['afterSecondBreakIn'];
    oT = json['oT'];
    dT = json['dT'];
    notes = json['notes'];
    terms = json['terms'] != null ? Terms.fromJson(json['terms']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['positionName'] = positionName;
    data['startDate'] = startDate;
    data['timeIn'] = timeIn;
    data['timeOut'] = timeOut;
    data['quantity'] = quantity;
    data['complexity'] = complexity;
    data['selectOption'] = selectOption;
    data['additionalComments'] = this.additionalComments;
    data['attire'] = attire;
    data['positionId'] = positionId;
    data['positionDescription'] = positionDescription;
    data['positionBrief'] = positionBrief;
    data['equipmentRequired'] = equipmentRequired;
    data['tag'] = tag;
    data['defaultRate'] = defaultRate;
    data['contractorRate'] = contractorRate;
    data['estimateAppliedRate'] = estimateAppliedRate;
    data['updatedContractorRate'] = updatedContractorRate;
    data['totalAmount'] = totalAmount;
    data['sessionName'] = sessionName;
    data['sessionStart'] = sessionStart;
    data['sessionEnd'] = sessionEnd;
    data['sessionContactPoint'] = sessionContactPoint;
    data['sessionLocation'] = sessionLocation;
    data['mobile'] = mobile;
    data['actualStart'] = actualStart;
    data['actualEnd'] = actualEnd;
    data['firstBreak'] = firstBreak;
    data['afterFirstBreakIn'] = afterFirstBreakIn;
    data['secondBreak'] = secondBreak;
    data['afterSecondBreakIn'] = afterSecondBreakIn;
    data['oT'] = oT;
    data['dT'] = dT;
    data['notes'] = notes;
    if (terms != null) {
      data['terms'] = terms!.toJson();
    }
    return data;
  }
}

