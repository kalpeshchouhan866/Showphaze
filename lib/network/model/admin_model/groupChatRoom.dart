// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';


//This is the data we are getting for *getGroupChatRooms* api

//IF IT IS A CUSTOM GROUP THEN WE USE THE KEY *groupName* instead of eventName

class GroupChatRoomModel {
   String? id;
   String? eventId;
   String? eventName;
   String? chatStatus;
   List<Participant>? participants;
   List<Participant>? deletedParticipants;
   bool? isEvent;
   bool? isArchived;
   DateTime? lastActivityAt;
   DateTime? createdAt;
   DateTime? updatedAt;
   String? latestMessage;
   DateTime? eventStart;
   DateTime? eventEnd;

  GroupChatRoomModel({
     this.id,
     this.eventId,
     this.eventName,
     this.chatStatus,
     this.participants,
    this.deletedParticipants,
     this.isEvent,
     this.isArchived,
     this.lastActivityAt,
     this.createdAt,
     this.updatedAt,
     this.latestMessage,
     this.eventStart,
     this.eventEnd,
  });

  // Factory constructor for parsing API response
  factory GroupChatRoomModel.fromJson(Map<String, dynamic> json) {
    return GroupChatRoomModel(
      id: json['_id'] as String? ?? '', // Default value
      eventId: json['eventId'] as String? ?? '', // Default value
      eventName:
          json['eventName'] as String? ?? json['groupName'], // Default value
      chatStatus: json['chatStatus'] as String? ?? 'unknown', // Default value
      participants: (json['participants'] as List<dynamic>?)
              ?.map((p) => Participant.fromJson(p))
              .toList() ??
          [],
      deletedParticipants: (json['deletedParticipants'] as List<dynamic>?)
              ?.map((p) => Participant.fromJson(p))
              .toList() ??
          [], // Default to empty list
      isEvent: json['isEvent'] as bool? ?? false, // Default value
      isArchived: json['isArchived'] as bool? ?? false, // Default value
      lastActivityAt: DateTime.tryParse(json['lastActivityAt'] ?? '') ??
          DateTime.now(), // Default to current date
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ??
          DateTime.now(), // Default to current date
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ??
          DateTime.now(), // Default to current date
      latestMessage: json['latestMessage'] as String? ??
          'No messages yet', // Default value
      eventStart: DateTime.tryParse(json['eventStart'] ?? '') ??
          DateTime.now(), // Default to current date
      eventEnd: DateTime.tryParse(json['eventEnd'] ?? '') ??
          DateTime.now(), // Default to current date
    );
  }
}

class Participant {
   String? userId;
   String? name;
   String? email;
   String? userRole;
   String? profileImage;
   int? unreadMsgCount;
   bool? isInitiator;

  Participant({
     this.userId,
     this.name,
     this.email,
     this.userRole,
     this.profileImage,
     this.isInitiator,
    this.unreadMsgCount
  });

  factory Participant.fromJson(Map<String, dynamic> json) {
    return Participant(
      userId: json['userId'] as String? ?? json['_id'] as String? ?? '',
      name: json['name'] as String? ??
          json['fullName'] as String? ??
          '', // Default value
      email:
          json['email'] as String? ?? 'no-email@example.com', // Default value
      userRole: json['userRole'] as String? ?? 'member',
      unreadMsgCount: json['unreadMsgCount'] ,
      profileImage: json['profileImage'] as String? ?? '', // Default value
      isInitiator: json['isInitiator'] as bool? ?? false, // Default value
    );
  }

  Participant copyWith({
    String? userId,
    String? name,
    String? email,
    String? userRole,
    String? profileImage,
    bool? isInitiator,
    int? unreadMsgCount
  }) {
    return Participant(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      userRole: userRole ?? this.userRole,
      profileImage: profileImage ?? this.profileImage,
      isInitiator: isInitiator ?? this.isInitiator,
      unreadMsgCount: unreadMsgCount ?? this.unreadMsgCount
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'name': name,
      'email': email,
      'userRole': userRole,
      'unreadMsgCount':unreadMsgCount
    };
  }

  factory Participant.fromMap(Map<String, dynamic> map) {
    return Participant(
      userId: map['userId'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      userRole: map['userRole'] as String,
      profileImage: map['profileImage'] as String,
      isInitiator: map['isInitiator'] as bool,
      unreadMsgCount: map['unreadMsgCount'] as int
    );
  }

  String toJson() => json.encode(toMap());

  @override
  String toString() {
    return 'Participant(userId: $userId, name: $name, email: $email, userRole: $userRole, profileImage: $profileImage, isInitiator: $isInitiator)';
  }

  @override
  bool operator ==(covariant Participant other) {
    if (identical(this, other)) return true;

    return other.userId == userId &&
        other.name == name &&
        other.email == email &&
        other.userRole == userRole &&
        other.profileImage == profileImage &&
        other.isInitiator == isInitiator;
  }

  @override
  int get hashCode {
    return userId.hashCode ^
        name.hashCode ^
        email.hashCode ^
        userRole.hashCode ^
        profileImage.hashCode ^
        isInitiator.hashCode;
  }
}
