class NotificationModel {
  String? sId;
  String? userId;
  String? notificationTitle;
  String? notificationDescription;
  bool? read;
  String? updatedDate;
  String? createdAt;
  String? updatedAt;
  int? iV;

  NotificationModel(
      {this.sId,
        this.userId,
        this.notificationTitle,
        this.notificationDescription,
        this.read,
        this.updatedDate,
        this.createdAt,
        this.updatedAt,
        this.iV});

  NotificationModel.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    userId = json['userId'];
    notificationTitle = json['notificationTitle'];
    notificationDescription = json['notificationDescription'];
    read = json['read'];
    updatedDate = json['updatedDate'];
    createdAt = json['sentDate'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['_id'] = sId;
    data['userId'] = userId;
    data['notificationTitle'] = notificationTitle;
    data['notificationDescription'] = notificationDescription;
    data['read'] = read;
    data['updatedDate'] = updatedDate;
    data['sentDate'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }
}
