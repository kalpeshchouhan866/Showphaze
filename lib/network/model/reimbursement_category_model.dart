class ReimbursementCategoryModel {
  final String? id;
  final String? reImbursementCategoryType;

  ReimbursementCategoryModel({
    this.id,
    this.reImbursementCategoryType,
  });

  factory ReimbursementCategoryModel.fromJson(Map<String, dynamic> json) {
    return ReimbursementCategoryModel(
      id: json['_id'] as String?,
      reImbursementCategoryType: json['reImbursementCategoryType'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'reImbursementCategoryType': reImbursementCategoryType,
    };
  }
}
