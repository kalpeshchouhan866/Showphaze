// To parse this JSON data, do
//
//     final notes = notesFromJson(jsonString);

import 'dart:convert';

OneToOneRoomModel notesFromJson(String str) =>
    OneToOneRoomModel.fromJson(json.decode(str));

String notesToJson(OneToOneRoomModel data) => json.encode(data.toJson());

class OneToOneRoomModel {
  final String? message;
  final int? status;
  final bool? success;
  final List<NotesMessages>? data;

  OneToOneRoomModel({
    this.message,
    this.status,
    this.success,
    this.data,
  });

  factory OneToOneRoomModel.fromJson(Map<String, dynamic> json) =>
      OneToOneRoomModel(
        message: json["message"],
        status: json["status"],
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<NotesMessages>.from(
                json["data"]!.map((x) => NotesMessages.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "status": status,
        "success": success,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class NotesMessages {
  final String? id;
  // final String? senderId;
  final String? chatId;
  final String? eventId;
  final List<AssigneeId>? assigneeId;
  final List<ReceiversId>? receiversId;
  final bool? isDeleted;
  final bool? isEdited;
  final bool? isParentNote;

  final String? content;
  final String? notePostedAt;
  final Sender? sender;
  final bool? isResolved;
  final bool? isVisibleToClient;
  final bool? emailSentToAssignee;
  final List<Sender>? receivers;
  final List<Sender>? assignees;

  NotesMessages({
    this.id,
    // this.senderId,
    this.chatId,
    this.eventId,
    this.assigneeId,
    this.receiversId,
    this.content,
    this.isDeleted,
    this.isEdited,
    this.isParentNote,
    this.notePostedAt,
    this.sender,
    this.isResolved,
    this.isVisibleToClient,
    this.emailSentToAssignee,
    this.receivers,
    this.assignees,
  });

  // copyWith method to create a new instance with updated fields
  NotesMessages copyWith({
    String? id,
    String? senderId,
    String? eventId,
    String? chatId,
    List<AssigneeId>? assigneeId,
    List<ReceiversId>? receiversId,
    String? content,
    bool? isDeleted,
    bool? isEdited,
    bool? isParentNote,
    String? notePostedAt,
    Sender? sender,
    bool? isResolved,
    bool? isVisibleToClient,
    bool? emailSentToAssignee,
    List<Sender>? receivers,
    List<Sender>? assignees,
  }) {
    return NotesMessages(
      id: id ?? this.id,
      // senderId: senderId ?? this.senderId,
      chatId: chatId ?? this.chatId,
      eventId: eventId ?? this.eventId,
      assigneeId: assigneeId ?? this.assigneeId,
      receiversId: receiversId ?? this.receiversId,
      content: content ?? this.content,
      isDeleted: isDeleted ?? this.isDeleted,
      isEdited: isEdited ?? this.isEdited,
      isParentNote: isParentNote ?? this.isParentNote,
      notePostedAt: notePostedAt ?? this.notePostedAt,
      sender: sender ?? this.sender,
      isResolved: isResolved ?? this.isResolved,
      isVisibleToClient: isVisibleToClient ?? this.isVisibleToClient,
      emailSentToAssignee: emailSentToAssignee ?? this.emailSentToAssignee,
      receivers: receivers ?? this.receivers,
      assignees: assignees ?? this.assignees,
    );
  }

  factory NotesMessages.fromJson(Map<String, dynamic> json) => NotesMessages(
        id: json["_id"],
        // senderId: json["senderId"],
        chatId: json["chatId"]!,
        eventId: json["eventId"],
        assigneeId: json["assigneeId"] == null
            ? []
            : List<AssigneeId>.from(
                json["assigneeId"]!.map((x) => AssigneeId.fromJson(x))),
        receiversId: json["receiversId"] == null
            ? []
            : List<ReceiversId>.from(
                json["receiversId"]!.map((x) => ReceiversId.fromJson(x))),
        content: json["content"],
        isDeleted: json["isDeleted"],
        isEdited: json["isEdited"],
        isParentNote: json["isParentNote"],
        notePostedAt:
            json["notePostedAt"] == null ? null : json["notePostedAt"],
        sender: json["sender"] == null ? null : Sender.fromJson(json["sender"]),
        isResolved: json["isResolved"],
        isVisibleToClient: json["isVisibleToClient"],
        emailSentToAssignee: json["emailSentToAssignee"],
        receivers: json["receivers"] == null
            ? []
            : List<Sender>.from(
                json["receivers"]?.map((x) => Sender.fromJson(x))),
        assignees: json["assignees"] == null
            ? []
            : List<Sender>.from(
                json["assignees"]?.map((x) => Sender.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        // "senderId": senderId,
        "chatId": chatId,
        "assigneeId": assigneeId == null
            ? []
            : List<dynamic>.from(assigneeId!.map((x) => x.toJson())),
        "receiversId": receiversId == null
            ? []
            : List<dynamic>.from(receiversId!.map((x) => x.toJson())),
        "content": content,
        "isDeleted": isDeleted,
        "isEdited": isEdited,
        "isParentNote": isParentNote,
        "notePostedAt": notePostedAt,
        "sender": sender?.toJson(),
        "isResolved": isResolved,
        "isVisibleToClient": isVisibleToClient,
        "emailSentToAssignee": emailSentToAssignee,
        "receivers": receivers == null
            ? []
            : List<dynamic>.from(receivers!.map((x) => x.toJson())),
        "assignees": assignees == null
            ? []
            : List<dynamic>.from(assignees!.map((x) => x.toJson())),
      };
}

class Sender {
  final String? id;
  final String? fullName;
  final String? profileImage;
  final UserRole? userRole;

  Sender({
    this.id,
    this.fullName,
    this.profileImage,
    this.userRole,
  });

  factory Sender.fromJson(Map<String, dynamic> json) => Sender(
        id: json["id"] ?? json["_id"],
        fullName: json["fullName"] ?? json["name"] ?? "",
        profileImage: json["profileImage"],
        userRole: userRoleValues.map[json["userRole"]],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "fullName": fullName,
        "profileImage": profileImage,
        "userRole": userRoleValues.reverse[userRole],
      };
}

enum UserRole { ADMIN, CLIENT, SUPER_ADMIN, COORDINATOR, CONTRACTOR,FREELANCE_EC}

final userRoleValues = EnumValues({
  "admin": UserRole.ADMIN,
  "client": UserRole.CLIENT,
  "superAdmin": UserRole.SUPER_ADMIN,
  "coordinator": UserRole.COORDINATOR,
  "contractor": UserRole.CONTRACTOR
});

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}

class AssigneeId {
  final String? userId;
  final String? id;

  AssigneeId({
    this.userId,
    this.id,
  });

  AssigneeId copyWith({
    String? userId,
    String? id,
  }) =>
      AssigneeId(
        userId: userId ?? this.userId,
        id: id ?? this.id,
      );

  factory AssigneeId.fromJson(Map<String, dynamic> json) => AssigneeId(
        userId: json["userId"],
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "userId": userId,
        "_id": id,
      };
}

class ReceiversId {
  final String? receiversIdId;
  final bool? isRead;
  final int? unreadMsgCount;
  final int? unreadAssignMsgCount;
  final bool? isSender;
  final String? id;

  ReceiversId({
    this.receiversIdId,
    this.isRead,
    this.unreadMsgCount,
    this.unreadAssignMsgCount,
    this.isSender,
    this.id,
  });

  ReceiversId copyWith({
    String? receiversIdId,
    bool? isRead,
    int? unreadMsgCount,
    int? unreadAssignMsgCount,
    bool? isSender,
    String? id,
  }) =>
      ReceiversId(
        receiversIdId: receiversIdId ?? this.receiversIdId,
        isRead: isRead ?? this.isRead,
        unreadMsgCount: unreadMsgCount ?? this.unreadMsgCount,
        unreadAssignMsgCount: unreadAssignMsgCount ?? this.unreadAssignMsgCount,
        isSender: isSender ?? this.isSender,
        id: id ?? this.id,
      );

  factory ReceiversId.fromJson(Map<String, dynamic> json) => ReceiversId(
        receiversIdId: json["id"],
        isRead: json["isRead"],
        unreadMsgCount: json["unreadMsgCount"],
        unreadAssignMsgCount: json["unreadAssignMsgCount"],
        isSender: json["isSender"],
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "id": receiversIdId,
        "isRead": isRead,
        "unreadMsgCount": unreadMsgCount,
        "unreadAssignMsgCount": unreadAssignMsgCount,
        "isSender": isSender,
        "_id": id,
      };
}
