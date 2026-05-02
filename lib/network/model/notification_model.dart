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
  String? notificationType;
  String? senderId;
  String? senderName;
  String? category; // Chat, Event, etc.
  String? chatId; // For chat notifications
  Map<String, dynamic>? additionalData; // For any extra data

  NotificationModel(
      {this.sId,
      this.userId,
      this.notificationTitle,
      this.notificationDescription,
      this.read,
      this.updatedDate,
      this.createdAt,
      this.updatedAt,
      this.iV,
      this.notificationType,
      this.senderId,
      this.senderName,
      this.category,
      this.chatId,
      this.additionalData});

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
    notificationType = json['notificationType'];
    senderId = json['senderId'];
    senderName = json['senderName'];
    category = json['category'];
    chatId = json['chatId'];
    additionalData = json['additionalData'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['userId'] = userId;
    data['notificationTitle'] = notificationTitle;
    data['notificationDescription'] = notificationDescription;
    data['read'] = read;
    data['updatedDate'] = updatedDate;
    data['sentDate'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    data['notificationType'] = notificationType;
    data['senderId'] = senderId;
    data['senderName'] = senderName;
    data['category'] = category;
    data['chatId'] = chatId;
    data['additionalData'] = additionalData;
    return data;
  }
}
