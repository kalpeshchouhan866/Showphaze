class PreBookContractorModel {
  final String? id;
  final List<Booking>? bookings;

  PreBookContractorModel({
    this.id,
    this.bookings,
  });

  factory PreBookContractorModel.fromJson(Map<String, dynamic> json) {
    return PreBookContractorModel(
      id: json['_id'] as String?,
      bookings: (json['bookings'] as List<dynamic>?)
          ?.map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'bookings': bookings?.map((e) => e.toJson()).toList(),
    };
  }
}

class Booking {
  final String? id;
  final String? referenceId;
  final String? date;
  final String? comment;
  final String? holdDownShift;
  final String? createdAt;
  final ContractorDetails? contractorDetails;
  final BookedByDetails? bookedByDetails;

  Booking({
    this.id,
    this.referenceId,
    this.date,
    this.comment,
    this.holdDownShift,
    this.createdAt,
    this.contractorDetails,
    this.bookedByDetails,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['_id'] as String?,
      referenceId: json['referenceId'] as String?,
      date: json['date'] as String?,
      comment: json['comment'] as String?,
      holdDownShift: json['holdDownShift'] as String?,
      createdAt: json['createdAt'] as String?,
      contractorDetails: json['contractorDetails'] != null
          ? ContractorDetails.fromJson(
              json['contractorDetails'] as Map<String, dynamic>)
          : null,
      bookedByDetails: json['bookedByDetails'] != null
          ? BookedByDetails.fromJson(
              json['bookedByDetails'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'referenceId': referenceId,
      'date': date,
      'comment': comment,
      'holdDownShift': holdDownShift,
      'createdAt': createdAt,
      'contractorDetails': contractorDetails?.toJson(),
      'bookedByDetails': bookedByDetails?.toJson(),
    };
  }
}

class ContractorDetails {
  final String? id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? mobile;

  ContractorDetails({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.mobile,
  });

  factory ContractorDetails.fromJson(Map<String, dynamic> json) {
    return ContractorDetails(
      id: json['_id'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
      email: json['email'] as String?,
      mobile: json['mobile'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'mobile': mobile,
    };
  }
}

class BookedByDetails {
  final String? id;
  final String? fullName;

  BookedByDetails({
    this.id,
    this.fullName,
  });

  factory BookedByDetails.fromJson(Map<String, dynamic> json) {
    return BookedByDetails(
      id: json['_id'] as String?,
      fullName: json['fullName'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'fullName': fullName,
    };
  }
}