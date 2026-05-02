class NotesPositionsResponse {
  final bool success;
  final List<NotesPosition> positions;

  NotesPositionsResponse({
    required this.success,
    required this.positions,
  });

  factory NotesPositionsResponse.fromJson(Map<String, dynamic> json) {
    return NotesPositionsResponse(
      success: json['success'] ?? false,
      positions: (json['data']?['positions'] as List<dynamic>?)
              ?.map((e) => NotesPosition.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class NotesPosition {
  final String eventId;
  final String id;
  final String sessionId;
  final String startDate;
  final String positionName;
  final int unreadMsgCount;
  final int unreadAssignMsgCount;
  final String? lastActivityAt;

  NotesPosition({
    required this.eventId,
    required this.id,
    required this.sessionId,
    required this.startDate,
    required this.positionName,
    required this.unreadMsgCount,
    required this.unreadAssignMsgCount,
    this.lastActivityAt,
  });

  factory NotesPosition.fromJson(Map<String, dynamic> json) {
    return NotesPosition(
      eventId: json['eventId'] ?? '',
      id: json['Id'] ?? '',
      sessionId: json['sessionId'] ?? '',
      startDate: json['startDate'] ?? '',
      positionName: json['positionName'] ?? '',
      unreadMsgCount: json['unreadMsgCount'] ?? 0,
      unreadAssignMsgCount: json['unreadAssignMsgCount'] ?? 0,
      lastActivityAt:
          json['lastActivityAt'] != null ? json['lastActivityAt'] : null,
    );
  }
}
