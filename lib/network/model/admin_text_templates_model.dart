class AdminTextTemplatesModel {
  String? message;
  bool? isDeleted;
  String? id;
  DateTime? createdAt;
  DateTime? updatedAt;

  AdminTextTemplatesModel({
    this.message,
    this.isDeleted,
    this.id,
    this.createdAt,
    this.updatedAt,
  });

  factory AdminTextTemplatesModel.fromJson(Map<String, dynamic> json) {
    return AdminTextTemplatesModel(
      message: json['message'],
      isDeleted: json['isDeleted'],
      id: json['_id'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'isDeleted': isDeleted,
      '_id': id,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}


