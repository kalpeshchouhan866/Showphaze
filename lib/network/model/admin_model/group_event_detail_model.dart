
class GroupEventDetailModel {
  final String? id;
  final String? groupName;
  final String? chatStatus;
  final String? eventName;
  final List<Participants>? participants;
  final bool? isEvent;
  final bool? isArchived;
  final DateTime? lastActivityAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? latestMessage;
  final DateTime? eventStart;
  final DateTime? eventEnd;

  GroupEventDetailModel({
     this.id,
     this.groupName,
     this.eventName,
     this.chatStatus,
     this.participants,
     this.isEvent,
     this.isArchived,
     this.lastActivityAt,
     this.createdAt,
     this.updatedAt,
     this.latestMessage,
    this.eventStart,
    this.eventEnd,
  });

  factory GroupEventDetailModel.fromJson(Map<String, dynamic> json) {
    return GroupEventDetailModel(
      id: json['_id'],
      groupName: json['groupName'],
      eventName: json['eventName'],
      chatStatus: json['chatStatus'],
      participants: (json['participants'] as List)
          .map((e) => Participants.fromJson(e))
          .toList(),
      isEvent: json['isEvent'],
      isArchived: json['isArchived'],
      lastActivityAt: DateTime.parse(json['lastActivityAt']),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      latestMessage: json['latestMessage'],
      eventStart: json['eventStart'] != null
          ? DateTime.parse(json['eventStart'])
          : null,
      eventEnd: json['eventEnd'] != null
          ? DateTime.parse(json['eventEnd'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'groupName': groupName,
      'eventName': eventName,
      'chatStatus': chatStatus,
      'participants': participants?.map((e) => e.toJson()).toList(),
      'isEvent': isEvent,
      'isArchived': isArchived,
      'lastActivityAt': lastActivityAt?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'latestMessage': latestMessage,
      'eventStart': eventStart?.toIso8601String(),
      'eventEnd': eventEnd?.toIso8601String(),
    };
  }
}

class Participants {
  final String? userId;
  final String? name;
  final String? email;
  final String? userRole;
  final bool? isInitiator;
  final String? id;
  final DateTime? participantAddedOn;
  final String? profileImage;

  Participants({
     this.userId,
     this.name,
     this.email,
     this.userRole,
     this.isInitiator,
     this.id,
     this.participantAddedOn,
    this.profileImage,
  });

  factory Participants.fromJson(Map<String, dynamic> json) {
    return Participants(
      userId: json['userId'],
      name: json['name'],
      email: json['email'],
      userRole: json['userRole'],
      isInitiator: json['isInitiator'],
      id: json['_id'],
      participantAddedOn: DateTime.parse(json['participantAddedOn']),
      profileImage: json['profileImage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'email': email,
      'userRole': userRole,
      'isInitiator': isInitiator,
      '_id': id,
      'participantAddedOn': participantAddedOn?.toIso8601String(),
      'profileImage': profileImage,
    };
  }
}
