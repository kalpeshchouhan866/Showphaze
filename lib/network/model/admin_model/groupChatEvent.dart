// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:flutter/foundation.dart';
// THIS IS FOR DATA GETTING FROM GET ALL EVENTS API

class GroupchateventModel {
  final String eventId;
  final String eventName;
  final String eventStart;
  final String eventEnd;
   bool? doesChatRoomExist;
  final List<EventUsers> users;
  GroupchateventModel(
      {required this.eventId,
      required this.eventName,
      required this.users,
      required this.eventEnd,
        this.doesChatRoomExist,
      required this.eventStart});

  GroupchateventModel copyWith({
    String? eventId,
    String? eventName,
    String? eventEnd,
    String? eventStart,
    bool? doesChatRoomExist,
    List<EventUsers>? users,
  }) {
    return GroupchateventModel(
      eventId: eventId ?? this.eventId,
      eventName: eventName ?? this.eventName,
      users: users ?? this.users,
      eventEnd: eventEnd ?? this.eventEnd,
      eventStart: eventStart ?? this.eventStart,
      doesChatRoomExist: doesChatRoomExist ?? this.doesChatRoomExist
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'eventId': eventId,
      'eventName': eventName,
      'users': users.map((x) => x.toMap()).toList(),
      'eventStart': eventStart,
      'eventEnd': eventEnd,
      'doesChatRoomExist': doesChatRoomExist,
    };
  }

  factory GroupchateventModel.fromMap(Map<String, dynamic> map) {
    return GroupchateventModel(
      eventId: map['eventId'] as String,
      eventName: map['eventName'] as String,
      eventEnd: map['eventEnd'] as String,
      eventStart: map['eventStart'] as String,
      doesChatRoomExist: map['doesChatRoomExist'] as bool,
      users: List<EventUsers>.from(
        (map['users'] as List<dynamic>).map<EventUsers>(
          (x) => EventUsers.fromMap(x as Map<String, dynamic>),
        ),
      ),
    );
  }

  String toJson() => json.encode(toMap());

  factory GroupchateventModel.fromJson(String source) =>
      GroupchateventModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() =>
      'GroupchateventModel(eventId: $eventId, eventName: $eventName, users: $users)';

  @override
  bool operator ==(covariant GroupchateventModel other) {
    if (identical(this, other)) return true;

    return other.eventId == eventId &&
        other.eventName == eventName &&
        listEquals(other.users, users);
  }

  @override
  int get hashCode => eventId.hashCode ^ eventName.hashCode ^ users.hashCode;
}

class EventUsers {
  final String userId;
  final String name;
  final String email;
  final String userRole;
  EventUsers({
    required this.userId,
    required this.name,
    required this.email,
    required this.userRole,
  });

  EventUsers copyWith({
    String? userId,
    String? name,
    String? email,
    String? userRole,
  }) {
    return EventUsers(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      userRole: userRole ?? this.userRole,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'name': name,
      'email': email,
      'userRole': userRole,
    };
  }

  factory EventUsers.fromMap(Map<String, dynamic> map) {
    return EventUsers(
      userId: map['_id'] as String,
      name: map.containsKey('fullName')
          ? map['fullName'] as String
          : '${map['firstName'] ?? ''} ${map['lastName'] ?? ''}'.trim(),
      email: map['email'] ?? '',
      userRole: map['userRole'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory EventUsers.fromJson(String source) =>
      EventUsers.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'EventUsers(userId: $userId, name: $name, email: $email, userRole: $userRole)';
  }

  @override
  bool operator ==(covariant EventUsers other) {
    if (identical(this, other)) return true;

    return other.userId == userId &&
        other.name == name &&
        other.email == email &&
        other.userRole == userRole;
  }

  @override
  int get hashCode {
    return userId.hashCode ^ name.hashCode ^ email.hashCode ^ userRole.hashCode;
  }
}
