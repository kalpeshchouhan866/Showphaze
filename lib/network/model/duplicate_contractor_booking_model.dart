class DuplicateContractorBooking {
  final String contractorId;
  final DateTime date;
  final String name;

  DuplicateContractorBooking({
    required this.contractorId,
    required this.date,
    required this.name,
  });
}

class DuplicateBookingResponse {
  final String message;
  final List<DuplicateContractorBooking> contractors;

  DuplicateBookingResponse({
    required this.message,
    required this.contractors,
  });
}
