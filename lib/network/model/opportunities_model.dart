class OpportunitiesModel {
  String? sId;
  String? firstName;
  String? lastName;
  String? email;
  String? mobile;
  String? companyName;
  String? contractorId;
  String? updatedDate;
  Response? response;
  String? positionId;
  String? positionName;
  String? startDate;
  String? timeIn;
  String? timeEnd;
  String? complexity;
  String? attire;
  String? info;
  String? comments;
  String? location;
  String? opportunityId;

  OpportunitiesModel(
      {this.sId,
      this.firstName,
      this.lastName,
      this.email,
      this.mobile,
      this.companyName,
      this.contractorId,
      this.updatedDate,
      this.response,
      this.positionId,
      this.positionName,
      this.startDate,
      this.timeIn,
      this.timeEnd,
      this.complexity,
      this.attire,
      this.info,
      this.comments,
      this.location,
      this.opportunityId});

  OpportunitiesModel.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    email = json['email'];
    mobile = json['mobile'];
    companyName = json['companyName'];
    contractorId = json['contractorId'];
    updatedDate = json['updatedDate'];
    response =
        json['response'] != null ? Response.fromJson(json['response']) : null;
    positionId = json['positionId'];
    positionName = json['positionName'];
    startDate = json['startDate'];
    timeIn = json['timeIn'];
    timeEnd = json['timeEnd'];
    complexity = json['complexity'];
    attire = json['attire'];
    info = json['info'];
    comments = json['comments'];
    location = json['location'];
    opportunityId = json['opportunityId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['email'] = email;
    data['mobile'] = mobile;
    data['companyName'] = companyName;
    data['contractorId'] = contractorId;
    data['updatedDate'] = updatedDate;
    if (response != null) {
      data['response'] = response!.toJson();
    }
    data['positionId'] = positionId;
    data['positionName'] = positionName;
    data['startDate'] = startDate;
    data['timeIn'] = timeIn;
    data['timeEnd'] = timeEnd;
    data['complexity'] = complexity;
    data['attire'] = attire;
    data['info'] = info;
    data['comments'] = comments;
    data['location'] = location;
    data['opportunityId'] = opportunityId;
    return data;
  }
}

class Response {
  bool? pending;
  bool? applied;
  bool? declined;

  Response({this.pending, this.applied, this.declined});

  Response.fromJson(Map<String, dynamic> json) {
    pending = json['pending'];
    applied = json['applied'];
    declined = json['declined'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['pending'] = pending;
    data['applied'] = applied;
    data['declined'] = declined;
    return data;
  }
}
