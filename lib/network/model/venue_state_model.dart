class VenueStateModel {
  final String? id;
  final String? venueState;

  VenueStateModel({ this.id, this.venueState});

  factory VenueStateModel.fromJson(Map<String, dynamic> json) {
    return VenueStateModel(
      id: json['_id'],
      venueState: json['venueState'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'venueState': venueState,
    };
  }
}
