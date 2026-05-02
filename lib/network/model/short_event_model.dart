class ShortEventModel {
  final String? id;
  final String? eventName;
  final String? venueState;

  ShortEventModel({
     this.id,
     this.eventName,
     this.venueState,
  });

  factory ShortEventModel.fromJson(Map<String, dynamic> json) {
    return ShortEventModel(
      id: json['_id'] ?? '',
      eventName: json['eventName'] ?? '',
      venueState: json['venueState'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'eventName': eventName,
      'venueState': venueState,
    };
  }
}
