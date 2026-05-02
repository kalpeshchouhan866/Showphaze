class ClientAssignedCoordinatorModel {
  String? id;
  String? fullName;
  String? email;
  String? mobile;

  ClientAssignedCoordinatorModel({this.id, this.fullName, this.email, this.mobile});

  factory ClientAssignedCoordinatorModel.fromJson(Map<String, dynamic> json) {
    return ClientAssignedCoordinatorModel(
      id: json['_id'] as String?,
      fullName: json['fullName'] as String?,
      email: json['email'] as String?,
      mobile: json['mobile'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'fullName': fullName,
      'email': email,
      'mobile': mobile,
    };
  }
}
