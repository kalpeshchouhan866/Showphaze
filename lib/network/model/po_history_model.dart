import 'package:showphaze/network/model/new_request_details_position_list.dart';

class POHistoryModel {
  String? poId;
  String? poStatus;
  double? grandTotal;
  String? createdAt;
  String? clientName;
  ContractorDetailsModel? contractorDetails;
  EventDetails? eventDetails;
  List<PositionsDetails>? positions;
  PoGeneratedBy? poGeneratedBy;
  List<PoStatusTimestamps>? poStatusTimestamps;
  String? poNumber;

  POHistoryModel(
      {this.poId,
      this.poStatus,
      this.grandTotal,
      this.createdAt,
      this.clientName,
      this.contractorDetails,
      this.eventDetails,
      this.positions,
      this.poGeneratedBy,
      this.poStatusTimestamps,
      this.poNumber});

  POHistoryModel.fromJson(Map<String, dynamic> json) {
    poId = json['poId'];
    poStatus = json['poStatus'];
    grandTotal = json['grandTotal'] != null
        ? double.tryParse(json['grandTotal'].toString())
        : null;
    createdAt = json['createdAt'];
    clientName = json['clientName'];
    contractorDetails = json['contractorDetails'] != null
        ? ContractorDetailsModel.fromJson(json['contractorDetails'])
        : null;
    eventDetails = json['eventDetails'] != null
        ? EventDetails.fromJson(json['eventDetails'])
        : null;
    if (json['positions'] != null) {
      positions = <PositionsDetails>[];
      json['positions'].forEach((v) {
        positions!.add(PositionsDetails.fromJson(v));
      });
    }
    poGeneratedBy = json['POGeneratedBy'] != null
        ? PoGeneratedBy.fromJson(json['POGeneratedBy'])
        : null;
    if (json['poStatusTimestamps'] != null) {
      poStatusTimestamps = <PoStatusTimestamps>[];
      json['poStatusTimestamps'].forEach((v) {
        poStatusTimestamps!.add(PoStatusTimestamps.fromJson(v));
      });
    }
    poNumber = json['PONumber'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['poId'] = poId;
    data['poStatus'] = poStatus;
    data['grandTotal'] = grandTotal;
    data['createdAt'] = createdAt;
    data['clientName'] = clientName;
    if (contractorDetails != null) {
      data['contractorDetails'] = contractorDetails!.toJson();
    }
    if (eventDetails != null) {
      data['eventDetails'] = eventDetails!.toJson();
    }
    if (positions != null) {
      data['positions'] = positions!.map((v) => v.toJson()).toList();
    }
    if (poGeneratedBy != null) {
      data['POGeneratedBy'] = poGeneratedBy!.toJson();
    }
    if (poStatusTimestamps != null) {
      data['poStatusTimestamps'] =
          poStatusTimestamps!.map((v) => v.toJson()).toList();
    }
    data['PONumber'] = poNumber;
    return data;
  }
}

class ContractorDetailsModel {
  String? id;
  String? contractorName;
  String? email;
  String? mobile;
  bool? isApproved;
  bool? isGustoApproved;
  String? gustoApprovedOn;
  List<String>? coordinatorName;
  String? contractorType;
  // companyName can be null

  ContractorDetailsModel(
      {this.id,
      this.contractorName,
      this.email,
      this.mobile,
      this.isApproved,
      this.isGustoApproved,
      this.gustoApprovedOn,
      this.coordinatorName,
      this.contractorType});

  ContractorDetailsModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    contractorName = json['contractorName'];
    email = json['email'];
    mobile = json['mobile'];
    isApproved = json['isApproved'];
    isGustoApproved = json['isGustoApproved'];
    gustoApprovedOn = json['gustoApprovedOn'];
    if (json['coordinatorName'] != null) {
      coordinatorName = json['coordinatorName'].cast<String>();
    }
    contractorType = json['contractorType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['contractorName'] = contractorName;
    data['email'] = email;
    data['mobile'] = mobile;
    data['isApproved'] = isApproved;
    data['isGustoApproved'] = isGustoApproved;
    data['gustoApprovedOn'] = gustoApprovedOn;
    data['coordinatorName'] = coordinatorName;
    data['contractorType'] = contractorType;
    return data;
  }
}

class EventDetails {
  String? id;
  String? eventName;
  String? eventVenue;

  EventDetails({this.id, this.eventName, this.eventVenue});

  EventDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    eventName = json['eventName'];
    eventVenue = json['eventVenue'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['eventName'] = eventName;
    data['eventVenue'] = eventVenue;
    return data;
  }
}

class PoGeneratedBy {
  String? userRole;
  String? name;

  PoGeneratedBy({this.userRole, this.name});

  PoGeneratedBy.fromJson(Map<String, dynamic> json) {
    userRole = json['userRole'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['userRole'] = userRole;
    data['name'] = name;
    return data;
  }
}

class PoStatusTimestamps {
  String? status;
  String? updatedAt;
  String? actionById;
  String? sId;

  PoStatusTimestamps({this.status, this.updatedAt, this.actionById, this.sId});

  PoStatusTimestamps.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    updatedAt = json['updatedAt'];
    actionById = json['actionById'];
    sId = json['_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['updatedAt'] = updatedAt;
    data['actionById'] = actionById;
    data['_id'] = sId;
    return data;
  }
}
