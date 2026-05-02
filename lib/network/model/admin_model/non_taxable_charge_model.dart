class NonTaxableChargeModel {
  final String id;
  final String? contractorId;
  final String nonTaxableCategoryType;
  final String nonTaxableDate;
  final double nonTaxableAmount;
  final String nonTaxableNotes;
  final String type;

  NonTaxableChargeModel({
    required this.id,
    this.contractorId,
    required this.nonTaxableCategoryType,
    required this.nonTaxableDate,
    required this.nonTaxableAmount,
    required this.nonTaxableNotes,
    required this.type,
  });

  factory NonTaxableChargeModel.fromJson(Map<String, dynamic> json) {
    return NonTaxableChargeModel(
      id: json['_id'] ?? '',
      contractorId: json['contractorId'],
      nonTaxableCategoryType: json['nonTaxableCategoryType'] ?? '',
      nonTaxableDate: json['nonTaxableDate'] ?? '',
      nonTaxableAmount: (json['nonTaxableAmount'] ?? 0).toDouble(),
      nonTaxableNotes: json['nonTaxableNotes'] ?? '',
      type: json['type'] ?? 'non-taxable-charges',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'contractorId': contractorId,
      'nonTaxableCategoryType': nonTaxableCategoryType,
      'nonTaxableDate': nonTaxableDate,
      'nonTaxableAmount': nonTaxableAmount,
      'nonTaxableNotes': nonTaxableNotes,
      'type': type,
    };
  }
}