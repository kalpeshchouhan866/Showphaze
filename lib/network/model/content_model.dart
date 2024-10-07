class ContentModel {
  String? url;
  String? fileName;
  String? sId;
  String? uploadDate;

  ContentModel({this.url, this.fileName, this.sId, this.uploadDate});

  ContentModel.fromJson(Map<String, dynamic> json) {
    url = json['url'];
    fileName = json['fileName'];
    sId = json['_id'];
    uploadDate = json['uploadDate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['url'] = url;
    data['fileName'] = fileName;
    data['_id'] = sId;
    data['uploadDate'] = uploadDate;
    return data;
  }
}
