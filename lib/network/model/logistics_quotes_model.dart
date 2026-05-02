class LogisticsQuotesModel {
  final String? id;
  final String? eventId;
  final ContactInformation? contactInformation;
  final Origin? origin;
  final Destination? destination;
  final ShipmentInformation? shipmentInformation;
  final bool? isDeleted;
  final RequestedBy? requestedBy;
  final String? requestedOn;
  final String? createdAt;
  final String? updatedAt;
  final RequestQuoteReply? requestQuoteReply;
  final Event? event;

  LogisticsQuotesModel({
    this.id,
    this.eventId,
    this.contactInformation,
    this.origin,
    this.destination,
    this.shipmentInformation,
    this.isDeleted,
    this.requestedBy,
    this.requestedOn,
    this.createdAt,
    this.updatedAt,
    this.requestQuoteReply,
    this.event,
  });

  factory LogisticsQuotesModel.fromJson(Map<String, dynamic> json) {
    return LogisticsQuotesModel(
      id: json['_id'] as String?,
      eventId: json['eventId'] as String?,
      contactInformation: json['contactInformation'] != null
          ? ContactInformation.fromJson(json['contactInformation'])
          : null,
      origin:
          json['origin'] != null ? Origin.fromJson(json['origin']) : null,
      destination: json['destination'] != null
          ? Destination.fromJson(json['destination'])
          : null,
      shipmentInformation: json['shipmentInformation'] != null
          ? ShipmentInformation.fromJson(json['shipmentInformation'])
          : null,
      isDeleted: json['isDeleted'] as bool?,
      requestedBy: json['requestedBy'] != null
          ? RequestedBy.fromJson(json['requestedBy'])
          : null,
      requestedOn: json['requestedOn'] as String?,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
      requestQuoteReply: json['requestQuoteReply'] != null
          ? RequestQuoteReply.fromJson(json['requestQuoteReply'])
          : null,
      event: json['event'] != null ? Event.fromJson(json['event']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'eventId': eventId,
      'contactInformation': contactInformation?.toJson(),
      'origin': origin?.toJson(),
      'destination': destination?.toJson(),
      'shipmentInformation': shipmentInformation?.toJson(),
      'isDeleted': isDeleted,
      'requestedBy': requestedBy?.toJson(),
      'requestedOn': requestedOn,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'requestQuoteReply': requestQuoteReply?.toJson(),
      'event': event?.toJson(),
    };
  }
}

class ContactInformation {
  final String? firstName;
  final String? lastName;
  final String? mobile;
  final String? email;
  final String? companyName;
  final String? message;
  final bool? isDeleted;
  final String? id;

  ContactInformation({
    this.firstName,
    this.lastName,
    this.mobile,
    this.email,
    this.companyName,
    this.message,
    this.isDeleted,
    this.id,
  });

  factory ContactInformation.fromJson(Map<String, dynamic> json) {
    return ContactInformation(
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      mobile: json['mobile'] as String?,
      email: json['email'] as String?,
      companyName: json['companyName'] as String?,
      message: json['message'] as String?,
      isDeleted: json['isDeleted'] as bool?,
      id: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'mobile': mobile,
      'email': email,
      'companyName': companyName,
      'message': message,
      'isDeleted': isDeleted,
      '_id': id,
    };
  }
}

class Origin {
  final String? pickUpLocation;
  final String? pickUpDate;
  final String? pickUpTime;
  final String? id;

  Origin({
    this.pickUpLocation,
    this.pickUpDate,
    this.pickUpTime,
    this.id,
  });

  factory Origin.fromJson(Map<String, dynamic> json) {
    return Origin(
      pickUpLocation: json['pickUpLocation'] as String?,
      pickUpDate: json['pickUpDate'] as String?,
      pickUpTime: json['pickUpTime'] as String?,
      id: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pickUpLocation': pickUpLocation,
      'pickUpDate': pickUpDate,
      'pickUpTime': pickUpTime,
      '_id': id,
    };
  }
}

class Destination {
  final String? pickUpLocation;
  final String? pickUpDate;
  final String? pickUpTime;
  final String? id;

  Destination({
    this.pickUpLocation,
    this.pickUpDate,
    this.pickUpTime,
    this.id,
  });

  factory Destination.fromJson(Map<String, dynamic> json) {
    return Destination(
      pickUpLocation: json['pickUpLocation'] as String?,
      pickUpDate: json['pickUpDate'] as String?,
      pickUpTime: json['pickUpTime'] as String?,
      id: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pickUpLocation': pickUpLocation,
      'pickUpDate': pickUpDate,
      'pickUpTime': pickUpTime,
      '_id': id,
    };
  }
}

class ShipmentInformation {
  final int? numberOfPieces;
  final int? totalShipmentWeight;
  final Dimensions? dimensions;
  final String? commodity;
  final String? packingType;
  final String? customPackingType;
  final String? notes;
  final String? id;

  ShipmentInformation({
    this.numberOfPieces,
    this.totalShipmentWeight,
    this.dimensions,
    this.commodity,
    this.packingType,
    this.customPackingType,
    this.notes,
    this.id,
  });

  factory ShipmentInformation.fromJson(Map<String, dynamic> json) {
    return ShipmentInformation(
      numberOfPieces: json['numberOfPieces'] as int?,
      totalShipmentWeight: json['totalShipmentWeight'] as int?,
      dimensions: json['dimensions'] != null
          ? Dimensions.fromJson(json['dimensions'])
          : null,
      commodity: json['commodity'] as String?,
      packingType: json['packingType'] as String?,
      customPackingType: json['customPackingType'] as String?,
      notes: json['notes'] as String?,
      id: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'numberOfPieces': numberOfPieces,
      'totalShipmentWeight': totalShipmentWeight,
      'dimensions': dimensions?.toJson(),
      'commodity': commodity,
      'packingType': packingType,
      'customPackingType': customPackingType,
      'notes': notes,
      '_id': id,
    };
  }
}

class Dimensions {
  final int? length;
  final int? breadth;
  final int? height;

  Dimensions({
    this.length,
    this.breadth,
    this.height,
  });

  factory Dimensions.fromJson(Map<String, dynamic> json) {
    return Dimensions(
      length: json['length'] as int?,
      breadth: json['breadth'] as int?,
      height: json['height'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'length': length,
      'breadth': breadth,
      'height': height,
    };
  }
}

class RequestedBy {
  final String? userId;
  final String? name;
  final String? userRole;

  RequestedBy({
    this.userId,
    this.name,
    this.userRole,
  });

  factory RequestedBy.fromJson(Map<String, dynamic> json) {
    return RequestedBy(
      userId: json['userId'] as String?,
      name: json['name'] as String?,
      userRole: json['userRole'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'userRole': userRole,
    };
  }
}

class RequestQuoteReply {
  final String? content;
  final String? fromEmail;
  final String? name;
  final String? repliedAt;
  final String? toEmail;

  RequestQuoteReply({
    this.content,
    this.fromEmail,
    this.name,
    this.repliedAt,
    this.toEmail,
  });

  factory RequestQuoteReply.fromJson(Map<String, dynamic> json) {
    return RequestQuoteReply(
      content: json['content'] as String?,
      fromEmail: json['fromEmail'] as String?,
      name: json['name'] as String?,
      repliedAt: json['repliedAt'] as String?,
      toEmail: json['toEmail'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'fromEmail': fromEmail,
      'name': name,
      'repliedAt': repliedAt,
      'toEmail': toEmail,
    };
  }
}

class Event {
  final String? id;

  Event({
    this.id,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
    };
  }
}