class GroupMessages {
  String? id;
  ChatId? chatId;
  String? parentId;
  String? postId;
  String? senderId;
  List<ReceiversId>? receiversId;
  String? content;
  bool? isDeleted;
  List<GroupMessages>? replies;
  int? replyCount;
  List<PostDetails>? postDetails;
  String? timestamp;
  String? userName;
  String? email;
  String? userRole;
  String? profileImage;
  String? createdAt;
  String? updatedAt;

  GroupMessages({
    this.id,
    this.chatId,
    this.parentId,
    this.postId,
    this.senderId,
    this.receiversId,
    this.content,
    this.isDeleted,
    this.replies,
    this.replyCount,
    this.postDetails,
    this.timestamp,
    this.profileImage,
    this.userName,
    this.email,
    this.userRole,
    this.createdAt,
    this.updatedAt,
  });

  factory GroupMessages.fromJson(Map<String, dynamic> json) {
    return GroupMessages(
      id: json['_id'],
      chatId: json['chatId'] is Map<String, dynamic>
          ? ChatId.fromJson(json['chatId'])
          : null,
      parentId: json['parentId'],
      postId: json['postId'],
      senderId: json['senderId'],
      receiversId: json['receiversId'] is List
          ? (json['receiversId'] as List)
              .map((e) =>
                  e is Map<String, dynamic> ? ReceiversId.fromJson(e) : null)
              .where((e) => e != null)
              .cast<ReceiversId>()
              .toList()
          : null,
      content: json['content'],
      isDeleted: json['isDeleted'],
      replies: json['replies'] is List
          ? (json['replies'] as List)
              .map((e) =>
                  e is Map<String, dynamic> ? GroupMessages.fromJson(e) : null)
              .where((e) => e != null)
              .cast<GroupMessages>()
              .toList()
          : null,
      replyCount: json['replyCount'],
      postDetails: json['postDetails'] is List
          ? (json['postDetails'] as List)
              .map((e) =>
                  e is Map<String, dynamic> ? PostDetails.fromJson(e) : null)
              .where((e) => e != null)
              .cast<PostDetails>()
              .toList()
          : null,
      timestamp: json['timestamp'],
      userName: json['userName'],
      profileImage: json['profileImage'],
      email: json['email'],
      userRole: json['userRole'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }
}

class ChatId {
  String? id;
  EventId? eventId;
  String? eventName;
  String? chatStatus;
  List<Participants>? participants;
  bool? isEvent;
  bool? isArchived;
  List<dynamic>? deletedParticipants;
  String? lastActivityAt;
  String? createdAt;
  String? updatedAt;
  int? v;

  ChatId({
    this.id,
    this.eventId,
    this.eventName,
    this.chatStatus,
    this.participants,
    this.isEvent,
    this.isArchived,
    this.deletedParticipants,
    this.lastActivityAt,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory ChatId.fromJson(Map<String, dynamic> json) {
    return ChatId(
      id: json['_id'],
      eventId: json['eventId'] is Map<String, dynamic>
          ? EventId.fromJson(json['eventId'])
          : null,
      eventName: json['eventName'],
      chatStatus: json['chatStatus'],
      participants: json['participants'] is List
          ? (json['participants'] as List)
              .map((e) =>
                  e is Map<String, dynamic> ? Participants.fromJson(e) : null)
              .where((e) => e != null)
              .cast<Participants>()
              .toList()
          : null,
      isEvent: json['isEvent'],
      isArchived: json['isArchived'],
      deletedParticipants: json['deletedParticipants'],
      lastActivityAt: json['lastActivityAt'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      v: json['__v'],
    );
  }
}

class EventId {
  String? id;
  String? eventStart;
  String? eventEnd;

  EventId({
    this.id,
    this.eventStart,
    this.eventEnd,
  });

  factory EventId.fromJson(Map<String, dynamic> json) {
    return EventId(
      id: json['_id'],
      eventStart: json['eventStart'],
      eventEnd: json['eventEnd'],
    );
  }
}

class Participants {
  String? userId;
  String? name;
  String? email;
  String? userRole;
  String? profileImage;
  bool? isInitiator;
  bool? isDeleted;
  bool? isOnline;
  String? id;
  String? participantAddedOn;

  Participants({
    this.userId,
    this.name,
    this.email,
    this.userRole,
    this.profileImage,
    this.isInitiator,
    this.isDeleted,
    this.isOnline,
    this.id,
    this.participantAddedOn,
  });

  factory Participants.fromJson(Map<String, dynamic> json) {
    return Participants(
      userId: json['userId'],
      name: json['name'],
      email: json['email'],
      userRole: json['userRole'],
      profileImage: json['profileImage'],
      isInitiator: json['isInitiator'],
      isDeleted: json['isDeleted'],
      isOnline: json['isOnline'],
      id: json['_id'],
      participantAddedOn: json['participantAddedOn'],
    );
  }
}

class ReceiversId {
  String? id;
  bool? isRead;
  int? unreadMsgCount;
  String? receiverId;

  ReceiversId({
    this.id,
    this.isRead,
    this.unreadMsgCount,
    this.receiverId,
  });

  factory ReceiversId.fromJson(Map<String, dynamic> json) {
    return ReceiversId(
      id: json['id'],
      isRead: json['isRead'],
      unreadMsgCount: json['unreadMsgCount'],
      receiverId: json['_id'],
    );
  }
}

class PostDetails {
  String? createdBy;
  String? email;
  String? userRole;
  String? postDetailsId;
  String? profileImage;
  String? createdAt;
  String? updatedAt;

  PostDetails({
    this.createdBy,
    this.email,
    this.userRole,
    this.postDetailsId,
    this.profileImage,
    this.createdAt,
    this.updatedAt,
  });

  factory PostDetails.fromJson(Map<String, dynamic> json) {
    return PostDetails(
      createdBy: json['createdBy'],
      email: json['email'],
      userRole: json['userRole'],
      profileImage: json['profileImage'],
      postDetailsId: json['_id'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
    );
  }
}
