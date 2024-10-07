class Event {
  final String id;
  final String eventName;
  final DateTime eventStart;
  final DateTime eventEnd;
  final String? clientName;

  Event({
    required this.id,
    required this.eventName,
    required this.eventStart,
    required this.eventEnd,
    this.clientName,
  });

  // Factory method to create an Event instance from JSON
  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as String,
      eventName: json['eventName'] as String,
      eventStart: DateTime.parse(json['eventStart'] as String),
      eventEnd: DateTime.parse(json['eventEnd'] as String),
      clientName: json['clientName'] as String?,
    );
  }

  // Method to convert an Event instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventName': eventName,
      'eventStart': eventStart.toIso8601String(),
      'eventEnd': eventEnd.toIso8601String(),
      'clientName': clientName,
    };
  }
}