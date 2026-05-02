class AgreementDocumentModel {
  String? title;
  String? type;
  String? matchToKey;
  String? contractorType;
  String? updatedOn;
  String? url;

  AgreementDocumentModel({
    this.title,
    this.type,
    this.matchToKey,
    this.contractorType,
    this.updatedOn,
    this.url,
  });

  AgreementDocumentModel.fromJson(Map<String, dynamic> json) {
    title = json['title'];
    type = json['type'];
    matchToKey = json['matchToKey'];
    contractorType = json['contractorType'];
    updatedOn = json['updatedOn'];
    url = json['url'];
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'type': type,
      'matchToKey': matchToKey,
      'contractorType': contractorType,
      'updatedOn': updatedOn,
      'url': url,
    };
  }
}
