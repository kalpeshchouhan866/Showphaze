class ContractorSidePositionModel {
  String? eventId;
  String? eventName;
  String? eventVenue;
  String? venueAddressLine1;
  dynamic venueAddressLine2;
  String? venueCity;
  String? venueState;
  String? venueZipCode;
  String? eventTimeZone;
  Coordinates? coordinates;
  String? clientName;
  String? coordinatorName;
  String? positionId;
  String? positionName;
  num? positionOrder;
  String? startDate;
  String? timeIn;
  String? timeOut;
  String? complexity;
  String? info;
  String? attire;
  String? comments;
  String? actualStart;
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
  String? mealPenalty;
  bool? isGeneratedSow;
  bool? isGeneratedPo;
  String? location;
  String? ppeRequirements;
  String? lastUpdatedBy;

  ContractorSidePositionModel({
    this.eventId,
    this.eventName,
    this.eventVenue,
    this.venueAddressLine1,
    this.venueAddressLine2,
    this.venueCity,
    this.venueState,
    this.venueZipCode,
    this.eventTimeZone,
    this.coordinates,
    this.clientName,
    this.coordinatorName,
    this.positionId,
    this.positionName,
    this.positionOrder,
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
    this.mealPenalty,
    this.isGeneratedSow,
    this.isGeneratedPo,
    this.location,
    this.ppeRequirements,
    this.lastUpdatedBy,
  });

  ContractorSidePositionModel copyWith({
    String? eventId,
    String? eventName,
    String? eventVenue,
    String? venueAddressLine1,
    dynamic venueAddressLine2,
    String? venueCity,
    String? venueState,
    String? venueZipCode,
    String? eventTimeZone,
    Coordinates? coordinates,
    String? clientName,
    String? coordinatorName,
    String? positionId,
    String? positionName,
    num? positionOrder,
    String? startDate,
    String? timeIn,
    String? timeOut,
    String? complexity,
    String? info,
    String? attire,
    String? comments,
    String? actualStart,
    String? actualEnd,
    String? firstBreak,
    String? afterFirstBreakIn,
    String? secondBreak,
    String? afterSecondBreakIn,
    String? contractorActualStart,
    String? contractorActualEnd,
    dynamic contractorFirstBreak,
    dynamic contractorAfterFirstBreakIn,
    dynamic contractorSecondBreak,
    dynamic contractorAfterSecondBreakIn,
    String? mealPenalty,
    bool? isGeneratedSow,
    bool? isGeneratedPo,
    String? location,
    String? ppeRequirements,
    String? lastUpdatedBy,
  }) =>
      ContractorSidePositionModel(
        eventId: eventId ?? this.eventId,
        eventName: eventName ?? this.eventName,
        eventVenue: eventVenue ?? this.eventVenue,
        venueAddressLine1: venueAddressLine1 ?? this.venueAddressLine1,
        venueAddressLine2: venueAddressLine2 ?? this.venueAddressLine2,
        venueCity: venueCity ?? this.venueCity,
        venueState: venueState ?? this.venueState,
        venueZipCode: venueZipCode ?? this.venueZipCode,
        eventTimeZone: eventTimeZone ?? this.eventTimeZone,
        coordinates: coordinates ?? this.coordinates,
        clientName: clientName ?? this.clientName,
        coordinatorName: coordinatorName ?? this.coordinatorName,
        positionId: positionId ?? this.positionId,
        positionName: positionName ?? this.positionName,
        positionOrder: positionOrder ?? this.positionOrder,
        startDate: startDate ?? this.startDate,
        timeIn: timeIn ?? this.timeIn,
        timeOut: timeOut ?? this.timeOut,
        complexity: complexity ?? this.complexity,
        info: info ?? this.info,
        attire: attire ?? this.attire,
        comments: comments ?? this.comments,
        actualStart: actualStart ?? this.actualStart,
        actualEnd: actualEnd ?? this.actualEnd,
        firstBreak: firstBreak ?? this.firstBreak,
        afterFirstBreakIn: afterFirstBreakIn ?? this.afterFirstBreakIn,
        secondBreak: secondBreak ?? this.secondBreak,
        afterSecondBreakIn: afterSecondBreakIn ?? this.afterSecondBreakIn,
        contractorActualStart:
            contractorActualStart ?? this.contractorActualStart,
        contractorActualEnd: contractorActualEnd ?? this.contractorActualEnd,
        contractorFirstBreak: contractorFirstBreak ?? this.contractorFirstBreak,
        contractorAfterFirstBreakIn:
            contractorAfterFirstBreakIn ?? this.contractorAfterFirstBreakIn,
        contractorSecondBreak:
            contractorSecondBreak ?? this.contractorSecondBreak,
        contractorAfterSecondBreakIn:
            contractorAfterSecondBreakIn ?? this.contractorAfterSecondBreakIn,
        mealPenalty: mealPenalty ?? this.mealPenalty,
        isGeneratedSow: isGeneratedSow ?? this.isGeneratedSow,
        isGeneratedPo: isGeneratedPo ?? this.isGeneratedPo,
        location: location ?? this.location,
        ppeRequirements: ppeRequirements ?? this.ppeRequirements,
        lastUpdatedBy: lastUpdatedBy ?? this.lastUpdatedBy,
      );

  factory ContractorSidePositionModel.fromJson(Map<String, dynamic> json) =>
      ContractorSidePositionModel(
        eventId: json["eventId"],
        eventName: json["eventName"],
        eventVenue: json["eventVenue"],
        venueAddressLine1: json["venueAddressLine1"],
        venueAddressLine2: json["venueAddressLine2"],
        venueCity: json["venueCity"],
        venueState: json["venueState"],
        venueZipCode: json["venueZipCode"],
        eventTimeZone: json["eventTimeZone"],
        coordinates: json["coordinates"] == null
            ? null
            : Coordinates.fromJson(json["coordinates"]),
        clientName: json["clientName"],
        coordinatorName: json["coordinatorName"],
        positionId: json["positionId"],
        positionName: json["positionName"],
        positionOrder: json["positionOrder"],
        startDate: json["startDate"],
        timeIn: json["timeIn"],
        timeOut: json["timeOut"],
        complexity: json["complexity"],
        info: json["info"],
        attire: json["attire"],
        comments: json["comments"],
        actualStart: json["actualStart"],
        actualEnd: json["actualEnd"],
        firstBreak: json["firstBreak"],
        afterFirstBreakIn: json["afterFirstBreakIn"],
        secondBreak: json["secondBreak"],
        afterSecondBreakIn: json["afterSecondBreakIn"],
        contractorActualStart: json["contractor_actualStart"],
        contractorActualEnd: json["contractor_actualEnd"],
        contractorFirstBreak: json["contractor_firstBreak"],
        contractorAfterFirstBreakIn: json["contractor_afterFirstBreakIn"],
        contractorSecondBreak: json["contractor_secondBreak"],
        contractorAfterSecondBreakIn: json["contractor_afterSecondBreakIn"],
        mealPenalty: json["mealPenalty"],
        isGeneratedSow: json["isGeneratedSow"],
        isGeneratedPo: json["isGeneratedPo"],
        location: json["location"],
        ppeRequirements: json["PPE_Requirements"],
        lastUpdatedBy: json["lastUpdatedBy"],
      );

  Map<String, dynamic> toJson() => {
        "eventId": eventId,
        "eventName": eventName,
        "eventVenue": eventVenue,
        "venueAddressLine1": venueAddressLine1,
        "venueAddressLine2": venueAddressLine2,
        "venueCity": venueCity,
        "venueState": venueState,
        "venueZipCode": venueZipCode,
        "eventTimeZone": eventTimeZone,
        "coordinates": coordinates?.toJson(),
        "clientName": clientName,
        "coordinatorName": coordinatorName,
        "positionId": positionId,
        "positionName": positionName,
        "positionOrder": positionOrder,
        "startDate": startDate,
        "timeIn": timeIn,
        "timeOut": timeOut,
        "complexity": complexity,
        "info": info,
        "attire": attire,
        "comments": comments,
        "actualStart": actualStart,
        "actualEnd": actualEnd,
        "firstBreak": firstBreak,
        "afterFirstBreakIn": afterFirstBreakIn,
        "secondBreak": secondBreak,
        "afterSecondBreakIn": afterSecondBreakIn,
        "contractor_actualStart": contractorActualStart,
        "contractor_actualEnd": contractorActualEnd,
        "contractor_firstBreak": contractorFirstBreak,
        "contractor_afterFirstBreakIn": contractorAfterFirstBreakIn,
        "contractor_secondBreak": contractorSecondBreak,
        "contractor_afterSecondBreakIn": contractorAfterSecondBreakIn,
        "mealPenalty": mealPenalty,
        "isGeneratedSow": isGeneratedSow,
        "isGeneratedPo": isGeneratedPo,
        "location": location,
        "PPE_Requirements": ppeRequirements,
        "lastUpdatedBy": lastUpdatedBy,
      };
}

class Coordinates {
  String? latitude;
  String? longitude;

  Coordinates({
    this.latitude,
    this.longitude,
  });

  Coordinates copyWith({
    String? latitude,
    String? longitude,
  }) =>
      Coordinates(
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
      );

  factory Coordinates.fromJson(Map<String, dynamic> json) => Coordinates(
        latitude: json["latitude"],
        longitude: json["longitude"],
      );

  Map<String, dynamic> toJson() => {
        "latitude": latitude,
        "longitude": longitude,
      };
}
