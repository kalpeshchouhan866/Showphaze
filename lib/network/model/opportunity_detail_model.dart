class OpportunityDetailModel {
  final String? opportunityId;
  final String? eventName;
  final String? eventTimeZone;
  final String? sessionName;
  final List<Coordinator>? coordinator;
  final String? positionId;
  final Position? position;
  final List<Contractor>? contractors;
  final String? adminMessage;

  OpportunityDetailModel(
      {this.opportunityId,
      this.eventName,
      this.eventTimeZone,
      this.sessionName,
      this.coordinator,
      this.positionId,
      this.position,
      this.contractors,
      this.adminMessage});

  factory OpportunityDetailModel.fromJson(Map<String, dynamic> json) {
    return OpportunityDetailModel(
      opportunityId: json['opportunityId'],
      eventName: json['eventName'],
      eventTimeZone: json['eventTimeZone'],
      sessionName: json['sessionName'],
      coordinator: (json['coordinator'] as List<dynamic>?)
          ?.map((coordinatorJson) => Coordinator.fromJson(coordinatorJson))
          .toList(),
      positionId: json['positionId'],
      adminMessage: json['adminMessage'],
      position: Position.fromJson(json['position']),
      contractors: (json['contractors'] as List)
          .map((contractor) => Contractor.fromJson(contractor))
          .toList(),
    );
  }
}

class Position {
  final String? positionName;
  final String? startDate;
  final String? timeIn;
  final String? timeOut;
  final bool? overNightShift;
  final String? complexity;
  final String? attire;
  final String? lunchOption;
  final String? comments;
  final int? numberOfHours;

  Position({
    this.positionName,
    this.startDate,
    this.timeIn,
    this.timeOut,
    this.overNightShift,
    this.complexity,
    this.attire,
    this.lunchOption,
    this.comments,
    this.numberOfHours,
  });

  factory Position.fromJson(Map<String, dynamic> json) {
    return Position(
      positionName: json['positionName'],
      startDate: json['startDate'],
      timeIn: json['timeIn'],
      timeOut: json['timeOut'],
      overNightShift: json['overNightShift'],
      complexity: json['complexity'],
      attire: json['attire'],
      lunchOption: json['lunchOption'],
      comments: json['comments'],
      numberOfHours: json['numberOfHours'],
    );
  }
}

class Contractor {
  final String? contractorId;
  final String? updatedDate;
  final Response? response;
  final ContractorDetails? details;

  Contractor({
    this.contractorId,
    this.updatedDate,
    this.response,
    this.details,
  });

  factory Contractor.fromJson(Map<String, dynamic> json) {
    return Contractor(
      contractorId: json['contractorId'],
      updatedDate: json['updatedDate'],
      response: Response.fromJson(json['response']),
      details: ContractorDetails.fromJson(json['details']),
    );
  }
}

class Response {
  final bool? pending;
  final bool? applied;
  final bool? declined;

  Response({
    this.pending,
    this.applied,
    this.declined,
  });

  factory Response.fromJson(Map<String, dynamic> json) {
    return Response(
      pending: json['pending'],
      applied: json['applied'],
      declined: json['declined'],
    );
  }
}

class Coordinator {
  final String? id;
  final String? fullName;
  final String? email;
  final String? mobile;

  Coordinator({
    this.id,
    this.fullName,
    this.email,
    this.mobile,
  });

  // Factory method to create a Coordinator from a JSON map
  factory Coordinator.fromJson(Map<String, dynamic> json) {
    return Coordinator(
      id: json['_id'],
      fullName: json['fullName'],
      email: json['email'],
      mobile: json['mobile'],
    );
  }

  // Method to convert a Coordinator object to JSON map
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'fullName': fullName,
      'email': email,
      'mobile': mobile,
    };
  }
}

class ContractorDetails {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? mobile;
  final String? companyName;
  final String? workBookId;
  final bool? isApproved;
  final bool? isGustoApproved;
  final bool? isADPCompleted;
  final bool? isActive;
  final String? contractorType;

  ContractorDetails({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.mobile,
    this.companyName,
    this.workBookId,
    this.isApproved,
    this.isGustoApproved,
    this.isADPCompleted,
    this.isActive,
    this.contractorType,
  });

  factory ContractorDetails.fromJson(Map<String, dynamic> json) {
    return ContractorDetails(
      id: json['_id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      mobile: json['mobile'],
      companyName: json['companyName'],
      workBookId: json['workBookId'],
      isApproved: json['isApproved'],
      isGustoApproved: json['isGustoApproved'],
      isADPCompleted: json['isADPCompleted'],
      isActive: json['isActive'],
      contractorType: json['contractorType'],
    );
  }
}
