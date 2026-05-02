// Update position_media_model.dart
class PositionMediaModel {
  String? sId;
  String? url;
  String? key;
  String? fileName;
  String? caption;
  String? date;
  String? time;
  FileUploadedBy? fileUploadedBy;
  bool? isDeleted;

  PositionMediaModel({
    this.sId,
    this.url,
    this.key,
    this.fileName,
    this.caption,
    this.date,
    this.time,
    this.fileUploadedBy,
    this.isDeleted,
  });

  factory PositionMediaModel.fromJson(Map<String, dynamic> json) {
    return PositionMediaModel(
      sId: json['_id'],
      url: json['url'],
      key: json['key'],
      fileName: json['fileName'],
      caption: json['caption'],
      date: json['date'],
      time: json['time'],
      fileUploadedBy: json['fileUploadedBy'] != null
          ? FileUploadedBy.fromJson(json['fileUploadedBy'])
          : null,
      isDeleted: json['isDeleted'],
    );
  }
}

class FileUploadedBy {
  String? userId;
  String? userRole;
  String? name;

  FileUploadedBy({
    this.userId,
    this.userRole,
    this.name,
  });

  factory FileUploadedBy.fromJson(Map<String, dynamic> json) {
    return FileUploadedBy(
      userId: json['userId'],
      userRole: json['userRole'],
      name: json['name'],
    );
  }
}

class PositionMediaResponse {
  List<PositionMediaModel>? data;
  List<ContractorModel>? contractors;
  List<EventModel>? eventsData;
  int? total;
  int? page;
  int? limit;

  PositionMediaResponse({
    this.data,
    this.contractors,
    this.eventsData,
    this.total,
    this.page,
    this.limit,
  });

  factory PositionMediaResponse.fromJson(Map<String, dynamic> json) {
    return PositionMediaResponse(
      data: json['data'] != null
          ? (json['data'] as List)
              .map((file) => PositionMediaModel.fromJson(file))
              .toList()
          : null,
      contractors: json['contractors'] != null
          ? (json['contractors'] as List)
              .map((contractor) => ContractorModel.fromJson(contractor))
              .toList()
          : null,
      eventsData: json['eventsData'] != null
          ? (json['eventsData'] as List)
              .map((event) => EventModel.fromJson(event))
              .toList()
          : null,
      total: json['totalCount'],
      page: json['currentPage'],
      limit: json['limit'],
    );
  }
}

class EventModel {
  String? sId;
  String? eventName;

  EventModel({
    this.sId,
    this.eventName,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      sId: json['_id'],
      eventName: json['eventName'],
    );
  }
}

class ContractorModel {
  String? sId;
  String? name;
  String? email;
  String? mobile;
  String? userRole;
  String? contractorType;
  String? preferredName;

  ContractorModel({
    this.sId,
    this.name,
    this.email,
    this.mobile,
    this.userRole,
    this.contractorType,
    this.preferredName,
  });

  // Display name with fallback
  String get displayName => preferredName ?? name ?? '';

  factory ContractorModel.fromJson(Map<String, dynamic> json) {
    return ContractorModel(
      sId: json['_id'],
      name: json['name'],
      email: json['email'],
      mobile: json['mobile'],
      userRole: json['userRole'],
      contractorType: json['contractorType'],
      preferredName: json['preferredName'],
    );
  }
}
