// one_to_one_chat.dart

import 'dart:convert';

// Chat Model
class OneToOneChat {
  String? id;
  List<OneToOneChatParticipant>? participants;
  String? content;
  String? chatStatus;
  DateTime? lastActivityAt;
  DateTime? createdAt;
  DateTime? updatedAt;
  OneToOneMessage? latestMessage;

  OneToOneChat({
    this.id,
    this.participants,
    this.content,
    this.chatStatus,
    this.lastActivityAt,
    this.createdAt,
    this.updatedAt,
    this.latestMessage,
  });

  factory OneToOneChat.fromJson(Map<String, dynamic> json) {
    return OneToOneChat(
      id: json['_id'],
      participants: json['participants'] != null
          ? (json['participants'] as List)
              .map((p) => OneToOneChatParticipant.fromJson(p))
              .toList()
          : null,
      content: json['content'],
      chatStatus: json['chatStatus'],
      lastActivityAt: DateTime.tryParse(json['lastActivityAt'] ?? '') ??
          DateTime.now(), // Handle null or invalid string
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ??
          DateTime.now(), // Handle null or invalid string
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ??
          DateTime.now(), // Handle null or invalid string
      latestMessage: json['latestMessage'] != null
          ? OneToOneMessage.fromJson(json['latestMessage'])
          : null,
    );
  }
}

// Participant Model
class OneToOneChatParticipant {
  String? userId;
  String? name;
  String? userRole; // Optional field
  bool? isInitiator;
  int? unreadMsgCount;
  String? profileImage; // Optional field

  OneToOneChatParticipant({
    this.userId,
    this.name,
    this.userRole,
    this.isInitiator,
    this.unreadMsgCount,
    this.profileImage,
  });

  factory OneToOneChatParticipant.fromJson(Map<String, dynamic> json) {
    return OneToOneChatParticipant(
      userId: json['userId'],
      name: json['name'],
      userRole: json['userRole'], // It might be missing, so nullable
      isInitiator: json['isInitiator'],
      unreadMsgCount: json['unreadMsgCount'],
      profileImage: json['profileImage'],
    );
  }
}

// Message Model
class OneToOneMessage {
  String? id;
  String? chatId;
  String? senderId;
  List<OneToOneMessageReceiver>? receiversId;
  String? content;
  bool? isDeleted;
  bool? isEdited;
  DateTime? timestamp;
  DateTime? lastActivityAt;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? userRole;

  OneToOneMessage({
    this.id,
    this.chatId,
    this.senderId,
    this.receiversId,
    this.content,
    this.isDeleted,
    this.isEdited,
    this.timestamp,
    this.lastActivityAt,
    this.createdAt,
    this.updatedAt,
    this.userRole,
  });
  factory OneToOneMessage.fromJson(Map<String, dynamic> json) {
    return OneToOneMessage(
      id: json['_id'],
      chatId: json['chatId'],
      senderId: json['senderId'],
      receiversId: json['receiversId'] != null
          ? (json['receiversId'] as List)
              .map((r) => OneToOneMessageReceiver.fromJson(r))
              .toList()
          : null,
      content: json['content'],
      isDeleted: json['isDeleted'],
      isEdited: json['isEdited'],
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ??
          DateTime.now(), // Handle null or invalid string
      lastActivityAt: DateTime.tryParse(json['lastActivityAt'] ?? '') ??
          DateTime.now(), // Handle null or invalid string
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ??
          DateTime.now(), // Handle null or invalid string
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ??
          DateTime.now(), // Handle null or invalid string
      userRole: json['userRole'] ?? 'No UserRole',
    );
  }
}

// Receiver Model
class OneToOneMessageReceiver {
  String? id;
  bool? isRead;
  int? unreadMsgCount;

  OneToOneMessageReceiver({
    this.id,
    this.isRead,
    this.unreadMsgCount,
  });

  factory OneToOneMessageReceiver.fromJson(Map<String, dynamic> json) {
    return OneToOneMessageReceiver(
      id: json['id'],
      isRead: json['isRead'],
      unreadMsgCount: json['unreadMsgCount'],
    );
  }
}

// Parsing the list of chats from the API response
List<OneToOneChat> parseChats(String responseBody) {
  final parsed = jsonDecode(responseBody)['data'] as List;
  return parsed.map((json) => OneToOneChat.fromJson(json)).toList();
}
